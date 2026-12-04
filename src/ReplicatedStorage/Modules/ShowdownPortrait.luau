-- Static original-model portraits for roster cards and selected-character panels.
local RS=game:GetService("ReplicatedStorage")
local Portrait={}
function Portrait.Show(image,kind,name)
    local previous=image:FindFirstChild("ShowdownPortrait")
    if previous then previous:Destroy() end
    local assets=RS:FindFirstChild("Assets")
    local chars=assets and assets:FindFirstChild("Characters")
    local folder=chars and chars:FindFirstChild(kind)
    local prefab=folder and folder:FindFirstChild(name)
    if not prefab or not prefab:IsA("Model") then return end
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
        elseif descendant:IsA("BaseScript") or descendant:IsA("ModuleScript") then descendant:Destroy() end
    end
    model.Parent=frame
    local cf,size=model:GetBoundingBox()
    local camera=Instance.new("Camera")
    camera.FieldOfView=38
    local radius=math.max(size.X,size.Y,size.Z)
    camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(radius*0.55,radius*0.15,-radius*1.85),cf.Position)
    camera.Parent=frame
    frame.CurrentCamera=camera
end
function Portrait.Clear(image)
    local previous=image:FindFirstChild("ShowdownPortrait")
    if previous then previous:Destroy() end
end
return Portrait
