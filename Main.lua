-- WarLandBlox_Merged_Adapter.lua
-- Khung gộp WarLandBlox_3 + UI Adapter (Fluent / Orion / Redz / Fallback)
-- Không tự bịa phần bị đứt ở cuối ScriptEnglish.txt; các module mở rộng bọc an toàn.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local CONFIG = {
	UIProvider = "Auto", -- "Auto" | "Fluent" | "Orion" | "Redz" | "Fallback"
	SeaManual = 0,
	FarmOffset = Vector3.new(0, 22, 0),
	TweenSpeed = 200,
	QuestTweenSpeed = 235,
	WeaponMode = "Auto", -- "Auto" | "Melee" | "Sword"
	AutoEquip = true,
	AutoQuest = true,
	AutoHaki = true,
	AutoAttack = true,
	AttackDelay = 0.08,
	-- Cờ module lấy từ ScriptEnglish_2 (mặc định tắt để tránh lỗi remote cũ)
	EnableRaidEntrance = false,
	EnableESP = false,
	MasteryMode = "Near Mob",
}

local State = {
	Farming = false,
	ActiveTween = nil,
	BodyVel = nil,
	NoclipConn = nil,
	CommF = nil,
	LastQuestAttempt = 0,
	LastQuestName = nil,
	LastQuestTime = 0,
}

local function SafeFindRemote()
	pcall(function()
		State.CommF = ReplicatedStorage:FindFirstChild("CommF_", true)
	end)
end
SafeFindRemote()

local function IsAlive(model)
	if not model or not model:IsA("Model") then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local function GetCurrentSea()
	if CONFIG.SeaManual == 1 or CONFIG.SeaManual == 2 or CONFIG.SeaManual == 3 then
		return CONFIG.SeaManual
	end
	local id = game.PlaceId
	if id == 2753915549 then return 1
	elseif id == 4442272183 then return 2
	elseif id == 7449423635 then return 3 end
	return 1
end

local function GetPlayerLevel()
	local data = LocalPlayer:FindFirstChild("Data")
	local lv = data and data:FindFirstChild("Level")
	return lv and lv.Value or 1
end

-- Sửa logic từ ScriptEnglish_2: (not (MasteryMode == "Near Mob")) thay vì (not MasteryMode == ...)
local function ShouldStopMastery()
	return not (CONFIG.MasteryMode == "Near Mob")
end

-- Sửa lỗi chính tả Tweem -> Tween & lệch pos/Pos
local function TweenToCFrame(hrp, targetCF, speed)
	if not hrp then return end
	if State.ActiveTween then
		State.ActiveTween:Cancel()
		State.ActiveTween = nil
	end
	local dist = (targetCF.Position - hrp.Position).Magnitude
	local duration = math.clamp(dist / math.max(speed or CONFIG.TweenSpeed, 1), 0.05, 12)
	local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCF })
	State.ActiveTween = tween
	tween:Play()
	task.wait(duration)
end

-- Lọc vũ khí theo loại thay vì lấy index/Tool đầu tiên
local function FindBestWeapon(mode)
	local char = LocalPlayer.Character
	local bp = LocalPlayer:FindFirstChild("Backpack")
	local pools = {}
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") then table.insert(pools, t) end
		end
	end
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then table.insert(pools, t) end
		end
	end

	local function matchMode(tool, targetMode)
		local tip = tostring(tool.ToolTip or "")
		if targetMode == "Melee" then return tip == "Melee" end
		if targetMode == "Sword" then return tip == "Sword" end
		return tip == "Melee" or tip == "Sword"
	end

	for _, tool in ipairs(pools) do
		if mode ~= "Auto" and matchMode(tool, mode) then
			return tool
		end
	end
	for _, tool in ipairs(pools) do
		if matchMode(tool, "Auto") then
			return tool
		end
	end
	return nil
end

local function EquipWeapon()
	if not CONFIG.AutoEquip then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (char and hum) then return end

	local current = char:FindFirstChildOfClass("Tool")
	if current and current.ToolTip ~= "Gun" and current.ToolTip ~= "Blox Fruit" then
		return
	end
	local best = FindBestWeapon(CONFIG.WeaponMode)
	if best and best.Parent ~= char then
		pcall(function() hum:EquipTool(best) end)
	end
end

local function EnableHaki()
	if not CONFIG.AutoHaki then return end
	if not State.CommF then SafeFindRemote() end
	local char = LocalPlayer.Character
	if char and not char:FindFirstChild("HasBuso") and State.CommF then
		pcall(function() State.CommF:InvokeServer("Buso") end)
	end
end

local function EnablePhysics(hrp)
	if not State.BodyVel or State.BodyVel.Parent ~= hrp then
		if State.BodyVel then State.BodyVel:Destroy() end
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		bv.Velocity = Vector3.zero
		bv.Parent = hrp
		State.BodyVel = bv
	end
	if not State.NoclipConn then
		State.NoclipConn = RunService.Stepped:Connect(function()
			local char = LocalPlayer.Character
			if char then
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end
		end)
	end
