local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Indiana Jones", Role="Tactician", Health=1120, Speed=11, Sprint=27, Color={201,161,107},
    Bio="An adventurer whose whip tripped Lincoln in the song.",
    Moves={
        {"Whip", "beam", 31, 16, 2.4},
        {"Sidearm", "beam", 63, 60, 12},
        {"Whip Trip", "snare", 56, 25, 15},
        {"Adventure Roll", "dash", 55, 15, 17},
    }
})
