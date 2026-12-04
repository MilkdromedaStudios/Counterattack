local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Optimus Prime", Role="Tank", Health=1680, Speed=9.8, Sprint=24, Color={200,56,54},
    Bio="A durable robotic hero who arrived to save the day.",
    Moves={
        {"Steel Fist", "melee", 49, 8, 2.6},
        {"Energon Charge", "dash", 80, 20, 17},
        {"Rescue Pulse", "area", 70, 16, 15},
        {"Armor Lock", "guard", 0, 0, 24},
    }
})
