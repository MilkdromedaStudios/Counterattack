local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Jackie Chan", Role="Mobility", Health=1050, Speed=12, Sprint=29, Color={242,193,150},
    Bio="An acrobatic martial artist who deflected a projectile in the showdown.",
    Moves={
        {"Palm Strike", "melee", 30, 6, 1.4},
        {"Acrobatic Kick", "dash", 60, 15, 12},
        {"Deflect", "parry", 0, 0, 16},
        {"Flurry", "combo", 76, 7, 18},
    }
})
