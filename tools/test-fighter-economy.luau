-- Paste into the Studio server command bar during a test session.
local R=require(game:GetService("ReplicatedStorage").Modules.CharacterRegistry)
local free={}
for _,entry in R.List("Killer") do
    if entry.Price==0 then free[entry.ModuleName]=true end
end
local n=0
for name in free do assert(R.FreeFighters[name],"Unexpected free fighter "..name); n+=1 end
assert(n==5,"Expected 5 free fighters, found "..n)
for name in R.FreeFighters do assert(free[name],"Missing starter "..name) end
assert(#R.List("Survivor")==0,"Survivor roster still available")
print("Fighter economy checks passed")
