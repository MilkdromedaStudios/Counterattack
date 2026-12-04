-- Run in the Studio server command bar (during a test session):
-- Paste the contents of this file. This tests the actual module's mode picker.
local GameMode=require(game:GetService("ReplicatedStorage").Modules.GameMode)
local previous=nil
local rng=Random.new(12345)
local seen={}
local old=GameMode.Config.RandomModes
local ok,err=pcall(function()
    GameMode.Config.RandomModes=true
    for i=1,500 do
        local id=GameMode.PickMode(previous,rng)
        assert(GameMode.Modes[id],"Invalid mode")
        assert(id~=previous,"Immediate repeated mode")
        seen[id]=true
        previous=id
    end
    for _,id in GameMode.ModePool do assert(seen[id],"Never selected "..id) end
    GameMode.Config.RandomModes=false
    assert(GameMode.PickMode("Classic",rng)=="Classic")
    assert(GameMode.Modes.Blitz.Seconds==90)
    assert(GameMode.Modes.Glass.HealthScale==0.45)
    assert(GameMode.Modes.Frenzy.CooldownScale==0.6)
    assert(GameMode.Modes.Mystery.RandomFighter)
end)
GameMode.Config.RandomModes=old
assert(ok,err)
print("Showdown mode picker: 500 random selections and mode configuration passed.")
