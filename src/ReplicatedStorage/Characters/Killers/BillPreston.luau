local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Bill S. Preston", Role="Support", Health=1030, Speed=11.8, Sprint=28, Color={237,210,138},
    Bio="A musician who turns rhythm and teamwork into fictional arena techniques.",
    Moves={
        {"Power Chord", "melee", 30, 7, 1.7},
        {"Amplifier Wave", "area", 72, 16, 13},
        {"Excellent Rhythm", "speed", 0, 0, 17},
        {"Encore", "heal", 0, 0, 24},
    }
})
