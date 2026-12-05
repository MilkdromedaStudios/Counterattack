--[=[
    VICTORY LAP — Roblox's R6 cheer, a fanfare, and confetti cannons going off.
    Effects: confetti bursts every 1.4 s, a ring of gold sparkles, a warm gold glow.
]=]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Emote = require(ReplicatedStorage.Classes.Emote)
local EmoteFX = require(ReplicatedStorage.Modules.EmoteFX)

local GOLD = Color3.fromRGB(255, 205, 70)
local CONFETTI = {
    Color3.fromRGB(255, 80, 90), Color3.fromRGB(255, 205, 70), Color3.fromRGB(80, 200, 255),
    Color3.fromRGB(120, 255, 120), Color3.fromRGB(220, 120, 255),
}

return Emote.New({
    Config = {
        Name = "Victory Lap",
        Quote = "\"Was there ever any doubt?\"",
        Author = "The Ultimate Showdown",
        Price = 400,
    },
    AnimationIds = "rbxassetid://129423030", -- Roblox R6 cheer
    SoundIds = "rbxassetid://1839902860", -- APM: Victory Fanfare (b)
    SpeedMultiplier = 0,

    Behaviour = function(self, char)
        EmoteFX.LoopTrack(self)
        EmoteFX.Start(char, function(fx)
            fx:Light(GOLD, 2, 14)
            fx:Emitter(fx:Attachment(Vector3.new(0, -2.6, 0)), {
                Color = ColorSequence.new(GOLD), Size = EmoteFX.Fade(0.35, 0),
                Lifetime = NumberRange.new(0.8, 1.4), Rate = 30, Speed = NumberRange.new(1, 3),
                SpreadAngle = Vector2.new(180, 0), Shape = Enum.ParticleEmitterShape.Cylinder,
                ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, LightEmission = 1,
                Acceleration = Vector3.new(0, 4, 0),
            })
            local cannon = fx:Emitter(fx:Attachment(Vector3.new(0, 2.5, 0)), {
                Color = EmoteFX.Gradient(CONFETTI), Size = NumberSequence.new(0.25),
                Lifetime = NumberRange.new(1.5, 2.5), Rate = 0, Speed = NumberRange.new(18, 28),
                SpreadAngle = Vector2.new(40, 40), Acceleration = Vector3.new(0, -22, 0), Drag = 2,
                Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-300, 300),
                LightEmission = 0.2, EmissionDirection = Enum.NormalId.Top,
            })
            fx:Every(1.4, function()
                cannon:Emit(45)
            end)
        end)
    end,
    OnStop = function(_, char)
        EmoteFX.Stop(char)
    end,
})
