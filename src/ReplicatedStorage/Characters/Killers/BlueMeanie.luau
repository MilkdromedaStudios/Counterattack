local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Blue Meanie", Role="Controller", Health=1110, Speed=11.3, Sprint=27, Color={157,231,229},
    Bio="A blue character whose powers are not specified in the song; these moves are fictional game designs.",
    Moves={
        {"Meanie Punch", "melee", 33, 6, 1.8},
        {"Blue Pulse", "area", 69, 13, 14},
        {"Confusion", "blind", 51, 22, 16},
        {"Blue Dash", "dash", 64, 15, 18},
    }
})
