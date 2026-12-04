local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Hulk Hogan", Role="Brawler", Health=1400, Speed=10.8, Sprint=26, Color={185,48,53},
    Bio="A wrestler built for physical strength, big attacks and sustained defense.",
    Moves={
        {"Big Boot", "melee", 44, 7, 2.1},
        {"Leg Drop", "area", 83, 11, 15},
        {"Ring Rush", "dash", 72, 17, 16},
        {"Hulk Up", "guard", 0, 0, 22},
    }
})
