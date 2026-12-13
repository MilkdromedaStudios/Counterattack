--[=[
    BOT MANAGER — keeps a quiet server's rounds chaotic.

    When a round starts with fewer fighters than `GameMode.Config.Bots.FillTo`, the gap is
    filled with AI fighters from the Showdown roster. Bots use the same moves, poses,
    visuals and targeting as players (`ShowdownCharacter.Perform`), live in
    `workspace.Players` with the `Killer` role like everyone else, and count towards
    "fighters left". Every fighter is an enemy, so bots fight each other as much as they
    fight players.

    THE BRAIN (one thread per bot, ~6 decisions a second, fewer in a big crowd)
    -----------------------------------------------------
      * Each bot gets a personality: aggression, when it runs, how far it likes to fight
        from, how accurate it is, and how fast it reacts.
      * TARGETING scores every visible fighter by distance, plus a penalty for each bot
        already on that fighter (so a crowd spreads out over many fights instead of
        stacking on one person), a small penalty for human players, a bonus for whoever
        just hit it (revenge) and for a weakened fighter (third-partying), and a fixed
        per-bot grudge so two bots don't always agree. Bots keep their target for a while
        rather than flicking about.
      * FIGHTING: close to its preferred range, then circle-strafe, change direction,
        hop, and use whichever move fits the distance (gap-closers from mid range, beams
        only with a clear line, area moves when someone is close).
      * RUNNING: below its personal threshold a bot runs from the nearest threats, heals,
        goes stealthy or dashes away, and comes back once it's recovered or cornered.
      * ROAMING: with nobody in sight it wanders between the map's spawn points and is
        drawn towards fights it can hear (anyone hurt nearby).
      * Pathfinding is used only when the straight line is blocked; a bot that stops
        making progress jumps and side-steps.

    Bots never touch save data. Killing one pays `Bots.KillReward` and counts towards the
    killer's streak.
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local Debris = game:GetService("Debris")

local GameMode = require(ReplicatedStorage.Modules.GameMode)
local CharacterRegistry = require(ReplicatedStorage.Modules.CharacterRegistry)
local Combat = require(ReplicatedStorage.Modules.CombatUtils)
local Showdown = require(ReplicatedStorage.Modules.ShowdownCharacter)
local Counterattack = require(ReplicatedStorage.Modules.Counterattack)
local CommonFunctions = require(ServerScriptService.System.CommonFunctions)
local ServerCharacterManager = require(ServerScriptService.Managers.ServerCharacterManager)
local PlayerManager = require(ServerScriptService.Managers.PlayerManager)

local PlayersRemaining: Folder = ReplicatedStorage.RoundInfo.PlayersRemaining

local MOVE_KEYS = {"Slash", "FirstAbility", "SecondAbility", "ThirdAbility", "FourthAbility"}
local MELEE = {melee = true, combo = true, snare = true, pull = true}
local RANGED = {beam = true, burst = true, blast = true}
local SIGHT = 160 -- studs a bot can "see" a target from
local HEARING = 90 -- studs a bot notices a fight from while roaming

local BotManager = {
    Bots = {} :: {[Model]: any},
    Released = false,
    Random = Random.new(),
}

local function Config()
    return GameMode.Config.Bots
end

-- RoundManager requires this module, so it is only reached lazily.
local function RoundManager()
    local ok, module = pcall(require, ServerScriptService.Managers.RoundManager)
    return ok and module or nil
end

--------------------------------------------------------------------------------
-- ROSTER
--------------------------------------------------------------------------------

--- Showdown fighters that have a rig: their module entry and move list.
local function BotPool()
    local pool = {}
    local folder = ReplicatedStorage.Assets.Characters:FindFirstChild("Killer")
    for _, entry in CharacterRegistry.List("Killer") do
        local character = entry.Character
        local config = character and character.Config
        if not (config and config.ShowdownRoster and not config.OwnerOnly) then continue end
        if not (folder and folder:FindFirstChild(entry.ModuleName)) then continue end
        local abilities = character.GameplayConfig and character.GameplayConfig.Abilities or {}
        local moves, color = {}, nil
        for _, key in MOVE_KEYS do
            local ability = abilities[key]
            if ability and ability.Kind then
                table.insert(moves, {
                    name = ability.Name, kind = ability.Kind, damage = ability.Damage or 0,
                    range = ability.Range or 0, cooldown = ability.Cooldown or 5, readyAt = 0,
                })
                color = color or ability.Color
            end
        end
        if #moves > 0 then
            table.insert(pool, {entry = entry, moves = moves, color = color or Color3.new(1, 1, 1)})
        end
    end
    return pool
end

local function CopyMoves(moves)
    local copy = {}
    for i, move in moves do
        copy[i] = table.clone(move)
    end
    return copy
end

--------------------------------------------------------------------------------
-- HELPERS
--------------------------------------------------------------------------------

local function Flat(v: Vector3): Vector3
    return Vector3.new(v.X, 0, v.Z)
end

local function Alive(char: Model?): boolean
    if not char or not char.Parent or char:GetAttribute("Dead") then return false end
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    local role = char:FindFirstChild("Role")
    return hum ~= nil and hum.Health > 0 and role ~= nil and role.Value ~= "Spectator"
        and char:FindFirstChild("HumanoidRootPart") ~= nil
end

local function HealthRatio(char: Model): number
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    return hum and hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 0
end

-- Line of sight that ignores every fighter's body, for "can I walk/shoot straight there".
local function ClearLine(from: Vector3, to: Vector3): boolean
    return Combat.HasLineOfSight(from, to, {workspace.Players, Combat.GetInGameFolder()})
end

--- Spots to wander between: the map's spawn points, or any SpawnLocation.
local function RoamPoints(): {Vector3}
    local points = {}
    local folder = ServerCharacterManager.FindSpawnPointsFolder()
    local root = folder or workspace:FindFirstChild("Map")
    if root then
        for _, d in root:GetDescendants() do
            if d:IsA("BasePart") and (folder or d:IsA("SpawnLocation")) then
                table.insert(points, d.Position)
            end
        end
    end
    return points
end

--------------------------------------------------------------------------------
-- DAMAGE
--------------------------------------------------------------------------------

--[=[
    A bot's hit. Mirrors `CommonFunctions.DamagePlayer` for everything that applies to
    a target (parry, spawn protection, Resistance, Fragile, the Frenzy perk), without the
    attacker-side parts that need a Player (hitmarkers, save data).
]=]
local function BotHit(bot, move, target: Model, damage: number, force: Vector3?): boolean
    if target == bot.char or not Alive(target) or target:GetAttribute("Invincible") then return false end
    local root = target:FindFirstChild("HumanoidRootPart") :: BasePart
    local hum = target:FindFirstChildWhichIsA("Humanoid")
    if not Showdown.Eligible(bot.char, target) or Showdown.Blocked(move.kind, bot.color, target, root) then
        return false
    end

    damage = GameMode.ScaleCombatDamage(damage) * Config().DamageScale
    -- A target inside its Counterattack window sends the hit back at the bot.
    if Counterattack.TryReflect(target, bot.char, damage) then return false end
    local effects = target:FindFirstChild("Effects")
    local resistance = effects and effects:FindFirstChild("Resistance")
    if resistance then damage /= 0.1 * resistance.Value + 1 end
    local fragile = effects and effects:FindFirstChild("Fragile")
    if fragile then damage *= 1 + 0.1 * fragile.Value end
    local escalation = target:GetAttribute("EscalationResistance")
    if escalation then damage /= 0.1 * escalation + 1 end

    -- Credit the actual last attacker BEFORE damage can fire Died.
    -- A bot finishing an old player hit must not award that player a kill.
    local killer=target:FindFirstChild("Killer")
    if killer and killer:IsA("ObjectValue") then killer.Value=nil end
    target:SetAttribute("LastBotAttacker", bot.display)
    local victim = BotManager.Bots[target]
    if victim then
        victim.lastAttacker, victim.lastHitAt = bot.char, os.clock()
    end
    hum:TakeDamage(damage)
    pcall(CommonFunctions.RigImpulse, root, force and 12 or 1, force or Vector3.zero)
    return true
end

-- A bot whose own hit was reflected remembers who did it, for kill credit and revenge.
table.insert(Counterattack.Listeners, function(defender: Model, attacker: Model)
    local victim = BotManager.Bots[attacker]
    if victim then
        victim.lastAttacker, victim.lastHitAt = defender, os.clock()
    end
end)

--------------------------------------------------------------------------------
-- SPAWNING
--------------------------------------------------------------------------------

local function Personality(rng: Random, moves)
    local ranged, reach = 0, 0
    for _, move in moves do
        if RANGED[move.kind] then ranged += 1; reach = math.max(reach, move.range) end
    end
    local skill = Config().Skill
    return {
        aggression = rng:NextNumber(0.45, 1),
        fleeAt = rng:NextNumber(0.18, 0.38), -- health ratio it starts running at
        -- Ranged kits like some distance; brawlers get in your face.
        preferred = ranged >= 2 and math.clamp(reach * rng:NextNumber(0.35, 0.6), 12, 32) or rng:NextNumber(3, 5),
        accuracy = math.clamp(skill + rng:NextNumber(-0.15, 0.15), 0.2, 1), -- 1 = never misses aim
        reaction = rng:NextNumber(0.3, 0.7) / math.max(skill, 0.2),
        humanBias = Config().HumanTargetPenalty * rng:NextNumber(0.5, 1.5),
        strafe = rng:NextNumber(0.4, 1), -- how much it circles rather than standing still
    }
end

-- With fifty fighters and a handful of spawn points, several bots share each one.
-- Spread them out around it: a spot with floor under it and nobody within 4 studs,
-- searching further out each try, so they don't spawn inside each other and fling.
local function Scatter(spot: CFrame, char: Model): CFrame
    local rng = BotManager.Random
    local others = {}
    for _, fighter in GameMode.GetAliveFighters() do
        local root = fighter ~= char and fighter:FindFirstChild("HumanoidRootPart")
        if root then table.insert(others, root.Position) end
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {workspace.Players}
    for attempt = 1, 12 do
        local radius = rng:NextNumber(0, 3 + attempt * 1.5)
        local angle = rng:NextNumber(0, math.pi * 2)
        local candidate = spot * CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
        local clear = true
        for _, position in others do
            if Flat(position - candidate.Position).Magnitude < 4 then clear = false break end
        end
        if clear and workspace:Raycast(candidate.Position + Vector3.new(0, 3, 0), Vector3.new(0, -12, 0), params) then
            return candidate
        end
    end
    return spot * CFrame.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
end

local function SpawnBot(pick, index: number, mode)
    local entry = pick.entry
    local prefab = ReplicatedStorage.Assets.Characters.Killer:FindFirstChild(entry.ModuleName)
    if not prefab then return nil end
    local char = prefab:Clone()
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart") :: BasePart
    if not hum or not root then
        char:Destroy()
        return nil
    end

    local display = entry.Character.Config.Name or entry.ModuleName
    char.Name = ("Bot%02d_%s"):format(index, entry.ModuleName)
    char.PrimaryPart = root
    char:SetAttribute("Bot", true)
    char:SetAttribute("BotFighter", entry.ModuleName)
    -- No `CharacterName`: that attribute makes the damage code look for a player's
    -- PlayerAbilities, which a bot doesn't have.

    local gameplay = entry.Character.GameplayConfig or {}
    hum.DisplayName = display.." "..Config().NameTag
    hum.MaxHealth = math.max(1, math.round((gameplay.Health or 1000) * mode.HealthScale * Config().HealthScale))
    hum.Health = hum.MaxHealth
    hum.BreakJointsOnDeath = true
    local walk = (gameplay.BaseSpeed or 12) * Config().SpeedScale
    hum.WalkSpeed = walk
    char:SetAttribute("BaseSpeed", walk)

    local role = Instance.new("StringValue")
    role.Name = "Role"
    role.Value = "Killer"
    role.Parent = char
    local killer = Instance.new("ObjectValue") -- last player to hurt it, for kill credit
    killer.Name = "Killer"
    killer.Parent = char

    for _, part in char:GetDescendants() do
        if part:IsA("BasePart") then
            part.Anchored = false
            pcall(function() part.CollisionGroup = "Killer" end)
        elseif part:IsA("Script") or part:IsA("LocalScript") then
            part:Destroy()
        end
    end

    char.Parent = workspace.Players
    pcall(PlayerManager._SetupHitboxes, char)

    local spot = ServerCharacterManager._GetFreeForAllSpawn(char)
    if not spot then
        char:Destroy()
        return nil
    end
    local rng = BotManager.Random
    char:PivotTo(Scatter(spot, char))
    root.Anchored = true -- frozen with everyone else until the intro ends

    local listed = Instance.new("ObjectValue")
    listed.Name = "Bot"..index
    listed.Value = char
    listed.Parent = PlayersRemaining

    local bot = {
        char = char, hum = hum, root = root, display = display, color = pick.color,
        moves = CopyMoves(pick.moves), traits = Personality(rng, pick.moves),
        listed = listed, alive = true, state = "roam",
        target = nil, targetUntil = 0, retargetAt = 0, nextAttackAt = 0, grudges = {},
        strafeDir = rng:NextInteger(0, 1) * 2 - 1, strafeUntil = 0,
        lastPos = root.Position, progressAt = os.clock(), roamGoal = nil,
        path = nil, pathAt = 0, waypoint = 0, fleeUntil = 0, braveUntil = 0,
        lastAttacker = nil, lastHitAt = 0, lastHealth = hum.Health,
    }
    BotManager.Bots[char] = bot

    hum.HealthChanged:Connect(function(health)
        -- A player's hit records them in `Killer`: remember them as who to get back at.
        if health < bot.lastHealth and killer.Value and killer.Value:IsA("Player") and killer.Value.Character then
            bot.lastAttacker, bot.lastHitAt = killer.Value.Character, os.clock()
        end
        bot.lastHealth = health
    end)
    hum.Died:Connect(function()
        BotManager._OnBotDied(bot)
    end)

    return bot
end

function BotManager._OnBotDied(bot)
    if not bot.alive then return end
    bot.alive = false
    bot.char:SetAttribute("Dead", true)
    if bot.listed then bot.listed:Destroy() end

    local round = RoundManager()
    local killerValue = bot.char:FindFirstChild("Killer")
    local player = killerValue and killerValue.Value
    local by
    if player and player:IsA("Player") and player.Parent then
        by = player.Name
        local reward = Config().KillReward
        if reward then CommonFunctions.GrantRewardToPlayer(player, table.clone(reward)) end
        if round and Config().KillsCountForStreaks then round.Callables.RegisterKill(player) end
    elseif bot.lastAttacker and BotManager.Bots[bot.lastAttacker] and os.clock() - bot.lastHitAt < 5 then
        by = BotManager.Bots[bot.lastAttacker].display
    end

    if round then
        local left = #GameMode.GetAliveFighters()
        round.Utils.Broadcast(bot.display..(by and (" was knocked out by "..by) or " is out")..". "..left.." left.")
        task.defer(round.Utils.CheckForRoyaleWin)
    end
    Debris:AddItem(bot.char, 4)
end

--------------------------------------------------------------------------------
-- THE BRAIN
--------------------------------------------------------------------------------

-- How many bots are on each fighter, counted once per frame rather than once per
-- (bot, candidate) pair: with 50 bots that's the difference between 50 and 125,000 checks.
local attackerCounts: {[Model]: number} = {}
local attackerCountsAt = -1
local function AttackersOn(target: Model, except): number
    local now = os.clock()
    if now - attackerCountsAt > 0.05 then
        attackerCountsAt = now
        table.clear(attackerCounts)
        for _, other in BotManager.Bots do
            if other.alive and other.target then
                attackerCounts[other.target] = (attackerCounts[other.target] or 0) + 1
            end
        end
    end
    local n = attackerCounts[target] or 0
    if except and except.alive and except.target == target then n -= 1 end
    return math.max(n, 0)
end

local function PickTarget(bot, now: number): Model?
    local pos = bot.root.Position
    local best, bestScore = nil, math.huge
    local currentScore = math.huge
    for _, other in GameMode.GetAliveFighters() do
        if other == bot.char or not GameMode.CanFight(bot.char,other) then continue end
        local root = other:FindFirstChild("HumanoidRootPart")
        if not root then continue end
        local dist = (root.Position - pos).Magnitude
        if dist > SIGHT then continue end
        local grudge = bot.grudges[other]
        if not grudge then
            grudge = BotManager.Random:NextNumber(0, 25)
            bot.grudges[other] = grudge
        end
        local score = dist + grudge + AttackersOn(other, bot) * Config().CrowdPenalty
        if Players:GetPlayerFromCharacter(other) then score += bot.traits.humanBias end
        if other == bot.lastAttacker and now - bot.lastHitAt < 6 then score -= 45 end
        score -= (1 - HealthRatio(other)) * 30 * bot.traits.aggression -- smell blood
        if not ClearLine(pos, root.Position) then score += 25 end -- out of sight: less interesting
        if other == bot.target then currentScore = score end
        if score < bestScore then best, bestScore = other, score end
    end
    -- Sticky: only swap when the new target is clearly better or the timer ran out.
    if bot.target and Alive(bot.target) and GameMode.CanFight(bot.char,bot.target) and now < bot.targetUntil and currentScore < bestScore + 20 then
        return bot.target
    end
    return best
end

-- The nearest few enemies within `radius`, for running away.
local function Threats(bot, radius: number): {Vector3}
    local list = {}
    for _, other in GameMode.GetAliveFighters() do
        if other == bot.char or not GameMode.CanFight(bot.char,other) then continue end
        local root = other:FindFirstChild("HumanoidRootPart")
        if root and (root.Position - bot.root.Position).Magnitude <= radius then
            table.insert(list, root.Position)
        end
    end
    return list
end

local function Face(bot, point: Vector3, errorDeg: number?)
    local pos = bot.root.Position
    local look = Flat(point - pos)
    if look.Magnitude < 0.1 then return end
    local cf = CFrame.lookAt(pos, pos + look)
    if errorDeg and errorDeg > 0 then
        cf *= CFrame.Angles(0, math.rad(BotManager.Random:NextNumber(-errorDeg, errorDeg)), 0)
    end
    bot.root.CFrame = cf
end

-- Pathfinding is the costliest thing a bot does, so all bots share a budget of
-- `Bots.PathfindsPerSecond` (a token bucket that refills continuously).
local pathTokens, pathTokensAt = 0, 0
local function TakePathSlot(now: number): boolean
    local rate = Config().PathfindsPerSecond or 15
    pathTokens = math.min(rate, pathTokens + (now - pathTokensAt) * rate)
    pathTokensAt = now
    if pathTokens < 1 then return false end
    pathTokens -= 1
    return true
end

local function WalkTo(bot, goal: Vector3, now: number)
    local pos = bot.root.Position
    if ClearLine(pos + Vector3.new(0, 1, 0), goal + Vector3.new(0, 1, 0)) or (goal - pos).Magnitude < 10 then
        bot.path = nil
        bot.hum:MoveTo(goal)
        return
    end
    -- Blocked: follow a path, refreshed now and then since the goal moves.
    if (not bot.path or now - bot.pathAt > 1.5) and TakePathSlot(now) then
        bot.pathAt = now
        local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 6})
        local ok = pcall(path.ComputeAsync, path, pos, goal)
        if ok and path.Status == Enum.PathStatus.Success then
            bot.path, bot.waypoint = path:GetWaypoints(), 2
        else
            bot.path = nil
        end
        if not bot.alive then return end
    end
    local waypoints = bot.path
    if not waypoints then
        bot.hum:MoveTo(goal)
        return
    end
    local wp = waypoints[bot.waypoint]
    while wp and Flat(wp.Position - bot.root.Position).Magnitude < 3 do
        bot.waypoint += 1
        wp = waypoints[bot.waypoint]
    end
    if not wp then
        bot.path = nil
        bot.hum:MoveTo(goal)
        return
    end
    if wp.Action == Enum.PathWaypointAction.Jump then bot.hum.Jump = true end
    bot.hum:MoveTo(wp.Position)
