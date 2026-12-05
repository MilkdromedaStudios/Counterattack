--[=[
    STORM CALLER — Roblox's R6 dance, thunder, and lightning striking all around you.
    Effects: a dark cloud overhead, jagged neon bolts hitting the ground nearby with a
    blue flash and a spark burst, and crackling static on your body.
]=]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Emote = require(ReplicatedStorage.Classes.Emote)
local EmoteFX = require(ReplicatedStorage.Modules.EmoteFX)

local BOLT = Color3.fromRGB(150, 210, 255)

-- One jagged bolt from `top` to `bottom`, as a chain of thin neon segments.
local function Bolt(fx, top: Vector3, bottom: Vector3)
    local points = {top}
    local steps = 6
    for i = 1, steps - 1 do
        local p = top:Lerp(bottom, i / steps)
        table.insert(points, p + Vector3.new(math.random(-15, 15) / 10, 0, math.random(-15, 15) / 10))
    end
    table.insert(points, bottom)
    for i = 1, #points - 1 do
        local a, b = points[i], points[i + 1]
        fx:Flash({
            Size = Vector3.new(0.25, 0.25, (b - a).Magnitude), CFrame = CFrame.lookAt((a + b) / 2, b),
            Color = BOLT, Transparency = 0,
        }, 0.25)
    end
end

return Emote.New({
    Config = {
        Name = "Storm Caller",
        Quote = "\"Forecast: you.\"",
        Author = "The Ultimate Showdown",
        Price = 800,
    },
    AnimationIds = { -- Roblox R6 dance 3
        "rbxassetid://182436935", "rbxassetid://182491368", "rbxassetid://182491423",
    },
    SoundIds = "rbxassetid://1844961444", -- APM: Storm And Thunder
    SpeedMultiplier = 0,

    Behaviour = function(self, char)
        EmoteFX.LoopTrack(self)
        EmoteFX.Start(char, function(fx)
            fx:Emitter(fx:Attachment(Vector3.new(0, 9, 0)), {
                Texture = EmoteFX.Textures.Smoke, Color = ColorSequence.new(Color3.fromRGB(45, 45, 60)),
                Size = EmoteFX.Fade(5, 7), Transparency = EmoteFX.Fade(0.35, 1),
                Lifetime = NumberRange.new(2, 3), Rate = 12, Speed = NumberRange.new(0.5, 1),
                SpreadAngle = Vector2.new(180, 20), LightEmission = 0, Shape = Enum.ParticleEmitterShape.Box,
            })
            fx:Emitter(fx:Attachment(), {
                Color = ColorSequence.new(BOLT), Size = EmoteFX.Fade(0.3, 0),
                Lifetime = NumberRange.new(0.1, 0.25), Rate = 35, Speed = NumberRange.new(4, 8),
                SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
            })
            local flash = fx:Light(BOLT, 0, 30)
            local sparks = fx:Emitter(fx:Attachment(Vector3.new(0, -2.8, 0)), {
                Color = ColorSequence.new(BOLT), Size = EmoteFX.Fade(0.35, 0),
                Lifetime = NumberRange.new(0.3, 0.6), Rate = 0, Speed = NumberRange.new(10, 18),
                SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -30, 0), LightEmission = 1,
            })
            fx:Every(0.8, function()
                local root = fx.root.Position
                local angle = math.random() * math.pi * 2
                local dist = math.random(4, 9)
                local ground = root + Vector3.new(math.cos(angle) * dist, -3, math.sin(angle) * dist)
                Bolt(fx, ground + Vector3.new(0, 14, 0), ground)
                fx:Flash({Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 4, 4), Color = BOLT,
                    CFrame = CFrame.new(ground) * CFrame.Angles(0, 0, math.rad(90)), Transparency = 0.2}, 0.4)
                sparks:Emit(20)
                flash.Brightness = 6
                task.delay(0.12, function()
                    if flash.Parent then flash.Brightness = 0 end
                end)
            end)
        end)
    end,
    OnStop = function(_, char)
        EmoteFX.Stop(char)
    end,
})
