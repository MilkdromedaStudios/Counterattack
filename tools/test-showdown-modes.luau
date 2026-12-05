-- Run in the Studio server command bar (during a test session):
-- Paste the contents of this file. This tests the actual module's mode picker.
local GameMode=require(game:GetService("ReplicatedStorage").Modules.GameMode)
local previous=nil
local rng=Random.new(12345)
local seen={}
local old=GameMode.Config.RandomModes
local oldMode=workspace:GetAttribute("ShowdownMode")
local red,ally,blue=Instance.new("Model"),Instance.new("Model"),Instance.new("Model")
red:SetAttribute("ShowdownTeam","Red"); ally:SetAttribute("ShowdownTeam","Red"); blue:SetAttribute("ShowdownTeam","Blue")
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
    assert(GameMode.Modes.Teams.TeamBattle and GameMode.Modes.Teams.Seconds==180)
    assert(#GameMode.ModePool==6)
    assert(GameMode.TeamWinner({Red=2,Blue=0},{Red=1,Blue=0},false)=="Red")
    assert(GameMode.TeamWinner({Red=0,Blue=2},{Red=0,Blue=1},false)=="Blue")
    assert(GameMode.TeamWinner({Red=1,Blue=1},{Red=.2,Blue=.8},false)==nil)
    assert(GameMode.TeamWinner({Red=1,Blue=1},{Red=.2,Blue=.8},true)=="Blue")
    assert(GameMode.TeamWinner({Red=1,Blue=1},{Red=.8,Blue=.8},true)=="Draw")
    assert(GameMode.TeamWinner({Red=2,Blue=1},{Red=.1,Blue=1},true)=="Red")
    local counts={Red=0,Blue=0}
    for i=1,20 do local team=GameMode.SmallerTeam(counts,rng); counts[team]+=1; assert(math.abs(counts.Red-counts.Blue)<=1) end
    assert(counts.Red==10 and counts.Blue==10)
    if GameMode.Enabled and GameMode.UseRounds then
        workspace:SetAttribute("ShowdownMode","Teams")
        assert(not GameMode.CanFight(red,ally))
        assert(GameMode.CanFight(red,blue))
        assert(not GameMode.CanFight(red,nil))
        workspace:SetAttribute("ShowdownMode","Classic")
        assert(GameMode.CanFight(red,ally))
    end
end)
GameMode.Config.RandomModes=old
workspace:SetAttribute("ShowdownMode",oldMode)
red:Destroy(); ally:Destroy(); blue:Destroy()
assert(ok,err)
print("Showdown mode picker: 500 random selections and mode configuration passed.")
