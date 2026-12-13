--[=[
    COUNTERATTACK BUTTON

    The universal Counterattack every fighter has (ReplicatedStorage.Modules.Counterattack):
    C on keyboard, X on a gamepad, or tap the round button on the right of the screen.
    It shows only while you're in a match, with the 3-second cooldown drawn over it.

    Built from code, like the arena feed, so there's nothing to set up in Studio.
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Network = require(ReplicatedStorage.Modules.Network)
local Counterattack = require(ReplicatedStorage.Modules.Counterattack)

local LocalPlayer = Players.LocalPlayer

local CounterattackButton = {
    UIInstance = nil :: ScreenGui?,
}

local function InMatch(): Model?
    local Char = LocalPlayer.Character
    local Folder = workspace:FindFirstChild("Players")
    if not Char or not Folder or Char.Parent ~= Folder or Char:GetAttribute("Dead") then return nil end
    local Role = Char:FindFirstChild("Role")
    local Hum = Char:FindFirstChildWhichIsA("Humanoid")
    if not Role or Role.Value == "Spectator" or not Hum or Hum.Health <= 0 then return nil end
    return Char
end

local function Build(): (ScreenGui, TextButton, Frame, TextLabel)
    local Gui = Instance.new("ScreenGui")
    Gui.Name = "CounterattackHUD"
    Gui.ResetOnSpawn = false
    Gui.IgnoreGuiInset = true
    Gui.DisplayOrder = 5

    local Button = Instance.new("TextButton")
    Button.Name = "Counterattack"
    Button.AnchorPoint = Vector2.new(1, 0.5)
    Button.Position = UDim2.new(1, -18, 0.44, 0)
    Button.Size = UDim2.fromOffset(86, 86)
    Button.BackgroundColor3 = Color3.fromRGB(16, 26, 40)
    Button.BackgroundTransparency = 0.15
    Button.AutoButtonColor = false
    Button.Font = Enum.Font.GothamBlack
    Button.Text = ""
    Button.Visible = false
    Button.Parent = Gui
    local Corner = Instance.new("UICorner"); Corner.CornerRadius = UDim.new(1, 0); Corner.Parent = Button
    local Stroke = Instance.new("UIStroke"); Stroke.Color = Counterattack.Color; Stroke.Thickness = 3; Stroke.Parent = Button

    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.BackgroundTransparency = 1
    Title.Size = UDim2.fromScale(1, 0.3)
    Title.Position = UDim2.fromScale(0, 0.28)
    Title.Font = Enum.Font.GothamBlack
    Title.Text = "COUNTER"
    Title.TextScaled = true
    Title.TextColor3 = Counterattack.Color
    Title.ZIndex = 3
    Title.Parent = Button
    local Pad = Instance.new("UIPadding"); Pad.PaddingLeft = UDim.new(0, 8); Pad.PaddingRight = UDim.new(0, 8); Pad.Parent = Title

    local Hint = Instance.new("TextLabel")
    Hint.Name = "Key"
    Hint.BackgroundTransparency = 1
    Hint.Size = UDim2.fromScale(1, 0.2)
    Hint.Position = UDim2.fromScale(0, 0.6)
    Hint.Font = Enum.Font.GothamBold
    Hint.Text = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "TAP" or "[C]"
    Hint.TextScaled = true
    Hint.TextColor3 = Color3.fromRGB(220, 235, 245)
    Hint.ZIndex = 3
    Hint.Parent = Button

    -- Cooldown: a dark disc that shrinks as it recharges, with the seconds left on it.
    local Shade = Instance.new("Frame")
    Shade.Name = "Cooldown"
    Shade.AnchorPoint = Vector2.new(0.5, 0.5)
    Shade.Position = UDim2.fromScale(0.5, 0.5)
    Shade.Size = UDim2.fromScale(1, 1)
    Shade.BackgroundColor3 = Color3.new(0, 0, 0)
    Shade.BackgroundTransparency = 0.35
    Shade.ZIndex = 4
    Shade.Visible = false
    Shade.Parent = Button
    local ShadeCorner = Instance.new("UICorner"); ShadeCorner.CornerRadius = UDim.new(1, 0); ShadeCorner.Parent = Shade

    local Seconds = Instance.new("TextLabel")
    Seconds.Name = "Seconds"
    Seconds.BackgroundTransparency = 1
    Seconds.Size = UDim2.fromScale(1, 1)
    Seconds.Font = Enum.Font.GothamBlack
    Seconds.TextScaled = true
    Seconds.TextColor3 = Color3.new(1, 1, 1)
    Seconds.ZIndex = 5
    Seconds.Visible = false
    Seconds.Parent = Button
    local SecPad = Instance.new("UIPadding"); SecPad.PaddingTop = UDim.new(0.28, 0); SecPad.PaddingBottom = UDim.new(0.28, 0); SecPad.Parent = Seconds

    return Gui, Button, Shade, Seconds
end

local lastPress = 0
local function Press(Button: TextButton?)
    local Char = InMatch()
    if not Char or not Counterattack.IsReady(Char) or os.clock() - lastPress < 0.2 then return end
    lastPress = os.clock()
    Network:FireServerConnection(Counterattack.RemoteName, "REMOTE_EVENT")
    if Button then
        Button.Size = UDim2.fromOffset(100, 100)
        TweenService:Create(Button, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Size = UDim2.fromOffset(86, 86)}):Play()
    end
end

function CounterattackButton:Init()
    local Gui, Button, Shade, Seconds = Build()
    Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    self.UIInstance = Gui

    Button.Activated:Connect(function()
        Press(Button)
    end)
    UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
        if Processed then return end
        if Input.KeyCode == Counterattack.Key or Input.KeyCode == Counterattack.GamepadKey then
            Press(Button)
        end
    end)

    RunService.RenderStepped:Connect(function()
        local Char = InMatch()
        Button.Visible = Char ~= nil
        if not Char then return end
        local Left = Counterattack.Remaining(Char)
        local Cooling = Left > 0
        Shade.Visible = Cooling
        Seconds.Visible = Cooling
        if Cooling then
            local Fraction = math.clamp(Left / Counterattack.Cooldown, 0, 1)
            Shade.Size = UDim2.fromScale(Fraction, Fraction)
            Seconds.Text = string.format("%.1f", Left)
        end
    end)
end

return CounterattackButton
