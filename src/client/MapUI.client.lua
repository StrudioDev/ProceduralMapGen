--[[
	Map Generation UI
	Author: Antigravity
	
	Creates a simple GUI button to regenerate the map.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Helper to create the UI
local function CreateUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "MapGenUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
	
	local button = Instance.new("TextButton")
	button.Name = "RegenerateButton"
	button.Size = UDim2.new(0, 150, 0, 50)
	button.Position = UDim2.new(0.5, -75, 0.9, -60) -- Bottom center
	button.Text = "Regenerate Map"
	button.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 18
	button.Parent = screenGui
	
	-- Rounded corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button
	
	return button
end

local button = CreateUI()

-- Connect button click
button.MouseButton1Click:Connect(function()
	local remoteEvent = ReplicatedStorage:WaitForChild("RegenerateMap", 5)
	if remoteEvent then
		remoteEvent:FireServer()
	else
		warn("RegenerateMap RemoteEvent not found!")
	end
end)
