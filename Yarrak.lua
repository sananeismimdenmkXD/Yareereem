-- Requireman Rainbow GUI (Luau)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function getParentContainer()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	return playerGui
end

local container = getParentContainer()
local oldGui = container:FindFirstChild("RequiremanRainbowGui")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RequiremanRainbowGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = container

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(250, 195)
mainFrame.Position = UDim2.new(0.5, -125, 0.5, -97)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -50, 1, 0)
titleLabel.Position = UDim2.fromOffset(12, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "RAINBOW HUB"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 13
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 24)
minBtn.Position = UDim2.new(1, -32, 0.5, -12)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = topBar

Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -20, 1, -48)
contentFrame.Position = UDim2.fromOffset(10, 42)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = contentFrame

local function makeButton(labelText, onToggle)
	local active = false
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(35, 35, 46)
	btn.Text = labelText .. ": OFF"
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.Parent = contentFrame

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	btn.MouseButton1Click:Connect(function()
		active = not active
		btn.Text = labelText .. (active and ": ON" or ": OFF")
		task.spawn(onToggle, active)
	end)

	return btn
end

-- Sürükleme
local dragging = false
local dragInput, dragStart, startPos

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

topBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- Küçültme
local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	contentFrame.Visible = not minimized
	mainFrame.Size = minimized and UDim2.fromOffset(250, 36) or UDim2.fromOffset(250, 195)
	minBtn.Text = minimized and "+" or "-"
end)

-- Özellikler
local speedOn = false
local jumpOn = false
local rainbowHighlightOn = false

makeButton("Speed (28)", function(v)
	speedOn = v
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and not v then
		hum.WalkSpeed = 16
	end
end)

makeButton("Inf Jump", function(v)
	jumpOn = v
end)

makeButton("Rainbow Glow", function(v)
	rainbowHighlightOn = v
	local char = player.Character
	if char then
		local existing = char:FindFirstChild("RequiremanRainbowHighlight")
		if existing then existing:Destroy() end
		if v then
			local hl = Instance.new("Highlight")
			hl.Name = "RequiremanRainbowHighlight"
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0
			hl.Parent = char
		end
	end
end)

UserInputService.JumpRequest:Connect(function()
	if jumpOn then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- Gökkuşağı Döngüsü
local hue = 0
RunService.Heartbeat:Connect(function(dt)
	hue = (hue + dt * 0.25) % 1
	local color = Color3.fromHSV(hue, 0.85, 1)

	mainStroke.Color = color
	titleLabel.TextColor3 = color

	if speedOn then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed ~= 28 then
			hum.WalkSpeed = 28
		end
	end

	if rainbowHighlightOn and player.Character then
		local hl = player.Character:FindFirstChild("RequiremanRainbowHighlight")
		if hl then
			hl.FillColor = color
			hl.OutlineColor = color
		end
	end
end)
