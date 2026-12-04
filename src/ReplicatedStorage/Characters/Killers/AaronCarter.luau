local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Aaron Carter", Role="Chaser", Health=1000, Speed=12.2, Sprint=29, Color={226,192,144},
    Bio="A nimble hand-to-hand fighter who overcame Shaq in the fictional showdown.",
    Moves={
        {"Quick Punch", "melee", 29, 5, 1.3},
        {"Rhythm Combo", "combo", 62, 7, 10},
        {"Sidestep", "speed", 0, 0, 15},
        {"Comeback", "heal", 0, 0, 27},
    }
})
