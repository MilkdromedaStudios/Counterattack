local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Abraham Lincoln", Role="Ranged", Health=1150, Speed=10.7, Sprint=25, Color={148,102,61},
    Bio="The song's fictional Lincoln uses a firearm, pole vaulting and a returning machete.",
    Moves={
        {"Machete", "melee", 38, 7, 1.9},
        {"AK-47", "burst", 72, 58, 12},
        {"Pole Vault", "vault", 48, 16, 15},
        {"Return Swing", "area", 85, 12, 23},
    }
})
