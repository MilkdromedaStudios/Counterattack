local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Gandalf the Grey", Role="Controller", Health=1120, Speed=10.4, Sprint=25, Color={157,197,224},
    Bio="A grey-clad wizard using staff magic to control the arena.",
    Moves={
        {"Staff Strike", "melee", 34, 8, 2},
        {"Grey Lightning", "beam", 77, 55, 13},
        {"Protective Circle", "guard", 0, 0, 21},
        {"Wizard's Command", "snare", 64, 25, 19},
    }
})
