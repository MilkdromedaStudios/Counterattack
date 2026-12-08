--[=[
    ANTI-FLY — kicks a player whose character stays off the ground for too long.

    Every `TimeBetweenChecks` seconds it casts a few short rays down from around the
    HumanoidRootPart. A character counts as grounded when a ray hits something. One that
    goes `MaximumFlyTime` seconds without being grounded is kicked.

    Things that are NOT flying, and never count towards the timer:
      * Standing on the floor with a tall rig. The rays reach from the root to the bottom
        of the character's own model, plus `GroundMargin`, so long legs (Enderman's root
        is 7.5 studs above his feet) still touch the floor. They used to be half the
        model's height plus 1.25 studs, which stopped short of Enderman's feet, so he was
        kicked for "flying" while standing still.
      * Flight abilities that are part of a fighter's kit, while they run (see
        `AbilityAttributes`). Tails can fly for 20 seconds, twice the limit.
      * Falling or gliding down, and being flung (big vertical speed either way).
      * Sitting, an anchored root (intros, freezes), or a dead character.
]=]

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Utils = require(ReplicatedStorage.Modules.Utils)
local CommonFunctions = require(ServerScriptService.System.CommonFunctions)

local AntiFly = {
    TimeBetweenChecks = 0.5,
    MaximumFlyTime = 10,
    --- Extra studs the rays reach past the bottom of the character.
    GroundMargin = 1.5,
    --- Moving down faster than this (studs/second) is falling or gliding, not flying.
    DescentSpeed = 2,
    --- Vertical speed above this is a fling or a launch, not flying.
    FlingSpeed = 45,
    --- Character attributes set by flight abilities while they're in the air.
    AbilityAttributes = {
        "TailsFlying",
        "SupermanFlying",
        "SupermanLanding",
        "YoshiHovering",
        "KnucklesGliding",
        --- Any ability or system can set this to allow time in the air.
        "AntiFlyExempt",
    },
    VisualizeRays = false,
}

--- Characters already being watched, so a second setup call doesn't start a second loop.
local Watching: {[Model]: boolean} = setmetatable({}, {__mode = "k"}) :: any

function AntiFly:Init()
    Utils.Player.ObservePlayers(function(plr: Player)
        Utils.Character.ObserveCharacter(plr, function(char: Model)
            AntiFly._SetupCharacter(plr, char)
        end)
    end)
end

function AntiFly._SetupCharacter(player: Player, character: Model?)
    local char = character or player.Character
    if not char or Watching[char] then
        return
    end
    Watching[char] = true

    task.spawn(function()
        -- Called as the character spawns, so the root may not be there yet.
        local root = Utils.Character.GetRootPart(char) or char:WaitForChild("HumanoidRootPart", 10)
        if not root or not root:IsA("BasePart") then
            Watching[char] = nil
            return
        end

        local Params = RaycastParams.new()
        Params.FilterType = Enum.RaycastFilterType.Exclude
        Params.FilterDescendantsInstances = {char}

        local lastGrounded = time()

        while root and root.Parent and char and char.Parent do
            task.wait(AntiFly.TimeBetweenChecks)

            if AntiFly._IsAllowedInAir(char, root) or AntiFly._IsGrounded(char, root, Params) then
                lastGrounded = time()
                continue
            end

            if time() - lastGrounded >= AntiFly.MaximumFlyTime then
                CommonFunctions.KickPlayer(player, CommonFunctions.KickIDs.Flying)
                break
            end
        end
        Watching[char] = nil
    end)
end

--- `true` when being off the ground right now can't be cheating.
function AntiFly._IsAllowedInAir(model: Model, root: BasePart): boolean
    if not (model and root and root.Parent) or root.Anchored then
        return true
    end

    local Humanoid = model:FindFirstChildWhichIsA("Humanoid")
    if not Humanoid or Humanoid.Health <= 0 or Humanoid.Sit or Humanoid.SeatPart then
        return true
    end

    local VerticalSpeed = root.AssemblyLinearVelocity.Y
    if math.abs(VerticalSpeed) > AntiFly.FlingSpeed or VerticalSpeed < -AntiFly.DescentSpeed then
        return true
    end

    for _, Attribute in AntiFly.AbilityAttributes do
        if model:GetAttribute(Attribute) then
            return true
        end
    end

    return false
end

--- How far below the root the rays must reach: down to the bottom of the model, plus margin.
function AntiFly._RayLength(model: Model, root: BasePart): number
    local BoxCFrame, BoxSize = model:GetBoundingBox()
    local Bottom = BoxCFrame.Position.Y - BoxSize.Y / 2
    -- Never shorter than a standard R6 rig needs (root 3 studs above its feet).
    return math.max(root.Position.Y - Bottom, 3) + AntiFly.GroundMargin
end

function AntiFly._IsGrounded(model: Model, root: BasePart, Params: RaycastParams): boolean
    local RayLength = AntiFly._RayLength(model, root)

    for frontIndex = -1, 1 do
        for sideIndex = -1, 1 do
            local Origin = root.Position + (root.CFrame.RightVector * sideIndex) + (root.CFrame.LookVector * frontIndex)
            local Cast = workspace:Raycast(Origin, Vector3.new(0, -RayLength, 0), Params)

            if AntiFly.VisualizeRays then
                local Part = Instance.new("Part")
                Part.Anchored = true
                Part.CanCollide = false
                Part.CanTouch = false
                Part.CanQuery = false
                Part.Position = Origin - Vector3.new(0, RayLength / 2, 0)
                Part.Size = Vector3.new(0.1, RayLength, 0.1)
                Part.Material = Enum.Material.Neon
                Part.Color = Cast and Cast.Instance and Color3.fromRGB(255, 145, 0) or Color3.fromRGB(255, 72, 0)
                Part.Parent = workspace.TempObjectFolders
                Debris:AddItem(Part, 3)
            end

            if Cast and Cast.Instance then
                return true
            end
        end
    end

    return false
end

return AntiFly
