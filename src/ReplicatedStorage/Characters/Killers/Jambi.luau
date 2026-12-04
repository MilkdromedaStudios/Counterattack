local Factory = require(game:GetService("ReplicatedStorage").Modules.ShowdownCharacter)
return Factory.New({
    Name="Jambi the Genie", Role="Support", Health=1080, Speed=10.8, Sprint=26, Color={243,207,109},
    Bio="A wish-granting genie using magical attacks and restoration.",
    Moves={
        {"Magic Touch", "melee", 31, 7, 1.8},
        {"Wish Bolt", "beam", 73, 54, 13},
        {"Healing Wish", "heal", 0, 0, 24},
        {"Genie Flash", "blind", 69, 19, 21},
    }
})
