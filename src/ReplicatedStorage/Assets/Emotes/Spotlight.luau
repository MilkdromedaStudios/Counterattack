--[=[
    SPOTLIGHT — Roblox's R6 point, a drum roll, and the whole arena's light on you.
    Effects: a beam of light from above, a bright spot on the floor, twinkling stars,
    and a "!" over your head.
]=]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Emote = require(ReplicatedStorage.Classes.Emote)
local EmoteFX = require(ReplicatedStorage.Modules.EmoteFX)

local WARM = Color3.fromRGB(255, 240, 200)

return Emote.New({
    Config = {
        Name = "Spotlight",
        Quote = "\"You. Yes, you. You're next.\"",
        Author = "The Ultimate Showdown",
        Price = 500,
    },
    AnimationIds = "rbxassetid://128853357", -- Roblox R6 point
    SoundIds = "rbxassetid://1840444182", -- APM: Drum Rolls (A)
    SpeedMultiplier = 0,

    Behaviour = function(self, char)
        EmoteFX.LoopTrack(self)
        EmoteFX.Start(char, function(fx)
            -- The beam: a tall, faint cylinder of light, with a real SpotLight at its top.
            fx:Prop({
                Name = "Beam", Shape = Enum.PartType.Cylinder, Size = Vector3.new(22, 5, 5),
                Material = Enum.Material.Neon, Color = WARM, Transparency = 0.85,
            }, CFrame.new(0, 8, 0) * CFrame.Angles(0, 0, math.rad(90)))
            local lamp = fx:Prop({Name = "Lamp", Size = Vector3.one * 0.3, Transparency = 1}, CFrame.new(0, 19, 0))
            local spot = Instance.new("SpotLight")
            spot.Face, spot.Angle, spot.Brightness, spot.Range, spot.Color = Enum.NormalId.Bottom, 40, 6, 30, WARM
            spot.Parent = lamp
            fx:Prop({
                Name = "Spot", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.1, 6, 6),
                Material = Enum.Material.Neon, Color = WARM, Transparency = 0.4,
            }, CFrame.new(0, -2.95, 0) * CFrame.Angles(0, 0, math.rad(90)))
            fx:Emitter(fx:Attachment(Vector3.new(0, 1, 0)), {
                Color = ColorSequence.new(WARM), Size = EmoteFX.Fade(0.4, 0),
                Lifetime = NumberRange.new(0.8, 1.5), Rate = 12, Speed = NumberRange.new(0.5, 1.5),
                SpreadAngle = Vector2.new(180, 180), Shape = Enum.ParticleEmitterShape.Cylinder,
                LightEmission = 1, Rotation = NumberRange.new(0, 360),
            })
            fx:Every(1.2, function()
                fx:Pop("!", Color3.fromRGB(255, 80, 80), Vector3.new(0, 3.4, 0))
            end)
        end)
    end,
    OnStop = function(_, char)
        EmoteFX.Stop(char)
    end,
})
