local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Mr. Rogers", Role="Balanced", Health=1300, Speed=11, Sprint=27, Color={245,230,208},
    Bio="The unlikely ultimate champion. His special moves are fictional gameplay interpretations.",
    Moves={
        {"Gentle Strike", "melee", 36, 6, 1.8},
        {"Neighborhood Calm", "guard", 0, 0, 17},
        {"Kindness", "heal", 0, 0, 25},
        {"Champion's Moment", "area", 96, 15, 26},
    }
})
