local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Chuck Norris", Role="Brawler", Health=1350, Speed=11.2, Sprint=27, Color={199,132,86},
    Bio="A superhuman martial arts fighter who defeated Batman in the fictional battle.",
    Moves={
        {"Roundhouse Kick", "melee", 47, 8, 2.2},
        {"Super Kick", "dash", 89, 17, 15},
        {"Martial Focus", "guard", 0, 0, 20},
        {"Roundhouse Storm", "area", 100, 13, 24},
    }
})
