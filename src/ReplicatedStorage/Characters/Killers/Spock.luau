local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Spock", Role="Controller", Health=1150, Speed=11, Sprint=26, Color={37,40,49},
    Bio="A Vulcan with exceptional strength, intelligence and a nerve pinch.",
    Moves={
        {"Vulcan Strike", "melee", 35, 6, 1.8},
        {"Nerve Pinch", "snare", 68, 8, 14},
        {"Logical Focus", "guard", 0, 0, 20},
        {"Vulcan Rush", "dash", 64, 14, 17},
    }
})
