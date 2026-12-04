local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Robocop", Role="Ranged", Health=1500, Speed=9.8, Sprint=23, Color={37,42,52},
    Bio="A cybernetic law enforcer with integrated weapons and durable armor.",
    Moves={
        {"Servo Punch", "melee", 40, 7, 2.1},
        {"Built-in Blaster", "burst", 77, 62, 13},
        {"Target Lock", "snare", 50, 42, 16},
        {"Cyber Armor", "guard", 0, 0, 24},
    }
})
