local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Lo-Pan", Role="Controller", Health=1080, Speed=10.6, Sprint=26, Color={117,227,188},
    Bio="A sorcerer who controls the battlefield with mystical energy.",
    Moves={
        {"Sorcerous Strike", "melee", 32, 7, 1.8},
        {"Spirit Bolt", "beam", 78, 55, 13},
        {"Binding Hex", "snare", 66, 30, 17},
        {"Mystic Veil", "stealth", 0, 0, 22},
    }
})