end

local function Usable(bot, move, dist: number, los: boolean, now: number): boolean
    if now < move.readyAt then return false end
    local kind, range, hp = move.kind, move.range, HealthRatio(bot.char)
    if MELEE[kind] then return dist <= range + 1.5 and (kind ~= "pull" or dist > 4) end
    if kind == "beam" or kind == "burst" then return los and dist <= range end
    if kind == "blast" then return los and dist >= 6 and dist <= range end
    if kind == "area" or kind == "blind" then return dist <= range * 0.8 end
    if kind == "dash" or kind == "car" then return los and dist >= 6 and dist <= 22 end
    if kind == "vault" then return dist <= 10 or bot.state == "flee" end
    if kind == "heal" then return hp < 0.55 end
    if kind == "stealth" then return bot.state == "flee" or hp < 0.4 end
    if kind == "parry" then return dist <= 30 and BotManager.Random:NextNumber() < 0.25 end
    if kind == "reveal" then return dist > 25 end
    -- guard and speed only change player stats (bots have no Effects), so they're skipped
    return false
end

local function UseMove(bot, move, target: Model?)
    local cooldownScale = (bot.char:GetAttribute("ShowdownCooldownScale") or 1) * Config().CooldownScale
    move.readyAt = os.clock() + move.cooldown * cooldownScale
    bot.nextAttackAt = os.clock() + bot.traits.reaction * BotManager.Random:NextNumber(0.8, 1.4)
    if target then
        local root = target:FindFirstChild("HumanoidRootPart")
        if root then
            -- Lead a moving target a little, and miss by up to a few degrees.
            local aim = root.Position + Flat(root.AssemblyLinearVelocity) * 0.15
            Face(bot, aim, (1 - bot.traits.accuracy) * 10)
        end
    end
    local char = bot.char
    task.spawn(Showdown.Perform, {
        char = char, root = bot.root, hum = bot.hum,
        name = move.name, kind = move.kind, range = move.range, damage = move.damage, color = bot.color,
        valid = function() return bot.alive and char.Parent ~= nil end,
        hit = function(victim, damage, force) return BotHit(bot, move, victim, damage, force) end,
        later = function(seconds, fn) task.delay(seconds, fn) end,
    })