end

local function DisablePhysics()
	if State.BodyVel then State.BodyVel:Destroy(); State.BodyVel = nil end
	if State.NoclipConn then State.NoclipConn:Disconnect(); State.NoclipConn = nil end
end

-- Khung Raid Entrance an toàn (thay cho đoạn requestEntrance bị cắt ở cuối ScriptEnglish_2)
local function TriggerRaidEntrance()
	if not CONFIG.EnableRaidEntrance then return end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local commF = remotes and remotes:FindFirstChild("CommF_") or State.CommF
	if commF then
		pcall(function()
			commF:InvokeServer("RaidEntrance")
		end)
	end
end

-- Fast Attack độc lập
task.spawn(function()
	local Modules = ReplicatedStorage:FindFirstChild("Modules")
	local Net = Modules and Modules:FindFirstChild("Net")
	local RegisterAttack = Net and Net:FindFirstChild("RE/RegisterAttack")
	local RegisterHit = Net and Net:FindFirstChild("RE/RegisterHit")
	if not (RegisterAttack and RegisterHit) then return end

	local lastAttack = 0
	RunService.Heartbeat:Connect(function()
		if not CONFIG.AutoAttack then return end
		local now = os.clock()
		if now - lastAttack < CONFIG.AttackDelay then return end
		lastAttack = now

		local char = LocalPlayer.Character
		local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
		if not (char and root and IsAlive(char)) then return end
		local tool = char:FindFirstChildOfClass("Tool")
		if not tool or tool.ToolTip == "Gun" then return end

		local enemies = workspace:FindFirstChild("Enemies")
		if not enemies then return end

		local targets, seen, primary = {}, {}, nil
		local bestDist = 100
		for _, entity in ipairs(enemies:GetChildren()) do
			if #targets >= 12 then break end
			if entity:IsA("Model") and entity ~= char and not seen[entity] and IsAlive(entity) and not entity:GetAttribute("IsBoat") then
				local head = entity:FindFirstChild("Head") or entity:FindFirstChild("HumanoidRootPart")
				if head then
					local d = (head.Position - root.Position).Magnitude
					if d < 100 then
						seen[entity] = true
						table.insert(targets, { entity, head })
						if d < bestDist then bestDist = d; primary = head end
					end
				end
			end
		end
		if primary and #targets > 0 then
			pcall(function()
				RegisterAttack:FireServer(CONFIG.AttackDelay)
				RegisterHit:FireServer(primary, targets)
				tool:Activate()
			end)
		end
	end)
end)

local function StopFarm()
	State.Farming = false
	if State.ActiveTween then State.ActiveTween:Cancel(); State.ActiveTween = nil end
	DisablePhysics()
end

local function StartFarm(setStatus)
	if State.Farming then return end
	State.Farming = true
	task.spawn(function()
		while State.Farming do
			local ok, err = pcall(function()
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not (hrp and IsAlive(char)) then return end

				EnablePhysics(hrp)
				EnableHaki()
				EquipWeapon()
				if CONFIG.EnableRaidEntrance then TriggerRaidEntrance() end

				local enemies = workspace:FindFirstChild("Enemies")
				local target, bestDist = nil, math.huge
				if enemies then
					for _, e in ipairs(enemies:GetChildren()) do
						if e:IsA("Model") and IsAlive(e) then
							local eHrp = e:FindFirstChild("HumanoidRootPart")
							if eHrp then
								local d = (eHrp.Position - hrp.Position).Magnitude
								if d < bestDist then bestDist = d; target = e end
							end
						end
					end
				end

				if target then
					local eHrp = target:FindFirstChild("HumanoidRootPart")
					if eHrp then
						if setStatus then setStatus("Sea " .. GetCurrentSea() .. " | Farm: " .. target.Name) end
						local pos = eHrp.Position + CONFIG.FarmOffset
						TweenToCFrame(hrp, CFrame.lookAt(pos, eHrp.Position), CONFIG.TweenSpeed)
					end
				elseif setStatus then
					setStatus("Sea " .. GetCurrentSea() .. " | Lv " .. GetPlayerLevel() .. " | Chờ quái")
				end
			end)
			if not ok then warn("[WarLandBlox] Farm error:", err) end
			task.wait(0.1)
		end
		DisablePhysics()
	end)
end

-- =================================================================
-- UI ADAPTER: FLUENT / ORION / REDZ -> FALLBACK GUI
-- =================================================================
local function TryLoad(url)
	local ok, lib = pcall(function()
		return loadstring(game:HttpGet(url))()
	end)
	return ok and lib or nil
end

