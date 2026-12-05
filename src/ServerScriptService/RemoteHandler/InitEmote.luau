local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Modules.Network)
local Utils = require(ReplicatedStorage.Modules.Utils)

local EmoteFolder = ReplicatedStorage.Assets.Emotes

return function()
    Network:SetConnection("InitEmote", "REMOTE_EVENT", function(plr: Player, emoteName: string)
        if not plr.Character or not plr.Character:FindFirstChild("Humanoid") or not plr.Character.Humanoid:FindFirstChild("Animator") then
            return
        end

        if EmoteFolder:FindFirstChild(emoteName) then
            -- Each player gets their own copy: `Init` stores the owner on the emote, so a
            -- shared table would hand everyone's emote to whoever equipped it last.
            Utils.Type.CopyTable(require(EmoteFolder[emoteName])):Init(plr)
        end
    end)
end