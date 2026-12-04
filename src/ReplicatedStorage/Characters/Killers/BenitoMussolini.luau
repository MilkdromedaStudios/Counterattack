local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Benito Mussolini", Role="Balanced", Health=1050, Speed=10.8, Sprint=25, Color={183,166,140},
    Bio="A historical dictator appearing in the fictional song; no specific powers are described. Neutral gameplay kit, without political symbols.",
    Moves={
        {"Basic Strike", "melee", 32, 6, 1.8},
        {"Brace", "guard", 0, 0, 17},
        {"Quick Step", "speed", 0, 0, 16},
        {"Counter", "combo", 65, 7, 20},
    }
})
