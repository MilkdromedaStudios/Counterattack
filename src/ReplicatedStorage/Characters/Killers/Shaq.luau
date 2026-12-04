local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Shaq", Role="Tank", Health=1450, Speed=10.4, Sprint=25, Color={255,211,79},
    Bio="A towering athlete who blocked Godzilla and battled Aaron Carter.",
    Moves={
        {"Shaq-Fu", "melee", 44, 7, 2.1},
        {"Power Dunk", "area", 78, 11, 13},
        {"Screen Block", "guard", 0, 0, 17},
        {"Fast Break", "dash", 66, 17, 16},
    }
})
