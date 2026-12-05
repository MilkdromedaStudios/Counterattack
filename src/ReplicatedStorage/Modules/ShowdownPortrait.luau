-- 3D character previews for roster cards and selected-character panels: the character's
-- rig from ReplicatedStorage.Assets.Characters.<Kind>.<Name>, shown in a ViewportFrame
-- laid over the image. Show(image, kind, name, {Spin = true}) also turns the model slowly
-- and lets the player drag it round. Returns true when a model is shown.
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local Portrait={}

local SPIN_SPEED=math.rad(35) -- radians per second while spinning
local DRAG_SPEED=math.rad(0.6) -- radians per pixel dragged
local RESUME_AFTER=2.5 -- seconds after a drag before the spin carries on

local function prefabFor(kind,name)
    local assets=RS:FindFirstChild("Assets")
    local chars=assets and assets:FindFirstChild("Characters")
    local folder=chars and chars:FindFirstChild(kind)
    local prefab=folder and folder:FindFirstChild(name)
    if prefab and prefab:IsA("Model") then return prefab end
    return nil
end

-- A ViewportFrame draws parts only (no particles, beams or trails), so a rig whose
-- body is all effects would show an empty frame. Those keep their image instead.
local function hasVisibleParts(model)
    for _,descendant in model:GetDescendants() do
        if descendant:IsA("BasePart") and descendant.Transparency<1 then return true end
    end
    return false
end

function Portrait.Clear(image)
    local previous=image:FindFirstChild("ShowdownPortrait")
    if previous then previous:Destroy() end
end

function Portrait.Show(image,kind,name,options)
    Portrait.Clear(image)
    local prefab=prefabFor(kind,name)
    if not prefab or not hasVisibleParts(prefab) then return false end
    local frame=Instance.new("ViewportFrame")
    frame.Name="ShowdownPortrait"
    frame.Size=UDim2.fromScale(1,1)
    frame.BackgroundColor3=Color3.fromRGB(30,34,47)
    frame.BackgroundTransparency=0.25
    frame.ZIndex=image.ZIndex
    frame.Active=false
    frame.Ambient=Color3.fromRGB(185,185,190)
    frame.LightColor=Color3.fromRGB(255,240,220)
    frame.Parent=image
    local model=prefab:Clone()
    for _,descendant in model:GetDescendants() do
        if descendant:IsA("BasePart") then descendant.Anchored=true
        elseif descendant:IsA("BaseScript") or descendant:IsA("ModuleScript") then descendant:Destroy()
        elseif descendant:IsA("Humanoid") then descendant.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
    end
    model.Parent=frame
    local cf,size=model:GetBoundingBox()
    local camera=Instance.new("Camera")
    camera.FieldOfView=38
    local radius=math.max(size.X,size.Y,size.Z)
    -- Frame the rig from its own front (a Roblox model faces its pivot's LookVector).
    local base=CFrame.new(cf.Position)*model:GetPivot().Rotation
    local offset=Vector3.new(radius*0.55,radius*0.15,-radius*1.85)
    local function aim(angle)
        local eye=base*CFrame.Angles(0,angle,0)*offset
        camera.CFrame=CFrame.lookAt(eye,cf.Position)
    end
    aim(0)
    camera.Parent=frame
    frame.CurrentCamera=camera
    if not (options and options.Spin) then return true end

    local angle,dragging,lastX,idleUntil=0,false,0,0
    local connections={}
    table.insert(connections,RunService.RenderStepped:Connect(function(dt)
        if dragging or os.clock()<idleUntil or not frame.Visible then return end
        local gui=frame:FindFirstAncestorWhichIsA("LayerCollector")
        if not gui or not gui.Enabled then return end -- menu closed: don't re-render
        angle+=SPIN_SPEED*dt
        aim(angle)
    end))
    table.insert(connections,frame.InputBegan:Connect(function(input)
        local t=input.UserInputType
        if t==Enum.UserInputType.MouseButton1 or t==Enum.UserInputType.Touch then
            dragging,lastX=true,input.Position.X
        end
    end))
    table.insert(connections,UserInputService.InputChanged:Connect(function(input)
        local t=input.UserInputType
        if dragging and (t==Enum.UserInputType.MouseMovement or t==Enum.UserInputType.Touch) then
            angle-=(input.Position.X-lastX)*DRAG_SPEED
            lastX=input.Position.X
            aim(angle)
        end
    end))
    table.insert(connections,UserInputService.InputEnded:Connect(function(input)
        local t=input.UserInputType
        if dragging and (t==Enum.UserInputType.MouseButton1 or t==Enum.UserInputType.Touch) then
            dragging=false
            idleUntil=os.clock()+RESUME_AFTER
        end
    end))
    frame.Destroying:Connect(function()
        for _,connection in connections do connection:Disconnect() end
    end)
    return true
end

return Portrait
