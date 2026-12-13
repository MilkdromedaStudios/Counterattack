--[=[
    ARENA STORM — the shrinking arena.

    A round can't be won by hiding: after `Storm.Delay` seconds a glowing wall closes in
    on the middle of the map over `Storm.ShrinkTime` seconds, down to `Storm.FinalRadius`.
    Anyone outside it (players and bots alike) loses `Storm.DamagePercent` of their max
    health every second, so the whole lobby gets pushed into one ever-smaller brawl.

    RoundManager calls `Start(broadcast)` when a round's intro ends and `Stop()` whenever
    the round is torn down. The ring is mirrored onto `workspace` as the `StormCenter`
    (Vector3) and `StormRadius` (number) attributes, which is how the bots know to get
    back inside.

    Settings live in `GameMode.Config.Storm`.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameMode = require(ReplicatedStorage.Modules.GameMode)
local ServerCharacterManager = require(ServerScriptService.Managers.ServerCharacterManager)

local SEGMENTS = 48 -- wall panels around the ring (a box ring is visible from both sides)
local WALL_HEIGHT = 260
local TICK = 0.25

local ArenaStorm = {
    Running = false,
    Thread = nil :: thread?,
    Wall = nil :: Model?,
}

local function Config()
    return GameMode.Config.Storm
end

local function Flat(v: Vector3): Vector3
    return Vector3.new(v.X, 0, v.Z)
end

--- The middle of the fight and a ring that starts outside everything that matters:
--- every spawn point and every fighter.
local function Bounds(): (Vector3?, number?)
    local points = {}
    local folder = ServerCharacterManager.FindSpawnPointsFolder()
    if folder then
        for _, d in folder:GetDescendants() do
            if d:IsA("BasePart") then table.insert(points, d.Position) end
        end
    end
    if #points < 2 then
        local map = workspace:FindFirstChild("Map")
        if map and map:IsA("Model") then
            local cf, size = map:GetBoundingBox()
            table.insert(points, (cf * CFrame.new(size.X / 2, 0, size.Z / 2)).Position)
            table.insert(points, (cf * CFrame.new(-size.X / 2, 0, -size.Z / 2)).Position)
        end
    end
    for _, char in GameMode.GetAliveFighters() do
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then table.insert(points, root.Position) end
    end
    if #points < 2 then return nil, nil end

    local sum = Vector3.zero
    for _, p in points do sum += p end
    local center = sum / #points
    local radius = 0
    for _, p in points do
        radius = math.max(radius, Flat(p - center).Magnitude)
    end
    return center, math.max(radius + Config().StartPadding, Config().FinalRadius + 10)
end

local function BuildWall(): Model
    local wall = Instance.new("Model")
    wall.Name = "ArenaStorm"
    for i = 1, SEGMENTS do
        local panel = Instance.new("Part")
        panel.Name = "StormWall"..i
        panel.Anchored = true
        panel.CanCollide, panel.CanTouch, panel.CanQuery = false, false, false
        panel.CastShadow = false
        panel.Material = Enum.Material.ForceField
        panel.Color = Config().Color
        panel.Transparency = 0.2
        panel.Parent = wall
    end
    local parent = workspace:FindFirstChild("Map")
    wall.Parent = parent and (parent:FindFirstChild("InGame") or parent) or workspace
    return wall
end

local function PlaceWall(wall: Model, center: Vector3, radius: number)
    local width = 2 * math.pi * radius / SEGMENTS + 0.5
    local y = center.Y + WALL_HEIGHT / 2 - 40
    for i, panel in wall:GetChildren() do
        local angle = (i - 1) / SEGMENTS * math.pi * 2
        local pos = Vector3.new(center.X + math.cos(angle) * radius, y, center.Z + math.sin(angle) * radius)
        panel.Size = Vector3.new(width, WALL_HEIGHT, 0.6)
        panel.CFrame = CFrame.lookAt(pos, Vector3.new(center.X, y, center.Z))
    end
end

--- `true` if `position` is outside the current ring (always `false` with no storm).
function ArenaStorm.IsOutside(position: Vector3): boolean
    local center = workspace:GetAttribute("StormCenter")
    local radius = workspace:GetAttribute("StormRadius")
    if typeof(center) ~= "Vector3" or type(radius) ~= "number" then return false end
    return Flat(position - center).Magnitude > radius
end

--- Starts the storm for this round. `broadcast(text)` posts to the arena feed.
function ArenaStorm.Start(broadcast: ((string) -> ())?)
    ArenaStorm.Stop()
    local config = Config()
    if not (config and config.Enabled) then return end
    local center, startRadius = Bounds()
    if not center or not startRadius then
        warn("[ArenaStorm] No spawn points or map to centre the storm on; skipped this round.")
        return
    end
    ArenaStorm.Running = true
    local say = broadcast or function() end

    ArenaStorm.Thread = task.spawn(function()
        local finalRadius = math.min(config.FinalRadius, startRadius)
        local wall = BuildWall()
        ArenaStorm.Wall = wall
        workspace:SetAttribute("StormCenter", center)
        workspace:SetAttribute("StormRadius", startRadius)
        PlaceWall(wall, center, startRadius)

        say(("The storm closes in %d seconds. Stay inside the ring!"):format(config.Delay))
        local startedAt = os.clock()
        local warned, closed = false, false
        local tickDamageAt = os.clock()
        while ArenaStorm.Running and wall.Parent do
            local elapsed = os.clock() - startedAt - config.Delay
            local t = math.clamp(elapsed / config.ShrinkTime, 0, 1)
            local radius = startRadius + (finalRadius - startRadius) * t
            if elapsed >= 0 and not warned then
                warned = true
                say("THE ARENA IS SHRINKING!")
            end
            if t >= 1 and not closed then
                closed = true
                say("The storm has closed. Nowhere left to run!")
            end
            workspace:SetAttribute("StormRadius", radius)
            PlaceWall(wall, center, radius)

            -- Damage once a second, harder the longer the storm has been closing.
            if os.clock() - tickDamageAt >= 1 then
                tickDamageAt = os.clock()
                local percent = config.DamagePercent * (1 + t * (config.LateMultiplier - 1))
                for _, char in GameMode.GetAliveFighters() do
                    local root = char:FindFirstChild("HumanoidRootPart")
                    local hum = char:FindFirstChildWhichIsA("Humanoid")
                    if root and hum and Flat(root.Position - center).Magnitude > radius then
                        hum:TakeDamage(hum.MaxHealth * percent / 100)
                    end
                end
            end
            task.wait(TICK)
        end
    end)
end

--- Removes the storm. Safe to call when none is running.
function ArenaStorm.Stop()
    ArenaStorm.Running = false
    if ArenaStorm.Thread and ArenaStorm.Thread ~= coroutine.running() then
        pcall(task.cancel, ArenaStorm.Thread)
    end
    ArenaStorm.Thread = nil
    if ArenaStorm.Wall then
        ArenaStorm.Wall:Destroy()
        ArenaStorm.Wall = nil
    end
    workspace:SetAttribute("StormCenter", nil)
    workspace:SetAttribute("StormRadius", nil)
end

return ArenaStorm
