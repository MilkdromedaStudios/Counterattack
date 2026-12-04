local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Care Bears", Role="Support", Health=1180, Speed=10.7, Sprint=26, Color={255,231,137},
    Bio="A representative Care Bear fighter whose rainbow stare struck Lincoln and Optimus Prime.",
    Moves={
        {"Bear Hug", "melee", 33, 7, 1.9},
        {"Care Bear Stare", "beam", 88, 54, 16},
        {"Rainbow Wave", "area", 75, 16, 19},
        {"Care Shield", "guard", 0, 0, 23},
    }
})
