local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Terminator", Role="Ranged", Health=1530, Speed=10, Sprint=24, Color={213,68,67},
    Bio="A relentless robot built around targeting, strength and durability.",
    Moves={
        {"Steel Grip", "melee", 43, 7, 2.2},
        {"Integrated Weapon", "burst", 82, 60, 14},
        {"Targeting Scan", "reveal", 0, 36, 16},
        {"Repair Protocol", "heal", 0, 0, 27},
    }
})
