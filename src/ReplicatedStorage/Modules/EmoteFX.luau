--[=[
    EMOTE EFFECTS — the particles, lights and props emotes play while they run.

    An emote's `Behaviour` calls `EmoteFX.Start(char, build)` on the SERVER, so every
    player sees the show, and `EmoteFX.Stop(char)` from `OnStop`. Everything lives in one
    `EmoteFX` folder under the HumanoidRootPart, so stopping, dying or respawning cleans
    it all up. Loops started with `fx:Every` end on their own once the folder is gone.

    On the CLIENT, `EmoteFX.LoopTrack(emote)` keeps a one-shot animation (wave, cheer,
    point, laugh) playing for as long as the emote does.

    Only Roblox's built-in textures are used, so nothing here depends on uploads.
]=]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local EmoteFX = {}

EmoteFX.Textures = {
    Sparkle = "rbxasset://textures/particles/sparkles_main.dds",
    Fire = "rbxasset://textures/particles/fire_main.dds",
    Smoke = "rbxasset://textures/particles/smoke_main.dds",
}

local function Root(char: Model): BasePart?
    return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

--- A ColorSequence through `colors`, evenly spaced.
function EmoteFX.Gradient(colors: {Color3}): ColorSequence
    if #colors == 1 then return ColorSequence.new(colors[1]) end
    local keys = {}
    for i, c in colors do
        table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c))
    end
    return ColorSequence.new(keys)
end

--- `from` -> `to` over a particle's life.
function EmoteFX.Fade(from: number, to: number): NumberSequence
    return NumberSequence.new({NumberSequenceKeypoint.new(0, from), NumberSequenceKeypoint.new(1, to)})
end

local Effect = {}
Effect.__index = Effect

--- A ParticleEmitter on `parent` (an attachment or part). `props` are its properties.
function Effect:Emitter(parent: Instance, props: {[string]: any}): ParticleEmitter
    local e = Instance.new("ParticleEmitter")
    e.Texture = EmoteFX.Textures.Sparkle
    e.LightEmission = 0.6
    for k, v in props do
        (e :: any)[k] = v
    end
    e.Parent = parent
    return e
end

--- An attachment on the root part, offset from its centre.
function Effect:Attachment(offset: Vector3?): Attachment
    local a = Instance.new("Attachment")
    a.Position = offset or Vector3.zero
    a.Parent = self.root
    table.insert(self.owned, a)
    return a
end

--- A non-colliding, massless part welded to the root part, in the effects folder.
function Effect:Prop(props: {[string]: any}, offset: CFrame?): BasePart
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
    p.CastShadow = false
    for k, v in props do
        (p :: any)[k] = v
    end
    p.CFrame = self.root.CFrame * (offset or CFrame.identity)
    local w = Instance.new("Weld")
    w.Part0, w.Part1, w.C0 = self.root, p, offset or CFrame.identity
    w.Parent = p
    p.Parent = self.folder
    return p
end

--- A short-lived anchored part in the world (lightning, rings, pops), gone after `life`.
function Effect:Flash(props: {[string]: any}, life: number): BasePart
    local p = Instance.new("Part")
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    for k, v in props do
        (p :: any)[k] = v
    end
    p.Parent = self.folder
    TweenService:Create(p, TweenInfo.new(life), {Transparency = 1}):Play()
    Debris:AddItem(p, life)
    return p
end

--- A light on the root part.
function Effect:Light(color: Color3, brightness: number, range: number): PointLight
    local l = Instance.new("PointLight")
    l.Color, l.Brightness, l.Range, l.Shadows = color, brightness, range, false
    l.Parent = self.folder:FindFirstChild("LightHolder") or self:Prop({Name = "LightHolder", Size = Vector3.one * 0.2, Transparency = 1})
    return l
end

--- Floating text above the head, drifting up and fading.
function Effect:Pop(text: string, color: Color3, offset: Vector3?)
    local anchor = self:Flash({Size = Vector3.one * 0.2, Transparency = 1, CFrame = self.root.CFrame + (offset or Vector3.new(0, 3.5, 0))}, 1.4)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromScale(4, 1.6)
    gui.LightInfluence = 0
    gui.AlwaysOnTop = false
    gui.MaxDistance = 120
    gui.Parent = anchor
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextScaled = true
    label.Font = Enum.Font.FredokaOne
    label.TextColor3 = color
    label.TextStrokeTransparency = 0.2
    label.Rotation = math.random(-15, 15)
    label.Parent = gui
    TweenService:Create(anchor, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = anchor.CFrame + Vector3.new(math.random(-2, 2), 3, math.random(-2, 2))}):Play()
    TweenService:Create(label, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
end

--- Runs `fn(tick)` every `seconds` while the emote lasts.
function Effect:Every(seconds: number, fn: (number) -> ())
    task.spawn(function()
        local n = 0
        while self.folder.Parent do
            n += 1
            local ok, err = pcall(fn, n)
            if not ok then
                warn("[EmoteFX] "..tostring(err))
                return
            end
            task.wait(seconds)
        end
    end)
end

--- `true` while the emote is still running.
function Effect:Alive(): boolean
    return self.folder.Parent ~= nil
end

--- Starts an emote's effects (server only). `build(fx)` adds them.
function EmoteFX.Start(char: Model, build: (any) -> ())
    if not RunService:IsServer() then return end
    EmoteFX.Stop(char)
    local root = Root(char)
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "EmoteFX"
    folder.Parent = root
    local fx = setmetatable({char = char, root = root, folder = folder, owned = {}}, Effect)
    folder.Destroying:Connect(function()
        for _, a in fx.owned do a:Destroy() end
    end)
    local ok, err = pcall(build, fx)
    if not ok then warn("[EmoteFX] "..tostring(err)) end
end

--- Removes whatever effects the character's emote left behind.
function EmoteFX.Stop(char: Model)
    if not RunService:IsServer() then return end
    local root = Root(char)
    local folder = root and root:FindFirstChild("EmoteFX")
    if folder then folder:Destroy() end
end

--- Client: keep a one-shot emote animation looping while the emote plays.
function EmoteFX.LoopTrack(emote)
    if RunService:IsServer() then return end
    local playing = emote.TrackPlaying
    if playing and playing.Animation then
        playing.Animation.Looped = true
    end
end

return EmoteFX