local function BuildUI()
	local setStatus = function(_) end

	local function bindActions(addToggle, addDropdown, setStatusFn)
		setStatus = setStatusFn or setStatus
		addToggle("Auto Farm", false, function(v)
			if v then StartFarm(setStatus) else StopFarm() end
		end)
		addToggle("Auto Haki", CONFIG.AutoHaki, function(v)
			CONFIG.AutoHaki = v
			if v then EnableHaki() end
		end)
		addToggle("Fast Attack", CONFIG.AutoAttack, function(v)
			CONFIG.AutoAttack = v
		end)
		addToggle("Raid Entrance (ScriptEnglish)", CONFIG.EnableRaidEntrance, function(v)
			CONFIG.EnableRaidEntrance = v
		end)
		addDropdown("Weapon Mode", { "Auto", "Melee", "Sword" }, CONFIG.WeaponMode, function(v)
			CONFIG.WeaponMode = v
		end)
	end

	-- 1. Thử Fluent (nếu bạn có URL/file riêng thì thay vào đây)
	if CONFIG.UIProvider == "Auto" or CONFIG.UIProvider == "Fluent" then
		local Fluent = rawget(_G, "FluentLib")
		if Fluent and Fluent.CreateWindow then
			local win = Fluent:CreateWindow({ Title = "WarLandBlox", SubTitle = "Merged", TabWidth = 140, Size = UDim2.fromOffset(520, 340) })
			local tab = win:AddTab({ Title = "Main", Icon = "" })
			bindActions(
				function(name, def, cb)
					local t = tab:AddToggle(name, { Title = name, Default = def })
					t:OnChanged(function() cb(t.Value) end)
				end,
				function(name, vals, def, cb)
					local d = tab:AddDropdown(name, { Title = name, Values = vals, Default = def })
					d:OnChanged(function(v) cb(v) end)
				end,
				function(txt) win:Notify({ Title = "Status", Content = txt, Duration = 2 }) end
			)
			return
		end
	end

	-- 2. Thử Orion
	if CONFIG.UIProvider == "Auto" or CONFIG.UIProvider == "Orion" then
		local Orion = rawget(_G, "OrionLib") or TryLoad("https://raw.githubusercontent.com/shlexware/Orion/main/source")
		if Orion and Orion.MakeWindow then
			local win = Orion:MakeWindow({ Name = "WarLandBlox", HidePremium = false, SaveConfig = false })
			local tab = win:MakeTab({ Name = "Main" })
			bindActions(
				function(name, def, cb) tab:AddToggle({ Name = name, Default = def, Callback = cb }) end,
				function(name, vals, def, cb) tab:AddDropdown({ Name = name, Options = vals, Default = def, Callback = cb }) end,
				function(txt) Orion:MakeNotification({ Name = "WarLandBlox", Content = txt, Time = 2 }) end
			)
			return
		end
	end

	-- 3. Thử Redz (nếu có global RedzLib)
	if CONFIG.UIProvider == "Auto" or CONFIG.UIProvider == "Redz" then
		local Redz = rawget(_G, "RedzLib")
		if Redz and Redz.MakeWindow then
			local win = Redz:MakeWindow({ Title = "WarLandBlox", SubTitle = "Merged" })
			local tab = win:MakeTab({ Title = "Main" })
			bindActions(
				function(name, def, cb) if tab.AddToggle then tab:AddToggle({ Title = name, Default = def, Callback = cb }) end end,
				function(name, vals, def, cb) if tab.AddDropdown then tab:AddDropdown({ Title = name, Options = vals, Default = def, Callback = cb }) end end,
				nil
			)
			return
		end
	end

	-- 4. Fallback GUI (luôn mở được nếu thư viện ngoài lỗi/bị chặn)
	local gui = Instance.new("ScreenGui")
	gui.Name = "WarLandBloxMergedUI"
	gui.ResetOnSpawn = false
	local parent = (type(gethui) == "function" and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
	gui.Parent = parent

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(260, 190)
	frame.Position = UDim2.fromScale(0.05, 0.3)
	frame.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	frame.Parent = gui
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -16, 0, 28)
	status.Position = UDim2.fromOffset(8, 8)
	status.BackgroundTransparency = 1
	status.TextColor3 = Color3.fromRGB(0, 220, 255)
	status.TextSize = 11
	status.Text = "Fallback UI | Ready"
	status.Parent = frame

	local y = 44
	local function addBtn(label, init, onClick)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -16, 0, 30)
		btn.Position = UDim2.fromOffset(8, y)
		y += 36
		local active = init
		btn.Text = label .. ": " .. (active and "ON" or "OFF")
		btn.BackgroundColor3 = active and Color3.fromRGB(40, 170, 90) or Color3.fromRGB(180, 55, 55)
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Parent = frame
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
		btn.MouseButton1Click:Connect(function()
			active = not active
			btn.Text = label .. ": " .. (active and "ON" or "OFF")
			btn.BackgroundColor3 = active and Color3.fromRGB(40, 170, 90) or Color3.fromRGB(180, 55, 55)
			onClick(active)
		end)
	end

	bindActions(
		function(name, def, cb) addBtn(name, def, cb) end,
		function(_, _, _, cb) cb("Auto") end,
		function(txt) status.Text = txt end
	)
end

BuildUI()
