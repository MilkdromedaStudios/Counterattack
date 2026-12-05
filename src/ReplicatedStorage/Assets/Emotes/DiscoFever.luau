--[=[
    DISCO FEVER — Roblox's R6 dance, a disco track, and a disco ball over your head.
    Effects: a spinning mirror ball, a colour-cycling light, rainbow sparkles at your
    feet and a glowing floor tile that changes colour on the beat.
]=]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Emote = require(ReplicatedStorage.Classes.Emote)
local EmoteFX = require(ReplicatedStorage.Modules.EmoteFX)

local COLORS = {
    Color3.fromRGB(255, 60, 180), Color3.fromRGB(80, 160, 255), Color3.fromRGB(120, 255, 140),
    Color3.fromRGB(255, 220, 60), Color3.fromRGB(190, 90, 255),
}

return Emote.New({
    Config = {
        Name = "Disco Fever",
        Quote = "\"Clear the floor.\"",
        Author = "The Ultimate Showdown",
        Price = 600,
    },
    AnimationIds = { -- Roblox R6 dance, three variations
        "rbxassetid://182435998", "rbxassetid://182491037", "rbxassetid://182491065",
    },
    SoundIds = "rbxassetid://1841352457", -- APM: Discoball (a)
    SpeedMultiplier = 0,

    Behaviour = function(self, char)
        EmoteFX.LoopTrack(self)
        EmoteFX.Start(char, function(fx)
            local ball = fx:Prop({
                Name = "DiscoBall", Shape = Enum.PartType.Ball, Size = Vector3.one * 1.6,
                Material = Enum.Material.Glass, Reflectance = 0.8, Color = Color3.fromRGB(220, 220, 235),
            }, CFrame.new(0, 5.2, 0))
            local weld = ball:FindFirstChildOfClass("Weld")
            fx:Emitter(ball, {
                Color = EmoteFX.Gradient(COLORS), Size = EmoteFX.Fade(0.3, 0),
                Lifetime = NumberRange.new(0.4, 0.8), Rate = 40, Speed = NumberRange.new(6, 10),
                SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
            })
            local light = fx:Light(COLORS[1], 3, 18)
            local floor = fx:Prop({
                Name = "DanceFloor", Size = Vector3.new(6, 0.1, 6), Material = Enum.Material.Neon,
                Transparency = 0.55, Color = COLORS[1],
            }, CFrame.new(0, -2.95, 0))
            fx:Emitter(fx:Attachment(Vector3.new(0, -2.8, 0)), {
                Color = EmoteFX.Gradient(COLORS), Size = EmoteFX.Fade(0.4, 0),
                Lifetime = NumberRange.new(0.6, 1.2), Rate = 25, Speed = NumberRange.new(2, 4),
                SpreadAngle = Vector2.new(70, 70), Acceleration = Vector3.new(0, 3, 0), LightEmission = 1,
            })
            local spin = 0
            fx:Every(0.05, function(n)
                spin += math.rad(12)
                if weld then weld.C0 = CFrame.new(0, 5.2, 0) * CFrame.Angles(0, spin, 0) end
                if n % 10 == 0 then -- every half second, on the beat
                    local c = COLORS[(n // 10) % #COLORS + 1]
                    light.Color, floor.Color = c, c
                end
            end)
        end)
    end,
    OnStop = function(_, char)
        EmoteFX.Stop(char)
    end,
})
