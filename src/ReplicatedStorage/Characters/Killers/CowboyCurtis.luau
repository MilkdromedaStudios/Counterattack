local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Cowboy Curtis", Role="Tactician", Health=1120, Speed=11.3, Sprint=27, Color={232,194,103},
    Bio="A cowboy-themed fighter with a fictional lasso and riding-inspired movement.",
    Moves={
        {"Cowboy Strike", "melee", 34, 6, 1.8},
        {"Lasso", "pull", 53, 26, 14},
        {"Trail Sprint", "speed", 0, 0, 16},
        {"Rodeo Rush", "dash", 77, 18, 20},
    }
})
