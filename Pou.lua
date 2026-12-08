-- PouServer | Script (normal, NÃO LocalScript)
-- Coloca em: ServerScriptService
-- Faz o personagem ficar invisível para os outros jogadores.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = Instance.new("RemoteEvent")
remote.Name = "PouInvisible"
remote.Parent = ReplicatedStorage

local originals = {} -- [player] = { [instância] = transparência original }
local invisible = {} -- [player] = true/false

local function isInvisPart(d)
	return (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal")
end

local function setInvisible(plr, on)
	local char = plr.Character
	if not char then return end

	if on then
		originals[plr] = {}
		for _, d in ipairs(char:GetDescendants()) do
			if isInvisPart(d) then
				originals[plr][d] = d.Transparency
				d.Transparency = 1
			end
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	else
		for d, original in pairs(originals[plr] or {}) do
			if d and d.Parent then
				d.Transparency = original
			end
		end
		originals[plr] = nil
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		end
	end
	invisible[plr] = on
end

remote.OnServerEvent:Connect(function(plr, on)
	if typeof(on) ~= "boolean" then return end
	setInvisible(plr, on)
end)

Players.PlayerRemoving:Connect(function(plr)
	originals[plr] = nil
	invisible[plr] = nil
end)

------------------------------------------------------------------
-- Invencível
------------------------------------------------------------------
local godRemote = Instance.new("RemoteEvent")
godRemote.Name = "PouGod"
godRemote.Parent = ReplicatedStorage

local godConnections = {}

local function setGod(plr, on)
	local char = plr.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if godConnections[plr] then
		godConnections[plr]:Disconnect()
		godConnections[plr] = nil
	end
	local ff = char:FindFirstChild("PouForceField")
	if ff then ff:Destroy() end

	if on then
		local field = Instance.new("ForceField")
		field.Name = "PouForceField"
		field.Visible = false
		field.Parent = char

		hum.Health = hum.MaxHealth
		godConnections[plr] = hum.HealthChanged:Connect(function()
			if hum.Health < hum.MaxHealth and hum.Health > 0 then
				hum.Health = hum.MaxHealth
			end
		end)
	end
end

godRemote.OnServerEvent:Connect(function(plr, on)
	if typeof(on) ~= "boolean" then return end
	setGod(plr, on)
end)

Players.PlayerRemoving:Connect(function(plr)
	if godConnections[plr] then
		godConnections[plr]:Disconnect()
		godConnections[plr] = nil
	end
end)
