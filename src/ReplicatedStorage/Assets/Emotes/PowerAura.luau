--[=[
    POWER AURA — Roblox's R6 dance 2, a heroic theme, and you powering up.
    Effects: a flame aura rising off your body, embers, an orange glow, and a shockwave
    ring pulsing out across the floor.
]=]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Emote = require(ReplicatedStorage.Classes.Emote)
local EmoteFX = require(ReplicatedStorage.Modules.EmoteFX)

local FLAME = {Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 150, 40), Color3.fromRGB(220, 40, 20)}

return Emote.New({
    Config = {
        Name = "Power Aura",
        Quote = "\"This isn't even my final form.\"",
        Author = "The Ultimate Showdown",
        Price = 700,
    },
    AnimationIds = { -- Roblox R6 dance 2
        "rbxassetid://182436842", "rbxassetid://182491248", "rbxassetid://182491277",
    },
    SoundIds = "rbxassetid://1836104040", -- APM: Heroic Epic Theme
    SpeedMultiplier = 0,

    Behaviour = function(self, char)
        EmoteFX.LoopTrack(self)
        EmoteFX.Start(char, function(fx)
            fx:Emitter(fx:Attachment(Vector3.new(0, -1, 0)), {
                Texture = EmoteFX.Textures.Fire, Color = EmoteFX.Gradient(FLAME),
                Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0.2)}),
                Transparency = EmoteFX.Fade(0.2, 1), Lifetime = NumberRange.new(0.5, 0.9), Rate = 60,
                Speed = NumberRange.new(5, 9), SpreadAngle = Vector2.new(12, 12), LightEmission = 1,
                Shape = Enum.ParticleEmitterShape.Box, EmissionDirection = Enum.NormalId.Top,
            })
            fx:Emitter(fx:Attachment(), {
                Color = EmoteFX.Gradient(FLAME), Size = EmoteFX.Fade(0.2, 0),
                Lifetime = NumberRange.new(0.8, 1.4), Rate = 25, Speed = NumberRange.new(3, 6),
                SpreadAngle = Vector2.new(50, 50), Acceleration = Vector3.new(0, 6, 0), LightEmission = 1,
            })
            local glow = fx:Light(FLAME[2], 3, 16)
            fx:Every(1.1, function()
                local ring = fx:Flash({
                    Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.15, 2, 2), Color = FLAME[2],
                    CFrame = CFrame.new(fx.root.Position - Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, 0, math.rad(90)),
                    Transparency = 0.1,
                }, 0.6)
                TweenService:Create(ring, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    {Size = Vector3.new(0.15, 18, 18)}):Play()
                glow.Brightness = 6
                TweenService:Create(glow, TweenInfo.new(0.5), {Brightness = 3}):Play()
            end)
        end)
    end,
    OnStop = function(_, char)
        EmoteFX.Stop(char)
    end,
})
