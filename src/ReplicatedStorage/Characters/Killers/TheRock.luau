local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="The Rock", Role="Brawler", Health=1430, Speed=10.9, Sprint=26, Color={184,125,83},
    Bio="A powerful wrestler whose game kit emphasizes close-range grappling.",
    Moves={
        {"Wrestling Strike", "melee", 43, 7, 2},
        {"Rock Bottom", "combo", 89, 8, 15},
        {"People's Elbow", "area", 92, 11, 19},
        {"Ring Toughness", "guard", 0, 0, 24},
    }
})
