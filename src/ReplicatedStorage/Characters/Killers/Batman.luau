local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Batman", Role="Tactician", Health=1120, Speed=11.8, Sprint=27, Color={244,202,65},
    Bio="A stealthy martial artist with gadgets and a powerful vehicle charge.",
    Moves={
        {"Martial Arts", "melee", 31, 6, 1.5},
        {"Batgrenade", "blast", 68, 42, 13},
        {"Gun", "beam", 52, 55, 10},
        {"Batmobile", "car", 105, 24, 27},
        {"Stealth", "stealth", 0, 0, 22},
    }
})
