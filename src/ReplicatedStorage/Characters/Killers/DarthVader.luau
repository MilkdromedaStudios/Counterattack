local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Darth Vader", Role="Controller", Health=1420, Speed=10.2, Sprint=24, Color={249,58,68},
    Bio="A dark warrior with a lightsaber and telekinetic Force powers.",
    Moves={
        {"Lightsaber", "melee", 48, 9, 2.4},
        {"Force Push", "area", 76, 17, 14},
        {"Force Grip", "snare", 62, 32, 17},
        {"Force Pull", "pull", 75, 32, 21},
    }
})
