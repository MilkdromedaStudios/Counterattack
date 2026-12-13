--[=[
    GAME MODE — THE ULTIMATE SHOWDOWN

    The single place the whole ruleset is configured. Every other system reads from here
    instead of hardcoding numbers, so the game can be retuned from one file.

    THE LOOP
    --------
    Everyone waits out an intermission in the lobby. When the timer hits zero the round
    starts, every player is dropped into the arena as their equipped Killer, and everyone
    can hurt everyone. Die and you sit the rest of the round out as a spectator. Last one
    breathing wins, the map comes down, and the intermission starts again.

    THREE MODES, TWO SWITCHES
    -------------------------
      Enabled = true,  UseRounds = true    The Ultimate Showdown. Rounds and an intermission.
                                           This is the game. <-- YOU ARE HERE

      Enabled = true,  UseRounds = false   Open arena. No rounds; a PLAY button drops you
                                           in whenever you like and the map never comes down.

      Enabled = false                      The original Dysymmetrical engine game:
                                           one Killer versus a lobby of Survivors.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameMode = {
    --[=[
        THE GAME'S NAME.

        Everything player-facing reads from here — the HUD, the round banners, the
        changelog, the credits. Change this one string and the whole game is rebranded.
    ]=]
    Name = "THE ULTIMATE SHOWDOWN",

    --- Short line shown under the name on banners and menus.
    Tagline = "Legends collide. One arena. One champion.",

    --- Master switch. `false` restores the classic Killer vs Survivors game.
    Enabled = true,

    --[=[
        `true`  = rounds with an intermission between them, and no PLAY button.
        `false` = the open arena, where a PLAY button drops you in on demand.
    ]=]
    UseRounds = true,
}

GameMode.Config = {
    -- Shared positive combat damage multiplier. Keep character base stats unchanged.
    -- 3.75 (was 3): fights end faster. tools/test-combat-damage.luau checks the numbers.
    CombatDamageScale = 3.75,
    --- Every ability cooldown is multiplied by this (on top of the round mode's own
    --- `CooldownScale`). 0.7 = 30% shorter cooldowns, so more is happening at once.
    CooldownScale = 0.7,
    ----------------------------------------------------------------------------
    -- ROUND TIMINGS (`UseRounds = true`)
    ----------------------------------------------------------------------------

    --- Seconds of intermission in the lobby between rounds.
    LobbyTime = 30,

    --[=[
        Seconds of intermission in STUDIO.

        The menus — inventory, shop, settings, credits — are only reachable while you're a
        Spectator in the lobby, because during a round you're supposed to be fighting.
        Combined with `SoloInStudio` (one player is enough to start), a 30 second
        intermission meant a test session spent 30 seconds in the lobby and then six
        minutes in a round, so the inventory was almost never open-able.

        Three minutes gives room to actually look at things. The ROUND CONTROL panel's
        SKIP INTERMISSION button starts the round the moment you're ready, so nothing is
        lost by making this generous.
    ]=]
    LobbyTimeInStudio = 180,
    --[=[
        WHETHER A ROUND HAS A CLOCK AT ALL.

        `false` — the default — makes a round pure LAST ONE STANDING: no countdown, no
        draw, no shortened final duel. It ends when one fighter is left breathing and not
        one second before.

        Every timing below still exists and every one of them comes back the moment this is
        `true`, because the intermission needs a clock either way and switching the round
        timer back on shouldn't mean rebuilding it.

        What this changes downstream:
          * `_StartRoyaleRound` parks the clock instead of starting it.
          * `PlayIntro` leaves it parked rather than thawing it at the end of the intro.
          * `CheckForRoyaleWin` still announces the final two and still reveals them to
            each other — it just doesn't cut a clock that isn't running.
          * The HUD swaps the countdown for a live count of who's left, since a frozen
            `0:00` under "Round ends in..." reads as a broken timer.
    ]=]
    UseMatchTimer = false,
    RandomModes = true, -- false restores classic-only rounds

    --[=[
        Seconds a round runs before it's called a draw. 360 = six minutes.

        Ignored while `UseMatchTimer` is `false`.
    ]=]
    MatchTime = 360,
    --[=[
        Seconds the round is cut to once only two fighters are left, so a last pair can't
        hide from each other for the rest of the clock.

        This only applies when the round STARTED with more than two — see
        `RoundManager.Utils.CheckForRoyaleWin`. In a two-player round there was never a
        field to thin out, and cutting the clock there just made every small round 90
        seconds long.
    ]=]
    FinalDuelTime = 90,
    --- How many players must be in the server before a round will start.
    MinimumFighters = 2,

    --[=[
        In Studio, only need ONE player.

        A solo test session has exactly one player in it, so a minimum of 2 means the lobby
        clock sits at "Waiting for fighters..." forever and a round never starts — which
        reads as "the game doesn't work in test mode".

        Applied in `GameMode:Init` so a published server is unaffected. Set to `false` if
        you want Studio to behave exactly like the live game.
    ]=]
    SoloInStudio = true,
    --- Seconds players stand frozen at the start of a round while the intro plays.
    IntroTime = 2,

    ----------------------------------------------------------------------------
    -- COMBAT
    ----------------------------------------------------------------------------

    --- Seconds of damage and stun immunity granted on spawning into the arena.
    JoinProtection = 3,
    --- Minimum distance in studs a spawning fighter tries to keep from everyone else.
    SafeSpawnDistance = 60,

    ----------------------------------------------------------------------------
    -- REWARDS
    ----------------------------------------------------------------------------

    KillReward = {Money = 25, EXP = 70, Reason = "killing a fighter"},
    WinReward = {Money = 150, EXP = 250, Reason = "winning a round"},
    --- Everyone who made it into the round but didn't win.
    ParticipationReward = {Money = 15, EXP = 40, Reason = "surviving the arena"},

    --- Streak counts that announce to the whole server. Purely cosmetic.
    KillstreakTiers = {
        [3] = "is on a RAMPAGE",
        [5] = "is UNSTOPPABLE",
        [7] = "is a MASSACRE",
        [10] = "has become DEATH ITSELF",
    },

    ----------------------------------------------------------------------------
    -- BOTS (ServerScriptService.Managers.BotManager)
    ----------------------------------------------------------------------------

    --[=[
        A quiet server is a boring arena, so every round is topped up with AI fighters
        from the Showdown roster until `FillTo` fighters are in it. Bots fight each other
        as much as players, spread out over many fights, run when they're hurt and roam
        when nobody's around. With bots on, one player is enough to start a round.
    ]=]
    Bots = {
        Enabled = true,
        --- Fighters per round, players included. 80 = 79 bots with one player.
        FillTo = 80,
        --- No bots at all once this many players are in the round.
        OnlyBelowPlayers = 80,
        --- Hard cap on bots in one round, whatever `FillTo` says. Each bot is a full
        --- server-simulated character, so this is what protects server performance.
        MaxBots = 90,
        --- Pathfinding requests all bots together may make per second. Past this, a
        --- bot keeps following its old path (or walks straight) until the next slot.
        PathfindsPerSecond = 20,
        --- Bots think less often in big crowds: decision time grows with the square
        --- root of (bots / this). At 80 bots that's about 1.8x slower, ~3.5 decisions a second.
        ThinkCrowd = 25,
        --- Shown after a bot's fighter name above its head, so nobody mistakes it for a person.
        NameTag = "[BOT]",
        --- Multipliers on the fighter's own stats. Bots are a touch weaker than players.
        HealthScale = 0.8,
        DamageScale = 0.85,
        SpeedScale = 1.1,
        CooldownScale = 1.1,
        --- 0-1: how sharp bots are (aim, reaction time). Each bot varies around this.
        Skill = 0.65,
        --- Chance per decision (times `Skill`) that a bot uses Counterattack when its
        --- target is in its face. Right after taking a hit it's much likelier.
        CounterChance = 0.12,
        --- Studs added to a fighter's "distance" per bot already on them, so a crowd
        --- spreads over many fights instead of piling on one.
        CrowdPenalty = 30,
        --- Studs added to human players' "distance": bots slightly prefer fighting each
        --- other, so players aren't the obvious thing every bot walks towards.
        HumanTargetPenalty = 20,
        --- Paid to a player for knocking out a bot (less than a real kill).
        KillReward = {Money = 8, EXP = 25, Reason = "knocking out a bot"},
        KillsCountForStreaks = true,
    },

    ----------------------------------------------------------------------------
    -- SHRINKING ARENA (ServerScriptService.Managers.ArenaStorm)
    ----------------------------------------------------------------------------

    --[=[
        Every round, a storm wall closes in on the middle of the map so nobody can hide
        and the whole lobby ends up in one brawl. Outside the ring you lose a share of
        your max health every second, more as the storm tightens.
    ]=]
    Storm = {
        Enabled = true,
        --- Seconds after FIGHT! before the ring starts moving.
        Delay = 20,
        --- Seconds to close from the starting ring to `FinalRadius`.
        ShrinkTime = 120,
        --- Studs: the ring never gets smaller than this.
        FinalRadius = 22,
        --- Studs added outside the furthest spawn point / fighter for the starting ring.
        StartPadding = 25,
        --- % of max health lost per second outside the ring at the start...
        DamagePercent = 5,
        --- ...multiplied up to this by the time the ring has fully closed.
        LateMultiplier = 3,
        Color = Color3.fromRGB(170, 70, 255),
    },

    ----------------------------------------------------------------------------
    -- OPEN-ARENA ONLY (`UseRounds = false`)
    ----------------------------------------------------------------------------

    --- Seconds a dead fighter waits before PLAY works again. `0` for instant re-entry.
    RespawnCooldown = 1,
}

-- Each successful round draws from this pool. No immediate repeats.
GameMode.Modes = {
    Classic = {Name="Classic Showdown", Description="Last fighter standing wins.", HealthScale=1, CooldownScale=1},
    Blitz = {Name="Blitz", Description="90 seconds. Last survivor or highest health percentage wins.", Seconds=90, HealthScale=1, CooldownScale=1},
    Mystery = {Name="Mystery Fighters", Description="A random public Showdown fighter each round.", RandomFighter=true, HealthScale=1, CooldownScale=1},
    Glass = {Name="Glass Cannon", Description="45% normal health. Every hit matters.", HealthScale=0.45, CooldownScale=1},
    Frenzy = {Name="Ability Frenzy", Description="Ability cooldowns are 40% shorter.", HealthScale=1, CooldownScale=0.6},
    Teams = {Name="Team Showdown", Description="Red vs Blue. Eliminate the opposing team!", TeamBattle=true, Seconds=180, HealthScale=1, CooldownScale=1},
}
GameMode.ModePool = {"Classic","Blitz","Mystery","Glass","Frenzy","Teams"}

-- Shared by direct player hits, bots and damaging status effects.
-- Negative values (healing) and zero are deliberately never scaled.
function GameMode.ScaleCombatDamage(base: number): number
    if not GameMode.Enabled or base<=0 then return base end
    return base * GameMode.Config.CombatDamageScale
end

function GameMode.GetMode(id: string?)
    return GameMode.Modes[id or "Classic"] or GameMode.Modes.Classic
end

function GameMode.GetActiveMode()
    return GameMode.GetMode(workspace:GetAttribute("ShowdownMode"))
end

-- The engine's Killer role is unchanged; a team identity exists only for this round.
function GameMode.IsTeamBattle(): boolean
    return GameMode.Enabled and GameMode.UseRounds and GameMode.GetActiveMode().TeamBattle==true
end

function GameMode.GetTeam(char: Model?): string?
    if not char then return nil end
    local team=char:GetAttribute("ShowdownTeam")
    return (team=="Red" or team=="Blue") and team or nil
end

-- Used before callbacks as well as before applying damage. No friendly-fire override
-- may bypass this rule. Outside Team Showdown, existing combat rules are unchanged.
function GameMode.CanFight(source: Model?, target: Model?): boolean
    if not GameMode.IsTeamBattle() then return true end
    local a,b=GameMode.GetTeam(source),GameMode.GetTeam(target)
    return a~=nil and b~=nil and a~=b
end

function GameMode.AssignTeam(char: Model, team: string)
    assert(RunService:IsServer(),"Team assignment is server-only")
    assert(team=="Red" or team=="Blue","Unknown team")
    char:SetAttribute("ShowdownTeam",team)
    local old=char:FindFirstChild("ShowdownTeamHighlight")
    if old then old:Destroy() end
    local highlight=Instance.new("Highlight")
    highlight.Name="ShowdownTeamHighlight"
    highlight.DepthMode=Enum.HighlightDepthMode.Occluded
    highlight.FillColor=team=="Red" and Color3.fromRGB(255,65,85) or Color3.fromRGB(65,155,255)
    highlight.OutlineColor=highlight.FillColor
    highlight.FillTransparency=0.84
    highlight.OutlineTransparency=0.15
    highlight.Adornee=char
    highlight.Parent=char
end

function GameMode.TeamCounts(fighters: {Model})
    local counts={Red=0,Blue=0}
    local health={Red=0,Blue=0}
    for _,char in fighters do
        local team=GameMode.GetTeam(char)
        local hum=char:FindFirstChildWhichIsA("Humanoid")
        if team and hum and hum.Health>0 and hum.MaxHealth>0 then
            counts[team]+=1
            health[team]+=hum.Health/hum.MaxHealth
        end
    end
    return counts,health
end

function GameMode.SmallerTeam(counts, rng: Random): string
    if counts.Red<counts.Blue then return "Red" end
    if counts.Blue<counts.Red then return "Blue" end
    return rng:NextInteger(1,2)==1 and "Red" or "Blue"
end

function GameMode.TeamWinner(counts,health,timedOut: boolean): string?
    if counts.Red==0 and counts.Blue==0 then return "Draw" end
    if counts.Red==0 then return "Blue" end
    if counts.Blue==0 then return "Red" end
    if not timedOut then return nil end
    if counts.Red~=counts.Blue then return counts.Red>counts.Blue and "Red" or "Blue" end
    if math.abs(health.Red-health.Blue)<=0.0001 then return "Draw" end
    return health.Red>health.Blue and "Red" or "Blue"
end

function GameMode.PickMode(previous: string?, rng: Random?): string
    if not GameMode.Config.RandomModes then return "Classic" end
    local candidates={}
    for _,id in GameMode.ModePool do
        if id~=previous then table.insert(candidates,id) end
    end
    if #candidates==0 then return "Classic" end
    return candidates[(rng or Random.new()):NextInteger(1,#candidates)]
end

function GameMode.GetMatchSeconds(): number?
    return GameMode.GetActiveMode().Seconds or (GameMode.Config.UseMatchTimer and GameMode.Config.MatchTime or nil)
end

--- Attributes mirrored onto `workspace` so client code and the mod panel can read the mode.
GameMode.Attributes = {
    --- Read by `Hitbox` — with this on, anyone can damage anyone regardless of role.
    FriendlyFire = true,
    --- Read by `RoundManager` — how many players get the Killer role. Here it's everyone.
    KillersAllowed = math.huge,
    --- Read by UI to know which ruleset is live.
    FreeForAll = true,
}

--- The `StringValue` holding the current round state (`"Lobby"` / `"InRound"`).
local RoundState: StringValue = ReplicatedStorage.RoundInfo.CurrentState

function GameMode:Init()
    if not RunService:IsServer() then
        return
    end

    -- Set from code rather than from Studio attributes so a fresh clone of the place
    -- works without anyone having to remember to add them by hand.
    workspace:SetAttribute("FreeForAll", GameMode.Enabled)
    workspace:SetAttribute("FriendlyFire", GameMode.Enabled)

    -- `KillersAllowed` is consumed as a number by the round flow, so it gets a real
    -- number rather than `math.huge` (attributes can't hold infinity).
    if workspace:GetAttribute("KillersAllowed") == nil then
        workspace:SetAttribute("KillersAllowed", GameMode.Enabled and 32 or 1)
    end

    if GameMode.Config.SoloInStudio and RunService:IsStudio() then
        print("[The Ultimate Showdown] Studio session — one player is enough to start a round. (GameMode.Config.SoloInStudio)")
    end

    -- Both of these exist in the original engine but are never initialised anywhere,
    -- which silently disables cooldowns and charges on a fresh place. Default them on.
    if workspace:GetAttribute("CooldownsEnabled") == nil then
        workspace:SetAttribute("CooldownsEnabled", true)
    end
    if workspace:GetAttribute("ChargesEnabled") == nil then
        workspace:SetAttribute("ChargesEnabled", true)
    end
end

--[=[
    How many players a round actually needs to start.

    A FUNCTION rather than a mutated config value on purpose. Overwriting
    `Config.MinimumFighters` from `GameMode:Init` would only work if that ran before
    `RoundManager:Init` copies it into `TimeManager` — and nothing guarantees that order,
    since one lives in ReplicatedStorage and the other in ServerScriptService. Resolving it
    at the point of use removes the dependency entirely.
]=]
function GameMode.GetMinimumFighters(): number
    if GameMode.Config.SoloInStudio and RunService:IsStudio() then
        return 1
    end

    -- Bots fill the arena, so a lone player still gets a full round.
    if GameMode.Config.Bots and GameMode.Config.Bots.Enabled then
        return 1
    end

    return GameMode.Config.MinimumFighters
end

--[=[
    How long the intermission actually runs for.

    Same shape and same reasoning as `GetMinimumFighters` — resolved at the point of use
    rather than written over `Config` in `Init`, so it can't depend on which module
    initialises first.
]=]
function GameMode.GetLobbyTime(): number
    if RunService:IsStudio() then
        return GameMode.Config.LobbyTimeInStudio
    end

    return GameMode.Config.LobbyTime
end

--- `true` when rounds and an intermission are running, rather than the open arena.
function GameMode.IsRoundBased(): boolean
    return GameMode.Enabled and GameMode.UseRounds
end

--[=[
    `true` when a live round is counting down to something.

    A function rather than a bare read of `Config.UseMatchTimer` because it also has to be
    false in the open arena, which has no rounds to time — the HUD and the round flow both
    want one question answered ("is there a clock?"), not two.
]=]
function GameMode.HasMatchTimer(): boolean
    return GameMode.IsRoundBased() and GameMode.GetMatchSeconds() ~= nil
end

--[=[
    Returns `true` while the arena is up and holding a fight.

    In round mode that means a round is actually in progress. In the open arena it's true
    for the life of the server.
]=]
function GameMode.IsArenaOpen(): boolean
    return RoundState.Value == "InRound"
end

--- Returns every alive fighter character currently in the arena.
---
--- Everyone shares the `Killer` role here, so this can't use the role split the way the
--- classic mode does — it walks the player folder directly instead.
function GameMode.GetAliveFighters(): {Model}
    local Fighters = {}

    for _, Char: Model in workspace.Players:GetChildren() do
        local Role = Char:FindFirstChild("Role")
        if not Role or Role.Value == "Spectator" then
            continue
        end

        if Char:GetAttribute("Dead") == true then
            continue
        end

        local Humanoid = Char:FindFirstChildWhichIsA("Humanoid")
        if not Humanoid or Humanoid.Health <= 0 then
            continue
        end

        table.insert(Fighters, Char)
    end

    return Fighters
end

--- Returns the killstreak announcement for a given streak count, or `nil` if this
--- streak isn't a milestone.
function GameMode.GetKillstreakMessage(streak: number): string?
    return GameMode.Config.KillstreakTiers[streak]
end

return GameMode