end

local function TryAttack(bot, target: Model?, dist: number, los: boolean, now: number)
    if now < bot.nextAttackAt then return end
    local best, bestValue = nil, -math.huge
    for _, move in bot.moves do
        if Usable(bot, move, dist, los, now) then
            -- Hard-hitting moves first, with a bit of randomness so it isn't a rotation.
            local value = move.damage + BotManager.Random:NextNumber(0, 25)
            if move.kind == "heal" or move.kind == "stealth" then value += 80 end
            if value > bestValue then best, bestValue = move, value end
        end
    end
    if best then UseMove(bot, best, target) end
end

--[=[
    Bots use the universal Counterattack too: most often right after taking a hit (to
    bounce the follow-up), sometimes when their target is in its face and looking at it.
    Better bots (`Bots.Skill`) counter more.
]=]
local function MaybeCounter(bot, now: number)
    if not Counterattack.IsReady(bot.char) then return end
    local skill = Config().Skill or 0.6
    local chance = 0
    if now - bot.lastHitAt < 0.35 and bot.lastAttacker and Alive(bot.lastAttacker) then
        chance = 0.6 * skill
    end
    local target = bot.target
    local troot = target and Alive(target) and target:FindFirstChild("HumanoidRootPart")
    if troot then
        local offset = bot.root.Position - troot.Position
        if offset.Magnitude < 9 and offset.Magnitude > 0.1 and troot.CFrame.LookVector:Dot(offset.Unit) > 0.6 then
            chance = math.max(chance, (Config().CounterChance or 0.12) * skill)
        end
    end
    if chance > 0 and BotManager.Random:NextNumber() < chance then
        Counterattack.Activate(bot.char)
    end
