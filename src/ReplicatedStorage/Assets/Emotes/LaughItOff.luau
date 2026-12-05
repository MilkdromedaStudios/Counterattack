--[=[
    LAUGH IT OFF — Roblox's R6 laugh, a goofy tune, and "HA!"s bubbling out of you.
    Effects: floating HA / HAHA / LOL text, little yellow sparkles, tears of joy.
]=]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Emote = require(ReplicatedStorage.Classes.Emote)
local EmoteFX = require(ReplicatedStorage.Modules.EmoteFX)

local WORDS = {"HA!", "HAHA", "HA HA!", "LOL", "HEHE"}
local COLORS = {Color3.fromRGB(255, 230, 80), Color3.fromRGB(255, 160, 60), Color3.fromRGB(255, 255, 255)}

return Emote.New({
    Config = {
        Name = "Laugh It Off",
        Quote = "\"That's it? That's the hit?\"",
        Author = "The Ultimate Showdown",
        Price = 300,
    },
    AnimationIds = "rbxassetid://129423131", -- Roblox R6 laugh
    SoundIds = "rbxassetid://9047837288", -- APM: Playful Promenade
    SpeedMultiplier = 0,

    Behaviour = function(self, char)
        EmoteFX.LoopTrack(self)
        EmoteFX.Start(char, function(fx)
            fx:Emitter(fx:Attachment(Vector3.new(0, 1.6, -0.5)), {
                Color = ColorSequence.new(Color3.fromRGB(120, 200, 255)), Size = EmoteFX.Fade(0.2, 0.05),
                Lifetime = NumberRange.new(0.5, 0.8), Rate = 10, Speed = NumberRange.new(3, 5),
                SpreadAngle = Vector2.new(25, 60), Acceleration = Vector3.new(0, -25, 0), LightEmission = 0.3,
            })
            fx:Emitter(fx:Attachment(Vector3.new(0, 2, 0)), {
                Color = EmoteFX.Gradient(COLORS), Size = EmoteFX.Fade(0.3, 0),
                Lifetime = NumberRange.new(0.6, 1), Rate = 15, Speed = NumberRange.new(2, 4),
                SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
            })
            fx:Every(0.55, function(n)
                fx:Pop(WORDS[math.random(1, #WORDS)], COLORS[(n % #COLORS) + 1],
                    Vector3.new(math.random(-15, 15) / 10, 3.2, 0))
            end)
        end)
    end,
    OnStop = function(_, char)
        EmoteFX.Stop(char)
    end,
})
