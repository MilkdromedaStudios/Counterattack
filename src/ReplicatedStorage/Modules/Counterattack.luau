--[=[
    COUNTERATTACK — the one move every fighter has.

    Press it (C on keyboard, X on a gamepad, or the on-screen button) and for a split
    second (`Window`) every hit aimed at you bounces back: the attacker takes the damage
    instead of you. It then needs `Cooldown` seconds (3) before it can be used again.

    It belongs to no character, so it works the same for all of them: Showdown fighters,
    the original killers, and the bots (BotManager uses it from the AI).

    State lives on the character as two attributes, so the client can draw the cooldown
    and the server stays in charge:
      CounterUntil    server time the deflect window closes
      CounterReadyAt  server time it can be used again

    Server hooks: `CommonFunctions.DamagePlayer` (every player hit) and BotManager's
    `BotHit` (every bot hit) both call `TryReflect` before any damage lands.
]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Counterattack = {
    --- Seconds between uses.
    Cooldown = 3,
    --- Seconds the deflect lasts after pressing it.
    Window = 0.55,
    --- Share of the blocked hit that goes back to the attacker.
    ReflectScale = 1,
    --- Knockback on the attacker when a hit is reflected.
    Knockback = 38,
    Color = Color3.fromRGB(110, 225, 255),
    Key = Enum.KeyCode.C,
    GamepadKey = Enum.KeyCode.ButtonX,
    RemoteName = "Counterattack",

    --- Called as fn(defender, attacker, damage) after a reflect lands (BotManager listens).
    Listeners = {} :: {(Model, Model, number) -> ()},
}

local function Now(): number
    return workspace:GetServerTimeNow()
end

local function Alive(char: Model?): boolean
    if not char or not char.Parent or char:GetAttribute("Dead") then return false end
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    local role = char:FindFirstChild("Role")
    return hum ~= nil and hum.Health > 0 and (role == nil or role.Value ~= "Spectator")
end

--- Server time it is next usable.
function Counterattack.ReadyAt(char: Model): number
    return char:GetAttribute("CounterReadyAt") or 0
end

--- Seconds of cooldown left (0 when ready).
function Counterattack.Remaining(char: Model): number
    return math.max(0, Counterattack.ReadyAt(char) - Now())
end

function Counterattack.IsReady(char: Model): boolean
    return Counterattack.Remaining(char) <= 0
end

--- `true` while the deflect window is open.
function Counterattack.IsActive(char: Model): boolean
    return (char:GetAttribute("CounterUntil") or 0) > Now()
end

--------------------------------------------------------------------------------
-- VISUALS (server, replicated)
--------------------------------------------------------------------------------

local function InGameFolder(): Instance
    local ok, Combat = pcall(require, ReplicatedStorage.Modules.CombatUtils)
    return ok and Combat.GetInGameFolder() or workspace
end

local function Shield(char: Model, root: BasePart)
    local ball = Instance.new("Part")
    ball.Name = "CounterShield"
    ball.Shape = Enum.PartType.Ball
    ball.Size = Vector3.one * 7.5
    ball.Material = Enum.Material.ForceField
    ball.Color = Counterattack.Color
    ball.Transparency = 0.15
    ball.CanCollide, ball.CanTouch, ball.CanQuery, ball.Massless = false, false, false, true
    ball.CFrame = root.CFrame
    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1 = root, ball
    weld.Parent = ball
    ball.Parent = char
    TweenService:Create(ball, TweenInfo.new(Counterattack.Window, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        {Transparency = 1, Size = Vector3.one * 9}):Play()
    Debris:AddItem(ball, Counterattack.Window + 0.05)
end

local function Bolt(from: Vector3, to: Vector3)
    local length = (to - from).Magnitude
    if length < 0.1 then return end
    local folder = InGameFolder()
    local bolt = Instance.new("Part")
    bolt.Name = "CounterBolt"
    bolt.Anchored, bolt.CanCollide, bolt.CanTouch, bolt.CanQuery = true, false, false, false
    bolt.Material = Enum.Material.Neon
    bolt.Color = Counterattack.Color
    bolt.Size = Vector3.new(0.6, 0.6, length)
    bolt.CFrame = CFrame.lookAt((from + to) / 2, to)
    bolt.Parent = folder
    TweenService:Create(bolt, TweenInfo.new(0.3), {Transparency = 1, Size = Vector3.new(0.05, 0.05, length)}):Play()
    Debris:AddItem(bolt, 0.35)

    local flash = Instance.new("Part")
    flash.Name = "CounterFlash"
    flash.Shape = Enum.PartType.Ball
    flash.Anchored, flash.CanCollide, flash.CanTouch, flash.CanQuery = true, false, false, false
    flash.Material = Enum.Material.Neon
    flash.Color = Color3.new(1, 1, 1)
    flash.Size = Vector3.one * 2
    flash.CFrame = CFrame.new(to)
    flash.Parent = folder
    TweenService:Create(flash, TweenInfo.new(0.3), {Transparency = 1, Size = Vector3.one * 7}):Play()
    Debris:AddItem(flash, 0.35)
end

--------------------------------------------------------------------------------
-- SERVER
--------------------------------------------------------------------------------

--[=[
    Opens the deflect window on `char` if it's off cooldown. Server only.
    Returns `true` if it fired.
]=]
function Counterattack.Activate(char: Model?): boolean
    if not RunService:IsServer() or not Alive(char) then return false end
    local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
    -- Frozen during the round intro, like every other move.
    if not root or root.Anchored or not Counterattack.IsReady(char) then return false end
    local now = Now()
    char:SetAttribute("CounterUntil", now + Counterattack.Window)
    char:SetAttribute("CounterReadyAt", now + Counterattack.Cooldown)
    Shield(char, root)
    return true
end

-- Kill credit for a reflected hit goes to the defender, the same way a normal hit would.
local function Credit(attacker: Model, defender: Model)
    local killer = attacker:FindFirstChild("Killer")
    local defenderPlayer = Players:GetPlayerFromCharacter(defender)
    if killer and killer:IsA("ObjectValue") then
        killer.Value = defenderPlayer -- nil for a bot: BotManager's listener credits it
    end
    if not defenderPlayer then
        local hum = defender:FindFirstChildWhichIsA("Humanoid")
        attacker:SetAttribute("LastBotAttacker", hum and hum.DisplayName or defender.Name)
    end
end

--[=[
    Called by the damage code before a hit lands. If `target` has its deflect window
    open, `attacker` takes `damage` (times `ReflectScale`) instead, and this returns
    `true`: the caller must then drop the original hit.

    The reflected damage goes straight to the attacker's Humanoid rather than back
    through the damage code, so two fighters countering each other can't ping-pong.
]=]
function Counterattack.TryReflect(target: Model?, attacker: Model?, damage: number): boolean
    if not RunService:IsServer() or not target or not attacker or attacker == target then return false end
    if damage <= 0 or not Counterattack.IsActive(target) or not Alive(target) then return false end
    local targetRoot = target:FindFirstChild("HumanoidRootPart") :: BasePart?
    local attackerRoot = attacker:FindFirstChild("HumanoidRootPart") :: BasePart?
    local attackerHum = attacker:FindFirstChildWhichIsA("Humanoid")
    if not targetRoot then return false end
    -- The hit is deflected even when the attacker can't be hurt back (dead, protected).
    if attackerRoot and attackerHum and attackerHum.Health > 0 then
        Bolt(targetRoot.Position, attackerRoot.Position)
        local protected = attacker:GetAttribute("Invincible") == true or attacker:FindFirstChildOfClass("ForceField") ~= nil
        if not protected then
            local reflected = damage * Counterattack.ReflectScale
            Credit(attacker, target)
            attackerHum:TakeDamage(reflected)
            local away = attackerRoot.Position - targetRoot.Position
            away = Vector3.new(away.X, 0, away.Z)
            if away.Magnitude > 0.1 then
                attackerRoot.AssemblyLinearVelocity += away.Unit * Counterattack.Knockback + Vector3.new(0, 14, 0)
            end
            for _, listener in Counterattack.Listeners do
                task.spawn(listener, target, attacker, reflected)
            end
        end
    end
    return true
end

return Counterattack