end

local function Think(bot, now: number)
    local pos = bot.root.Position
    local hp = HealthRatio(bot.char)
    local t = bot.traits

    -- Fell off the map.
    if pos.Y < workspace.FallenPartsDestroyHeight + 25 then
        bot.hum.Health = 0
        return
    end

    -- Stuck: barely moved while it should have been walking.
    if (pos - bot.lastPos).Magnitude > 2 then
        bot.lastPos, bot.progressAt = pos, now
    elseif now - bot.progressAt > 1.4 and bot.hum.MoveDirection.Magnitude > 0.1 then
        bot.hum.Jump = true
        bot.path = nil
        bot.strafeDir = -bot.strafeDir
        bot.progressAt = now
        bot.roamGoal = nil
    end

    MaybeCounter(bot, now)

    -- Caught outside the shrinking arena (ArenaStorm): get back in before anything else,
    -- still swinging at whoever is in the way.
    local stormCenter, stormRadius = workspace:GetAttribute("StormCenter"), workspace:GetAttribute("StormRadius")
    if typeof(stormCenter) == "Vector3" and type(stormRadius) == "number"
        and Flat(pos - stormCenter).Magnitude > stormRadius - 4 then
        local inward = Flat(stormCenter - pos)
        local goal = inward.Magnitude > 1 and pos + inward.Unit * math.min(inward.Magnitude, stormRadius * 0.5 + 10) or stormCenter
        WalkTo(bot, Vector3.new(goal.X, pos.Y, goal.Z), now)
        if bot.target and Alive(bot.target) then
            local troot = bot.target:FindFirstChild("HumanoidRootPart")
            if troot then
                TryAttack(bot, bot.target, (troot.Position - pos).Magnitude, ClearLine(pos, troot.Position), now)
            end
        end
        return
    end

    -- Run when hurt, and come back when healed or when the coast is clear.
    local near = Threats(bot, 45)
    if bot.state ~= "flee" and hp <= t.fleeAt and #near > 0 and now > bot.braveUntil then
        bot.state, bot.fleeUntil = "flee", now + BotManager.Random:NextNumber(4, 8)
    elseif bot.state == "flee" and (hp > t.fleeAt + 0.25 or (#near == 0 and now > bot.fleeUntil)) then
        bot.state = "roam"
    end

    if bot.state == "flee" then
        local away = Vector3.zero
        local closest = math.huge
        for _, threat in near do
            local d = Flat(pos - threat)
            closest = math.min(closest, d.Magnitude)
            away += d.Magnitude > 0.1 and d.Unit / math.max(d.Magnitude, 1) or Vector3.zero
        end
        -- Cornered: someone is right on top of it, so it turns and fights.
        if closest < 6 and now - bot.progressAt > 0.8 then
            bot.state, bot.braveUntil = "fight", now + BotManager.Random:NextNumber(3, 5)
        else
            if away.Magnitude < 0.01 then away = bot.root.CFrame.LookVector end
            local goal = pos + away.Unit * 40 + Vector3.new(BotManager.Random:NextNumber(-8, 8), 0, BotManager.Random:NextNumber(-8, 8))
            WalkTo(bot, goal, now)
            TryAttack(bot, nil, math.huge, false, now) -- heal / stealth / vault away
            return
        end
    end

    -- Re-think who to fight a couple of times a second, or at once if the target died.
    local target = bot.target
    if now >= bot.retargetAt or not Alive(target) or not GameMode.CanFight(bot.char,target) then
        bot.retargetAt = now + BotManager.Random:NextNumber(0.5, 0.9)
        target = PickTarget(bot, now)
    end
    if target ~= bot.target then
        bot.target = target
        bot.targetUntil = now + BotManager.Random:NextNumber(5, 11)
    end

    if not target then
        -- Roam: drift towards anyone hurt nearby (a fight it can hear), else wander.
        bot.state = "roam"
        if not bot.roamGoal or Flat(bot.roamGoal - pos).Magnitude < 6 then
            local points = RoamPoints()
            bot.roamGoal = #points > 0 and points[BotManager.Random:NextInteger(1, #points)]
                or pos + Vector3.new(BotManager.Random:NextNumber(-40, 40), 0, BotManager.Random:NextNumber(-40, 40))
        end
        WalkTo(bot, bot.roamGoal, now)
        return
    end

    bot.state = "fight"
    local troot = target:FindFirstChild("HumanoidRootPart") :: BasePart
    local tpos = troot.Position
    local dist = (tpos - pos).Magnitude
    local los = ClearLine(pos, tpos)
    local want = t.preferred

    if dist > want + 4 or not los then
        WalkTo(bot, tpos, now)
    else
        -- In range: circle the target, sometimes switching direction or hopping.
        if now > bot.strafeUntil then
            bot.strafeUntil = now + BotManager.Random:NextNumber(1.2, 3)
            if BotManager.Random:NextNumber() < 0.5 then bot.strafeDir = -bot.strafeDir end
            if BotManager.Random:NextNumber() < 0.15 * t.aggression then bot.hum.Jump = true end
        end
        local offset = Flat(pos - tpos)
        if offset.Magnitude < 0.1 then offset = Vector3.new(1, 0, 0) end
        local angle = bot.strafeDir * t.strafe * 0.9
        local around = CFrame.Angles(0, angle, 0):VectorToWorldSpace(offset.Unit)
        local radius = math.clamp(want, 2.5, 40)
        if dist < want - 6 then radius = want end -- ranged bots back off
        bot.hum:MoveTo(tpos + around * radius)
    end

    -- Aggressive bots attack as soon as they can; cautious ones hold back a little.
    if BotManager.Random:NextNumber() < 0.55 + 0.45 * t.aggression then
        TryAttack(bot, target, dist, los, now)
    end
end

--------------------------------------------------------------------------------
-- WALK CYCLE
--------------------------------------------------------------------------------

-- Animate.client.luau only runs for players, so bots swing their limbs from here, the
-- same way that script's classic R6 pose does (Motor6D:SetDesiredAngle).
local animConnection: RBXScriptConnection?
local function StartWalkCycle()
    if animConnection then return end
    local acc = 0
    animConnection = RunService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 1 / 20 then return end
        acc = 0
        local t = os.clock()
        for _, bot in BotManager.Bots do
            if not bot.alive or not bot.joints then continue end
            local speed = Flat(bot.root.AssemblyLinearVelocity).Magnitude
            local falling = bot.hum:GetState() == Enum.HumanoidStateType.Freefall
            local amplitude = falling and 0 or (speed > 1 and 1 or 0.08)
            local frequency = speed > 1 and 9 or 1
            local angle = amplitude * math.sin(t * frequency)
            local j = bot.joints
            if j.rs then j.rs:SetDesiredAngle(falling and 3.14 or angle) end
            if j.ls then j.ls:SetDesiredAngle(falling and -3.14 or angle) end
            if j.rh then j.rh:SetDesiredAngle(-angle) end
            if j.lh then j.lh:SetDesiredAngle(-angle) end
        end
    end)
end

local function Joints(char: Model)
    local torso = char:FindFirstChild("Torso")
    if not torso then return nil end
    local function get(name)
        local m = torso:FindFirstChild(name)
        if m and m:IsA("Motor6D") then
            m.MaxVelocity = 0.15
            return m
        end
        return nil
    end
    return {rs = get("Right Shoulder"), ls = get("Left Shoulder"), rh = get("Right Hip"), lh = get("Left Hip")}
end

--------------------------------------------------------------------------------
-- ROUND HOOKS (called by RoundManager)
--------------------------------------------------------------------------------

--- How many bots a round with `humans` fighters gets.
function BotManager.CountFor(humans: number): number
    local config = Config()
    if not (config and config.Enabled) or humans <= 0 then return 0 end
    if humans >= config.OnlyBelowPlayers then return 0 end
    return math.clamp(config.FillTo - humans, 0, config.MaxBots or 60)
end

--- Spawns bots for a round that `humans` players made it into. Returns how many spawned.
function BotManager.FillRound(humans: number, mode): number
    BotManager.Clear()
    local wanted = BotManager.CountFor(humans)
    if wanted <= 0 then return 0 end
    local pool = BotPool()
    if #pool == 0 then
        warn("[BotManager] No Showdown fighter with a rig to make bots from.")
        return 0
    end

    -- Shuffle, so a round's bots are as varied as the roster allows.
    local rng = BotManager.Random
    for i = #pool, 2, -1 do
        local j = rng:NextInteger(1, i)
        pool[i], pool[j] = pool[j], pool[i]
    end

    local spawned = 0
    local counts=GameMode.TeamCounts(GameMode.GetAliveFighters())
    for i = 1, wanted do
        local ok, bot = pcall(SpawnBot, pool[(i - 1) % #pool + 1], i, mode)
        if ok and bot then
            spawned += 1
            bot.char:SetAttribute("ShowdownCooldownScale", mode.CooldownScale * (GameMode.Config.CooldownScale or 1))
            if mode.TeamBattle then
                local team=GameMode.SmallerTeam(counts,rng)
                counts[team]+=1
                GameMode.AssignTeam(bot.char,team)
                bot.hum.DisplayName=team.." · "..bot.hum.DisplayName
            end
        elseif not ok then
            warn("[BotManager] A bot failed to spawn: "..tostring(bot))
        end
    end
    return spawned
end

-- Slows every bot's decisions down a little in a big crowd (see `Bots.ThinkCrowd`).
local function ThinkScale(): number
    local alive = 0
    for _, bot in BotManager.Bots do
        if bot.alive then alive += 1 end
    end
    return math.max(1, math.sqrt(alive / (Config().ThinkCrowd or 20)))
end

--- Lets the bots loose. Called when the round intro ends.
function BotManager.Release()
    if BotManager.Released then return end
    BotManager.Released = true
    StartWalkCycle()
    for _, bot in BotManager.Bots do
        if not bot.alive then continue end
        bot.root.Anchored = false
        pcall(bot.root.SetNetworkOwner, bot.root, nil) -- server physics: no jitter near players
        bot.joints = Joints(bot.char)
        bot.thread = task.spawn(function()
            -- Stagger the first decisions so fifty bots don't all move on the same frame.
            task.wait(BotManager.Random:NextNumber(0, 0.6))
            while bot.alive and bot.char.Parent do
                local ok, err = pcall(Think, bot, os.clock())
                if not ok then warn("[BotManager] "..bot.display..": "..tostring(err)) end
                task.wait(BotManager.Random:NextNumber(0.13, 0.2) * ThinkScale())
            end
        end)
    end
end

--- Removes every bot. Called when a round ends or a start is aborted.
function BotManager.Clear()
    BotManager.Released = false
    for char, bot in BotManager.Bots do
        bot.alive = false
        if bot.thread and coroutine.status(bot.thread) ~= "dead" and bot.thread ~= coroutine.running() then
            pcall(task.cancel, bot.thread)
        end
        if bot.listed then bot.listed:Destroy() end
        char:Destroy()
    end
    table.clear(BotManager.Bots)
    if animConnection then
        animConnection:Disconnect()
        animConnection = nil
    end
end

--- `true` while any bot is in the round (alive or not).
function BotManager.HasBots(): boolean
    return next(BotManager.Bots) ~= nil
end

function BotManager.IsBot(char: Model?): boolean
    return char ~= nil and BotManager.Bots[char] ~= nil
end

return BotManager
