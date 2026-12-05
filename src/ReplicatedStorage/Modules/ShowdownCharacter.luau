-- Shared combat implementation for the Ultimate Showdown roster.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Character = require(RS.Classes.Character)
local Ability = require(RS.Classes.Ability)
local Combat = require(RS.Modules.CombatUtils)
local GameMode = require(RS.Modules.GameMode)
local Common = RunService:IsServer() and require(game:GetService("ServerScriptService").System.CommonFunctions) or nil
local Factory = {}
local poses=setmetatable({}, {__mode="k"})
local function eligible(owner, target)
    local role = target:FindFirstChild("Role")
    return role and role.Value ~= "Spectator" and GameMode.CanFight(owner,target) and (GameMode.Enabled or role.Value ~= owner.Role.Value)
end
local function visual(a, b, color, width)
    local length = (b-a).Magnitude
    if length < 0.1 then return end
    local part = Combat.MakePart({Name="ShowdownTrail", Size=Vector3.new(width,width,length), CFrame=CFrame.lookAt((a+b)/2,b), Color=color, Material=Enum.Material.Neon})
    part.Parent = Combat.GetInGameFolder()
    TweenService:Create(part,TweenInfo.new(0.28),{Transparency=1}):Play()
    Debris:AddItem(part,0.35)
end
-- Shared by player and bot hits: a parry deflects this roster's ranged attacks, and
-- spawn protection or a ForceField blocks everything.
local function blocked(kind, color, target, root)
    if target:GetAttribute("ShowdownParryUntil") and target:GetAttribute("ShowdownParryUntil") > workspace:GetServerTimeNow() and (kind == "beam" or kind == "burst" or kind == "blast") then
        Combat.Burst(root.Position,4,color)
        return true
    end
    return target:GetAttribute("Invincible")==true or target:FindFirstChild("ForceField") or target:FindFirstChild("Effects") and target.Effects:FindFirstChild("StunSpawnProtection")
end
local function hit(self, target, damage, force)
    local char = self.OwnerProperties.Character
    local root = target:FindFirstChild("HumanoidRootPart")
    local hum = target:FindFirstChildWhichIsA("Humanoid")
    if self.Owner.Character ~= char or not root or not hum or hum.Health <= 0 or not eligible(char,target) then return false end
    if blocked(self.Kind, self.Color, target, root) then return false end
    Common.DamagePlayer({SourcePlayer=self.Owner,TargetHumanoid=hum,Damage=damage,Reason=self.Name,KnockbackDirection=force or Vector3.zero,KnockbackMagnitude=force and 12 or 1})
    return true
end
local function clear(char, target, a, b)
    return Combat.HasLineOfSight(a,b,{char,target})
end
-- Animate the actual R6 rig with short, server-replicated joint poses.
-- C0 is restored before the next attack; the engine's normal R6 walk/run tracks remain in control.
local function pose(ctx)
    local char=ctx.char
    local seed=0
    for i=1,#ctx.name do seed=(seed*31+string.byte(ctx.name,i))%997 end
    local kind=ctx.kind
    local angles={
        ["Right Shoulder"]=Vector3.new(-65-seed%24,12+seed%15,20),
        ["Left Shoulder"]=Vector3.new(-18-seed%18,-12,-15),
        ["Neck"]=Vector3.new(-8,seed%15-7,0),
    }
    if kind=="guard" or kind=="parry" then
        angles["Right Shoulder"]=Vector3.new(-75,0,40)
        angles["Left Shoulder"]=Vector3.new(-75,0,-40)
    elseif kind=="area" or kind=="blind" or kind=="heal" then
        angles["Right Shoulder"]=Vector3.new(-115,0,42)
        angles["Left Shoulder"]=Vector3.new(-115,0,-42)
    elseif kind=="dash" or kind=="car" or kind=="vault" then
        angles["Right Hip"]=Vector3.new(30,0,0)
        angles["Left Hip"]=Vector3.new(-40,0,0)
    elseif kind=="beam" or kind=="burst" or kind=="blast" then
        angles["Right Shoulder"]=Vector3.new(-93,0,5)
    elseif ctx.name:find("Kick") or ctx.name:find("Boot") then
        angles["Right Hip"]=Vector3.new(-72,0,10)
    end
    for name,angle in pairs(angles) do
        local joint=char:FindFirstChild(name,true)
        if not joint or not joint:IsA("Motor6D") then continue end
        local state=poses[joint]
        if not state then state={base=joint.C0,version=0}; poses[joint]=state end
        state.version+=1
        local version=state.version
        if state.tween then state.tween:Cancel() end
        local target=state.base*CFrame.Angles(math.rad(angle.X),math.rad(angle.Y),math.rad(angle.Z))
        state.tween=TweenService:Create(joint,TweenInfo.new(0.10,Enum.EasingStyle.Quad),{C0=target})
        state.tween:Play()
        task.delay(0.22,function()
            if joint.Parent and state.version==version then
                state.tween=TweenService:Create(joint,TweenInfo.new(0.19),{C0=state.base})
                state.tween:Play()
            end
        end)
    end
