local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Captain Kirk", Role="Tactician", Health=1080, Speed=11.5, Sprint=27, Color={36,42,53},
    Bio="A Starfleet captain who uses technology, leadership and tactics.",
    Moves={
        {"Starfleet Strike", "melee", 31, 6, 1.6},
        {"Phaser", "beam", 71, 58, 12},
        {"Tactical Advance", "dash", 55, 16, 15},
        {"Command Focus", "guard", 0, 0, 20},
    }
})
