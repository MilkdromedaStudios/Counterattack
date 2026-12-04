local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Doc Ock", Role="Controller", Health=1280, Speed=10.3, Sprint=25, Color={201,164,84},
    Bio="Four mechanical arms provide extended reach and battlefield control.",
    Moves={
        {"Tentacle Jab", "beam", 37, 15, 2.2},
        {"Mechanical Grab", "pull", 69, 30, 14},
        {"Arm Sweep", "area", 81, 15, 16},
        {"Tentacle Vault", "dash", 62, 17, 18},
    }
})
