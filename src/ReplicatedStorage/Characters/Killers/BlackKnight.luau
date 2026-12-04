local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Black Knight", Role="Tank", Health=1520, Speed=9.9, Sprint=23, Color={157,164,175},
    Bio="An armored swordsman who excels at close-range combat.",
    Moves={
        {"Sword", "melee", 47, 9, 2.5},
        {"Armored Lunge", "dash", 75, 17, 14},
        {"Sword Arc", "area", 82, 12, 16},
        {"Armor Brace", "guard", 0, 0, 22},
    }
})
