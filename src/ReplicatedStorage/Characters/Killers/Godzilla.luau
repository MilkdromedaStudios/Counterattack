local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Godzilla", Role="Tank", Health=1800, Speed=9.4, Sprint=23, Color={81,216,237},
    Bio="A giant monster whose bite caught Optimus Prime. Heavy attacks trade mobility for durability.",
    Moves={
        {"Bite", "melee", 52, 8, 2.8},
        {"Tail Sweep", "area", 82, 15, 12},
        {"Atomic Breath", "beam", 105, 60, 19},
        {"Titan Hide", "guard", 0, 0, 25},
    }
})