end
--[=[
    One move, for a player's Ability (cast below) or a bot (ServerScriptService.Managers.BotManager).
    ctx: char, root, hum, name, kind, range, damage, color, and
      valid()                       -> is the caster still the same live body
      hit(target, damage, force?)   -> deal damage, true if it landed
      later(seconds, fn)            -> schedule a follow-up hit, cancelled with the caster
]=]
local function perform(ctx)
    local char, root, hum = ctx.char, ctx.root, ctx.hum
    if not ctx.valid() or not root.Parent or hum.Health<=0 or root.Anchored then return end
    pose(ctx)
    local kind, range, damage = ctx.kind, ctx.range, ctx.damage
    local origin, facing = root.Position, root.CFrame.LookVector
    if kind=="guard" or kind=="parry" or kind=="speed" or kind=="stealth" or kind=="heal" then
        if kind=="guard" then Combat.ApplyEffectTo(char,"Resistance",4,5)
        elseif kind=="parry" then char:SetAttribute("ShowdownParryUntil",workspace:GetServerTimeNow()+2); Combat.ApplyEffectTo(char,"Resistance",3,2)
        elseif kind=="speed" then Combat.ApplyEffectTo(char,"Speed",2,4)
        elseif kind=="stealth" then
            -- Each part is tracked by instance, including models with repeated accessory names.
            local previous={}
            for _,part in char:GetDescendants() do
                if part:IsA("BasePart") and part.Transparency < 1 then
                    previous[part]=part.Transparency; part.Transparency=math.max(part.Transparency,0.86)
                end
            end
            task.delay(4,function()
                for part,transparency in pairs(previous) do
                    if part.Parent and part:IsDescendantOf(char) then part.Transparency=transparency end
                end
            end)
        else hum.Health=math.min(hum.MaxHealth,hum.Health+hum.MaxHealth*0.13) end
        Combat.Burst(origin,5,ctx.color)
        return
    end
    if kind=="dash" or kind=="car" or kind=="vault" then
        if kind=="vault" then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            root.AssemblyLinearVelocity=facing*35+Vector3.new(0,36,0)
        else
            Combat.Dash(char,kind=="car" and 60 or 46,0.48,false)
        end
        local car
        if kind=="car" then
            car=Instance.new("Part")
            car.Name="Batmobile"; car.Size=Vector3.new(5,1.5,8); car.Color=Color3.fromRGB(22,24,32)
            car.CanCollide=false; car.CanTouch=false; car.CanQuery=false; car.Massless=true
            car.CFrame=root.CFrame*CFrame.new(0,-1.8,0); car.Parent=char
            local weld=Instance.new("WeldConstraint"); weld.Part0=root; weld.Part1=car; weld.Parent=car
            for _,x in {-2.5,2.5} do for _,z in {-2.7,2.7} do
                local wheel=Instance.new("Part"); wheel.Shape=Enum.PartType.Cylinder; wheel.Size=Vector3.new(0.7,1.6,1.6)
                wheel.Color=Color3.fromRGB(12,12,16); wheel.CanCollide=false; wheel.CanTouch=false; wheel.CanQuery=false; wheel.Massless=true
                wheel.CFrame=car.CFrame*CFrame.new(x,-0.4,z); wheel.Parent=car
                local w=Instance.new("WeldConstraint"); w.Part0=car; w.Part1=wheel; w.Parent=wheel
            end end
            Debris:AddItem(car,0.65)
        end
        local seen={}
        for i=0,5 do
            ctx.later(i*0.09,function()
                if not ctx.valid() or not root.Parent or hum.Health<=0 then return end
                for _,target in Combat.GetFightersInRadius(root.Position,6,char) do
                    local tr=target:FindFirstChild("HumanoidRootPart")
                    if tr and not seen[target] and clear(char,target,root.Position,tr.Position) then
                        seen[target]=true; ctx.hit(target,damage,root.CFrame.LookVector)
                    end
                end
                if i%2==0 then Combat.Burst(root.Position,3,ctx.color) end
            end)
        end
        return
    end
    local area = kind=="area" or kind=="blind" or kind=="reveal"
    local center=origin
    if kind=="blast" then
        local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances={char}
        local result=workspace:Raycast(origin,facing*range,params)
        center=result and result.Position or origin+facing*range
        visual(origin,center,ctx.color,0.35)
        range=10; area=true
    end
    local targets=Combat.GetFightersInRadius(center,range,char)
    local selected={}
    for _,target in targets do
        local tr=target:FindFirstChild("HumanoidRootPart")
        if not tr or not eligible(char,target) then continue end
        local delta=tr.Position-origin
        local dot=delta.Magnitude>0.01 and facing:Dot(delta.Unit) or 1
        local threshold=(kind=="beam" or kind=="burst") and 0.985 or 0.25
        if (area or dot>=threshold) and clear(char,target,center,tr.Position) then
            table.insert(selected,target)
            if not area then break end
        end
    end
    if area then Combat.Burst(center,range,ctx.color)
    else
        local tr=selected[1] and selected[1]:FindFirstChild("HumanoidRootPart")
        visual(origin,tr and tr.Position or origin+facing*range,ctx.color,kind=="beam" and 0.55 or 0.24)
    end
    for _,target in selected do
        if kind=="reveal" then Combat.RevealToEveryone(target,5,ctx.color); continue end
        local tr=target:FindFirstChild("HumanoidRootPart")
        local direction=tr.Position-origin
        if direction.Magnitude>0.01 then direction=direction.Unit else direction=facing end
        if kind=="combo" or kind=="burst" then
            for i=0,2 do
                ctx.later(i*0.12,function()
                    if not ctx.valid() or not root.Parent or hum.Health<=0 or not tr.Parent then return end
                    if (tr.Position-root.Position).Magnitude<=range+2 and clear(char,target,root.Position,tr.Position) then
                        visual(root.Position,tr.Position,ctx.color,0.2)
                        ctx.hit(target,damage/3)
                    end
                end)
            end
        elseif ctx.hit(target,damage,kind=="pull" and -direction or (kind=="area" and direction or nil)) then
            if kind=="snare" then Combat.ApplyEffectTo(target,"Slowness",3,2.5)
            elseif kind=="blind" then Combat.ApplyEffectTo(target,"Blindness",1,2.5)
            elseif kind=="pull" then Combat.ApplyEffectTo(target,"Slowness",2,1.5) end
        end
    end
