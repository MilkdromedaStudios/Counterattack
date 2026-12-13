local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Modules.Network)
local Counterattack = require(ReplicatedStorage.Modules.Counterattack)

--- The universal Counterattack: the client only asks, the server checks the cooldown.
return function()
    Network:SetConnection(Counterattack.RemoteName, "REMOTE_EVENT", function(Player: Player)
        local Char = Player.Character
        if Char and Char.Parent == workspace:FindFirstChild("Players") then
            Counterattack.Activate(Char)
        end
    end)
end
