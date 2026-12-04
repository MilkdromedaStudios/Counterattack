local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Theodore Logan", Role="Support", Health=1040, Speed=11.7, Sprint=28, Color={227,216,193},
    Bio="The other half of the musical duo, using rhythm and momentum.",
    Moves={
        {"Riff Strike", "melee", 32, 7, 1.8},
        {"Sonic Riff", "beam", 70, 38, 12},
        {"Duo Momentum", "speed", 0, 0, 16},
        {"Encore Wave", "area", 85, 15, 23},
    }
})
