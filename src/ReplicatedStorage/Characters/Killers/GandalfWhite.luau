local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Gandalf the White", Role="Support", Health=1220, Speed=10.6, Sprint=26, Color={255,228,160},
    Bio="A white-robed wizard with radiant magic and restorative power.",
    Moves={
        {"White Staff", "melee", 37, 8, 2.1},
        {"White Light", "beam", 81, 52, 14},
        {"Renewal", "heal", 0, 0, 24},
        {"Radiant Wave", "area", 91, 17, 23},
    }
})