end
local function cast(self)
    if not RunService:IsServer() then return end
    local char = self.OwnerProperties.Character
    local root = self.OwnerProperties.HRP
    local hum = self.OwnerProperties.Humanoid
    if self.Owner.Character ~= char or not root or not root.Parent or not hum or hum.Health<=0 then return end
    perform({
        char=char, root=root, hum=hum, name=self.Name, kind=self.Kind, range=self.Range, damage=self.Damage, color=self.Color,
        valid=function() return self.Owner.Character==char end,
        hit=function(target, damage, force) return hit(self,target,damage,force) end,
        later=function(seconds, fn) self:AddConnection(task.delay(seconds,fn)) end,
    })
end
local descriptions={
 melee="Forward close-range strike", beam="Aimed ranged strike", burst="Three-hit aimed volley", blast="Explodes at the first surface hit", area="Area attack with knockback", dash="Forward charge that hits each opponent once", vault="Vault forward and upward, striking nearby opponents", car="Batmobile charge that hits each opponent once", combo="Three-hit close-range combo", snare="Hit and slow the target", pull="Pull and slow a target", blind="Area attack that obscures vision", reveal="Reveal nearby fighters", guard="Reduce incoming damage for five seconds", parry="Deflect this roster's ranged attacks for two seconds; resist other damage", speed="Movement boost for four seconds", stealth="Brief invisibility", heal="Restore 13% maximum health"
}
function Factory.New(data)
    local color=Color3.fromRGB(data.Color[1],data.Color[2],data.Color[3])
    local abilities={}
    local description={{Type="Header",Text=data.Name:upper()},{Type="Text",Text=data.Bio},{Type="Header",Text="STATS"},{Type="Text",Text={"Health: "..data.Health,"Walk: "..data.Speed,"Sprint: "..data.Sprint,"Role: "..data.Role}},{Type="Separator",Text="ABILITIES"}}
    for i,move in ipairs(data.Moves) do
        local key=({"Slash","FirstAbility","SecondAbility","ThirdAbility","FourthAbility"})[i]
        abilities[key]=Ability.New({Name=move[1],InputName=key,Cooldown=move[5],Duration=0.55,Kind=move[2],Damage=move[3],Range=move[4],Color=color,PlayUseAnimationOnUse=false,Behaviour=cast})
        table.insert(description,{Type="Header",Text=move[1]})
        table.insert(description,{Type="Text",Text=descriptions[move[2]]..". "..(move[3]>0 and ("Damage: "..move[3]..". ") or "").."Cooldown: "..move[5].."s."})
    end
    local price = (data.Name=="Batman" or data.Name=="Jackie Chan") and 0 or math.clamp(math.round(data.Health/100)*250,2000,6000)
    return Character.CreateKiller({Config={Name=data.Name,Quote=data.Name,Description=description,Role=data.Role,Difficulty=3,Price=price,Render="",ShowdownRoster=true,ShowdownAccent=color},GameplayConfig={Health=data.Health,BaseSpeed=data.Speed,SprintSpeedMultiplier=data.Sprint/data.Speed,Abilities=abilities}})
end
-- For bots: run one of this roster's moves through the same code players use.
Factory.Perform=perform
Factory.Blocked=blocked
Factory.Eligible=eligible
return Factory
