--[[
	Procedural Map Generator (Perlin Noise Terrain - No Rocks)
	Author: Antigravity
	
	This script generates a 30x30 map with hills and mountains using Perlin Noise.
	It runs automatically when the server starts and listens for regeneration events.
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

-- Configuration
local CONFIG = {
	MapSize = Vector2.new(100, 100), -- Size in studs (X, Z)
	GridSize = 2,                  -- Size of each terrain block (lower = more detail, higher lag)
	
	-- Noise Settings
	NoiseScale = 15,               -- Zoom level of the noise (Higher = wider hills)
	HeightMultiplier = 12,          -- Max height deviation (Higher = taller mountains)
	BaseHeight = 5,                -- Minimum ground height
	
	-- Colors
	ColorLow = Color3.fromHex("7CBB5C"),   -- Grass Green
	ColorHigh = Color3.fromRGB(120, 120, 120), -- Stone Gray
	ColorPeak = Color3.fromRGB(255, 255, 255), -- Snow White
	
	MaterialLow = Enum.Material.Grass,
	MaterialHigh = Enum.Material.Slate,
	
	ContainerName = "GeneratedMap"
}

-- Helper Function: Get a random number in a range (supports floats)
local function RandomFloat(min, max)
	return min + math.random() * (max - min)
end

-- Cleanup existing map if it exists
local function CleanupMap()
	local existingFolder = Workspace:FindFirstChild(CONFIG.ContainerName)
	if existingFolder then
		existingFolder:Destroy()
	end
end

-- Main Generation Function
local function GenerateMap(seed)
	-- Set seed if provided, otherwise use random
	local actualSeed = seed or os.time()
	math.randomseed(actualSeed)
	
	print("Generating new map with seed: " .. actualSeed)
	CleanupMap()
	
	-- Create container folder
	local mapFolder = Instance.new("Folder")
	mapFolder.Name = CONFIG.ContainerName
	mapFolder.Parent = Workspace
	
	-- 1. Generate Terrain Grid
	local cols = math.floor(CONFIG.MapSize.X / CONFIG.GridSize)
	local rows = math.floor(CONFIG.MapSize.Y / CONFIG.GridSize)
	
	local noiseOffset = Vector2.new(math.random(1000), math.random(1000))
	
	for x = 0, cols - 1 do
		for z = 0, rows - 1 do
			-- Calculate World Position
			local worldX = (x * CONFIG.GridSize) - (CONFIG.MapSize.X / 2)
			local worldZ = (z * CONFIG.GridSize) - (CONFIG.MapSize.Y / 2)
			
			-- Calculate Perlin Noise Height
			-- math.noise(x, y, z) returns -0.5 to 0.5 (approx)
			local noiseX = (x * CONFIG.GridSize) / CONFIG.NoiseScale
			local noiseZ = (z * CONFIG.GridSize) / CONFIG.NoiseScale
			local noiseValue = math.noise(noiseX + noiseOffset.X, noiseZ + noiseOffset.Y, 0)
			
			-- Normalize and scale height
			local height = CONFIG.BaseHeight + (noiseValue * CONFIG.HeightMultiplier)
			
			-- Create Terrain Part (Column)
			local part = Instance.new("Part")
			part.Name = "Trn_" .. x .. "_" .. z
			part.Size = Vector3.new(CONFIG.GridSize, height + 10, CONFIG.GridSize) -- +10 to ensure it goes deep enough
			part.Position = Vector3.new(worldX, height/2, worldZ) -- Center is at height/2
			part.Anchored = true
			part.CanCollide = true
			
			-- Color/Material based on height
			-- height can range roughly from BaseHeight - HeightMult*0.5 to BaseHeight + HeightMult*0.5
			if height > CONFIG.BaseHeight + (CONFIG.HeightMultiplier * 0.3) then
				part.Color = CONFIG.ColorPeak -- Snow/Peak
				part.Material = Enum.Material.Snow
			elseif height > CONFIG.BaseHeight then
				part.Color = CONFIG.ColorHigh -- Rock/Mountain
				part.Material = CONFIG.MaterialHigh
			else
				part.Color = CONFIG.ColorLow -- Grass/Valley
				part.Material = CONFIG.MaterialLow
			end
			
			part.Parent = mapFolder
		end
	end
	
	print("Generaton Complete. Terrain grid created ("..cols.."x"..rows..").")
end

-- RemoteEvent Setup
local remoteEvent = ReplicatedStorage:FindFirstChild("RegenerateMap")
if not remoteEvent then
	remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = "RegenerateMap"
	remoteEvent.Parent = ReplicatedStorage
end

remoteEvent.OnServerEvent:Connect(function(player)
	GenerateMap()
	if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		player.Character.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 30, 0)
	end
end)

-- Allow global access
_G.RegenerateMap = GenerateMap

-- Run once on startup
GenerateMap()
