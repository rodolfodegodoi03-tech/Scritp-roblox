-- milk // maru neo build | execução direta sem travar
local Players = cloneref and cloneref(game:GetService("Players")) or game:GetService("Players")
local RunService = cloneref and cloneref(game:GetService("RunService")) or game:GetService("RunService")
local TweenService = cloneref and cloneref(game:GetService("TweenService")) or game:GetService("TweenService")
local ReplicatedStorage = cloneref and cloneref(game:GetService("ReplicatedStorage")) or game:GetService("ReplicatedStorage")
local VirtualUser = cloneref and cloneref(game:GetService("VirtualUser")) or game:GetService("VirtualUser")
local Workspace = cloneref and cloneref(game:GetService("Workspace")) or game:GetService("Workspace")
local TeleportService = cloneref and cloneref(game:GetService("TeleportService")) or game:GetService("TeleportService")
local HttpService = cloneref and cloneref(game:GetService("HttpService")) or game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local function getCommF()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		return remotes:FindFirstChild("CommF_")
	end
	return nil
end

local function getGuiParent()
	if type(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local okCore, core = pcall(function() return game:GetService("CoreGui") end)
	if okCore and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local connections = {}
local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

local function cleanup()
	for _, conn in ipairs(connections) do
		if conn and conn.Disconnect then
			pcall(function() conn:Disconnect() end)
		end
	end
	table.clear(connections)
	for _, root in ipairs({ getGuiParent(), LocalPlayer:FindFirstChild("PlayerGui") }) do
		local old = root and root:FindFirstChild("MilkNeoMaru")
		if old then pcall(function() old:Destroy() end) end
	end
end

local env = (type(getgenv) == "function" and getgenv()) or _G
if env.MilkCleanup then pcall(env.MilkCleanup) end
env.MilkCleanup = cleanup

local Config = {
	AutoFarm = false,
	BringMobs = false,
	FastAttack = false,
	AutoBoss = false,
	SelectedBoss = "Saber Expert",
	AutoRaid = false,
	AutoStats = false,
	StatTarget = "Melee",
	AutoHaki = false,
	AutoKen = false,
	AutoRaceV3 = false,
	AutoRaceV4 = false,
	FruitESP = false,
	ChestESP = false,
	PlayerESP = false,
	IslandESP = false,
	AutoRandomFruit = false,
	AutoStoreFruit = false,
	TweenSpeed = 300,
	SelectedWeapon = "Combat",
	NoClip = false,
	WalkSpeed = 16,
	CustomSpeed = false,
	AntiAFK = true,
	WhiteScreen = false
}

trackConn(LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end))

local QuestTable = {
	{ Level = 1, Mob = "Bandit", Quest = "BanditQuest1", Id = 1, QPos = CFrame.new(1059, 15, 1550), MPos = CFrame.new(1145, 17, 1634) },
	{ Level = 10, Mob = "Monkey", Quest = "JungleQuest", Id = 1, QPos = CFrame.new(-1598, 35, 153), MPos = CFrame.new(-1448, 67, 11) },
	{ Level = 15, Mob = "Gorilla", Quest = "JungleQuest", Id = 2, QPos = CFrame.new(-1598, 35, 153), MPos = CFrame.new(-1129, 40, -525) },
	{ Level = 30, Mob = "Pirate", Quest = "BuggyQuest1", Id = 1, QPos = CFrame.new(-1141, 4, 3831), MPos = CFrame.new(-1103, 13, 3896) },
	{ Level = 40, Mob = "Brute", Quest = "BuggyQuest1", Id = 2, QPos = CFrame.new(-1141, 4, 3831), MPos = CFrame.new(-1140, 14, 4322) },
	{ Level = 60, Mob = "Desert Bandit", Quest = "DesertQuest", Id = 1, QPos = CFrame.new(894, 5, 4392), MPos = CFrame.new(924, 6, 4481) },
	{ Level = 75, Mob = "Desert Officer", Quest = "DesertQuest", Id = 2, QPos = CFrame.new(894, 5, 4392), MPos = CFrame.new(1608, 8, 4371) },
	{ Level = 90, Mob = "Snow Bandit", Quest = "SnowQuest", Id = 1, QPos = CFrame.new(1389, 88, -1298), MPos = CFrame.new(1354, 87, -1393) },
	{ Level = 100, Mob = "Snowman", Quest = "SnowQuest", Id = 2, QPos = CFrame.new(1389, 88, -1298), MPos = CFrame.new(1201, 144, -1550) },
	{ Level = 120, Mob = "Chief Petty Officer", Quest = "MarineQuest2", Id = 1, QPos = CFrame.new(-5039, 27, 4324), MPos = CFrame.new(-4881, 22, 4273) }
}

local BossLocations = {
	["Saber Expert"] = CFrame.new(-1458, 29, -50),
	["The Gorilla King"] = CFrame.new(-1223, 6, -456),
	["Bobby"] = CFrame.new(-1147, 14, 4135),
	["Vice Admiral"] = CFrame.new(-4807, 21, 4360)
}

local TeleportPoints = {
	["starter island"] = CFrame.new(1059, 15, 1550),
	["jungle"] = CFrame.new(-1598, 35, 153),
	["pirate village"] = CFrame.new(-1141, 4, 3831),
	["desert"] = CFrame.new(894, 5, 4392),
	["frozen village"] = CFrame.new(1389, 88, -1298),
	["marine fortress"] = CFrame.new(-5039, 27, 4324)
}

local function getQuest()
	local lvl = 1
	pcall(function()
		lvl = LocalPlayer.Data.Level.Value
	end)
	local picked = QuestTable[1]
	for _, entry in ipairs(QuestTable) do
		if lvl >= entry.Level then
			picked = entry
		end
	end
	return picked
end

local activeTween = nil
local function tweenTo(cf)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local dist = (hrp.Position - cf.Position).Magnitude
	if dist <= 8 then
		hrp.CFrame = cf
		return
	end

	if activeTween then
		pcall(function() activeTween:Cancel() end)
		activeTween = nil
	end

	local timeSec = math.clamp(dist / math.max(Config.TweenSpeed, 50), 0.05, 15)
	local ok, tween = pcall(function()
		return TweenService:Create(hrp, TweenInfo.new(timeSec, Enum.EasingStyle.Linear), { CFrame = cf })
	end)
	if ok and tween then
		activeTween = tween
		tween:Play()
	end
end

local function equipSelectedWeapon()
	local char = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not char or not backpack then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end

	if not char:FindFirstChild(Config.SelectedWeapon) then
		local tool = backpack:FindFirstChild(Config.SelectedWeapon)
		if tool and tool:IsA("Tool") then
			pcall(function() hum:EquipTool(tool) end)
		end
	end
end

local function pulseAttack()
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:Button1Down(Vector2.new(640, 360))
		task.wait(Config.FastAttack and 0.03 or 0.12)
		VirtualUser:Button1Up(Vector2.new(640, 360))
	end)
end

trackConn(RunService.Stepped:Connect(function()
	local char = LocalPlayer.Character
	if not char then return end

	if Config.AutoFarm or Config.AutoBoss or Config.NoClip then
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.CanCollide = false
			end
		end
	end

	if Config.CustomSpeed then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hrp and hum and hum.MoveDirection.Magnitude > 0 then
			hrp.AssemblyLinearVelocity = Vector3.new(
				hum.MoveDirection.X * Config.WalkSpeed,
				hrp.AssemblyLinearVelocity.Y,
				hum.MoveDirection.Z * Config.WalkSpeed
			)
		end
	end
end))

task.spawn(function()
	while task.wait(0.12) do
		if not Config.AutoFarm then continue end
		pcall(function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			local q = getQuest()
			local questGui = LocalPlayer:FindFirstChild("PlayerGui")
				and LocalPlayer.PlayerGui:FindFirstChild("Main")
				and LocalPlayer.PlayerGui.Main:FindFirstChild("Quest")

			if questGui and not questGui.Visible then
				tweenTo(q.QPos)
				if (hrp.Position - q.QPos.Position).Magnitude < 14 then
					local comm = getCommF()
					if comm then
						pcall(function() comm:InvokeServer("StartQuest", q.Quest, q.Id) end)
					end
					task.wait(0.4)
				end
			else
				local enemies = Workspace:FindFirstChild("Enemies")
				local target = nil
				if enemies then
					for _, mob in ipairs(enemies:GetChildren()) do
						local hum = mob:FindFirstChildOfClass("Humanoid")
						local mhrp = mob:FindFirstChild("HumanoidRootPart")
						if mob.Name == q.Mob and hum and hum.Health > 0 and mhrp then
							target = mob
							break
						end
					end
				end

				if target and target:FindFirstChild("HumanoidRootPart") then
					local mhrp = target.HumanoidRootPart
					if Config.BringMobs and enemies then
						for _, other in ipairs(enemies:GetChildren()) do
							local ohum = other:FindFirstChildOfClass("Humanoid")
							local ohrp = other:FindFirstChild("HumanoidRootPart")
							if other.Name == q.Mob and ohum and ohum.Health > 0 and ohrp then
								ohrp.CFrame = mhrp.CFrame * CFrame.new(math.random(-2, 2), 0, math.random(-2, 2))
								ohrp.CanCollide = false
							end
						end
					end
					tweenTo(mhrp.CFrame * CFrame.new(0, 12, 0))
					equipSelectedWeapon()
					pulseAttack()
				else
					tweenTo(q.MPos)
				end
			end
		end)
	end
end)

task.spawn(function()
	while task.wait(0.2) do
		if not Config.AutoBoss then continue end
		pcall(function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			local enemies = Workspace:FindFirstChild("Enemies")
			local bossModel = nil
			if enemies then
				for _, mob in ipairs(enemies:GetChildren()) do
					local hum = mob:FindFirstChildOfClass("Humanoid")
					local bhrp = mob:FindFirstChild("HumanoidRootPart")
					if mob.Name == Config.SelectedBoss and hum and hum.Health > 0 and bhrp then
						bossModel = mob
						break
					end
				end
			end

			if bossModel and bossModel:FindFirstChild("HumanoidRootPart") then
				local bhrp = bossModel.HumanoidRootPart
				tweenTo(bhrp.CFrame * CFrame.new(0, 14, 0))
				equipSelectedWeapon()
				pulseAttack()
			else
				local fallback = BossLocations[Config.SelectedBoss]
				if fallback then tweenTo(fallback) end
			end
		end)
	end
end)

task.spawn(function()
	while task.wait(0.25) do
		if not Config.AutoRaid then continue end
		pcall(function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			local enemies = Workspace:FindFirstChild("Enemies")
			local nearest = nil
			local bestDist = math.huge
			if enemies then
				for _, mob in ipairs(enemies:GetChildren()) do
					local hum = mob:FindFirstChildOfClass("Humanoid")
					local mhrp = mob:FindFirstChild("HumanoidRootPart")
					if hum and hum.Health > 0 and mhrp then
						local d = (hrp.Position - mhrp.Position).Magnitude
						if d < bestDist then
							bestDist = d
							nearest = mhrp
						end
					end
				end
			end

			if nearest then
				tweenTo(nearest.CFrame * CFrame.new(0, 13, 0))
				equipSelectedWeapon()
				pulseAttack()
			end
		end)
	end
end)

task.spawn(function()
	while task.wait(1) do
		local comm = getCommF()
		if Config.AutoStats and comm then
			pcall(function()
				if LocalPlayer.Data.Points.Value > 0 then
					comm:InvokeServer("AddPoint", Config.StatTarget, 1)
				end
			end)
		end

		if Config.AutoHaki and comm then
			pcall(function()
				local char = LocalPlayer.Character
				if char and not char:FindFirstChild("HasBuso") then
					comm:InvokeServer("Buso")
				end
			end)
		end

		if Config.AutoKen and comm then
			pcall(function() comm:InvokeServer("Ken", true) end)
		end

		if Config.AutoRaceV3 and comm then
			pcall(function() comm:InvokeServer("ActivateAbility") end)
		end

		if Config.AutoRaceV4 and comm then
			pcall(function() comm:InvokeServer("Awakening", true) end)
		end

		if Config.AutoRandomFruit and comm then
			pcall(function() comm:InvokeServer("Cousin", "Buy") end)
		end

		if Config.AutoStoreFruit and comm then
			pcall(function()
				for _, bag in ipairs({ LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character }) do
					if bag then
						for _, item in ipairs(bag:GetChildren()) do
							if item:IsA("Tool") and string.find(string.lower(item.Name), "fruit") then
								comm:InvokeServer("StoreFruit", item:GetAttribute("OriginalName") or item.Name, item)
							end
						end
					end
				end
			end)
		end
	end
end)

local function clearTag(tag)
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj.Name == tag then
			pcall(function() obj:Destroy() end)
		end
	end
end

local function attachTag(adornee, labelText, color, tag)
	if adornee:FindFirstChild(tag) then
		local lbl = adornee[tag]:FindFirstChildOfClass("TextLabel")
		if lbl then lbl.Text = labelText end
		return
	end

	local bg = Instance.new("BillboardGui")
	bg.Name = tag
	bg.Size = UDim2.new(0, 170, 0, 26)
	bg.AlwaysOnTop = true
	bg.StudsOffset = Vector3.new(0, 2.5, 0)
	bg.Parent = adornee

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color
	lbl.TextStrokeTransparency = 0.2
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 12
	lbl.Text = labelText
	lbl.Parent = bg
end

task.spawn(function()
	while task.wait(1.5) do
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")

		if Config.FruitESP then
			for _, obj in ipairs(Workspace:GetChildren()) do
				if string.find(string.lower(obj.Name), "fruit") and obj:FindFirstChild("Handle") then
					local dist = hrp and math.floor((hrp.Position - obj.Handle.Position).Magnitude) or 0
					attachTag(obj.Handle, "[fruit] " .. obj.Name .. " [" .. dist .. "m]", Color3.fromRGB(255, 90, 90), "MilkTagFruit")
				end
			end
		else
			clearTag("MilkTagFruit")
		end

		if Config.ChestESP then
			for _, obj in ipairs(Workspace:GetDescendants()) do
				if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest") then
					local dist = hrp and math.floor((hrp.Position - obj.Position).Magnitude) or 0
					attachTag(obj, "[chest] " .. dist .. "m", Color3.fromRGB(255, 215, 70), "MilkTagChest")
				end
			end
		else
			clearTag("MilkTagChest")
		end

		if Config.PlayerESP then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
					local phrp = plr.Character.HumanoidRootPart
					local phum = plr.Character:FindFirstChildOfClass("Humanoid")
					local hp = phum and math.floor(phum.Health) or 0
					local dist = hrp and math.floor((hrp.Position - phrp.Position).Magnitude) or 0
					attachTag(phrp, plr.Name .. " | hp:" .. hp .. " | " .. dist .. "m", Color3.fromRGB(120, 210, 255), "MilkTagPlayer")
				end
			end
		else
			clearTag("MilkTagPlayer")
		end

		if Config.IslandESP then
			local mapFolder = Workspace:FindFirstChild("Map")
			if mapFolder then
				for _, isl in ipairs(mapFolder:GetChildren()) do
					local anchor = isl:FindFirstChildWhichIsA("BasePart", true)
					if anchor then
						local dist = hrp and math.floor((hrp.Position - anchor.Position).Magnitude) or 0
						attachTag(anchor, "[island] " .. isl.Name .. " [" .. dist .. "m]", Color3.fromRGB(160, 255, 160), "MilkTagIsland")
					end
				end
			end
		else
			clearTag("MilkTagIsland")
		end
	end
end)

local function serverHop()
	pcall(function()
		local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"
		local raw = game:HttpGet(url)
		local parsed = HttpService:JSONDecode(raw)
		if parsed and parsed.data then
			for _, srv in ipairs(parsed.data) do
				if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
					break
				end
			end
		end
	end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MilkNeoMaru"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = getGuiParent()

local WhiteOverlay = Instance.new("Frame")
WhiteOverlay.Name = "WhiteScreenOverlay"
WhiteOverlay.Size = UDim2.new(1, 0, 1, 0)
WhiteOverlay.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
WhiteOverlay.BackgroundTransparency = 1
WhiteOverlay.Visible = false
WhiteOverlay.ZIndex = 80
WhiteOverlay.Parent = ScreenGui

local FloatToggle = Instance.new("TextButton")
FloatToggle.Name = "MilkFloatBtn"
FloatToggle.Size = UDim2.new(0, 74, 0, 30)
FloatToggle.Position = UDim2.new(0.02, 0, 0.14, 0)
FloatToggle.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
FloatToggle.TextColor3 = Color3.fromRGB(240, 240, 245)
FloatToggle.Font = Enum.Font.Code
FloatToggle.TextSize = 12
FloatToggle.Text = "milk ui"
FloatToggle.Active = true
FloatToggle.Draggable = true
FloatToggle.ZIndex = 40
FloatToggle.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(0, 6)
FloatCorner.Parent = FloatToggle

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 420, 0, 260)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 7)
MainCorner.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 7)
TopCorner.Parent = TopBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -40, 1, 0)
TitleLbl.Position = UDim2.new(0, 10, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "milk // maru neo"
TitleLbl.TextColor3 = Color3.fromRGB(235, 235, 240)
TitleLbl.Font = Enum.Font.Code
TitleLbl.TextSize = 12
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 20)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
CloseBtn.TextColor3 = Color3.fromRGB(220, 220, 225)
CloseBtn.Font = Enum.Font.Code
CloseBtn.TextSize = 12
CloseBtn.Text = "x"
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 5)
CloseCorner.Parent = CloseBtn

local function toggleUi()
	MainFrame.Visible = not MainFrame.Visible
end

CloseBtn.MouseButton1Click:Connect(toggleUi)
FloatToggle.MouseButton1Click:Connect(toggleUi)

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 114, 1, -36)
Sidebar.Position = UDim2.new(0, 6, 0, 33)
Sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.Parent = MainFrame

local SideCorner = Instance.new("UICorner")
SideCorner.CornerRadius = UDim.new(0, 6)
SideCorner.Parent = Sidebar

local SideList = Instance.new("UIListLayout")
SideList.Padding = UDim.new(0, 4)
SideList.Parent = Sidebar

local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -128, 1, -36)
ContentHolder.Position = UDim2.new(0, 124, 0, 33)
ContentHolder.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame

local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0, 6)
ContentCorner.Parent = ContentHolder

local pages = {}
local tabButtons = {}

local function createMenu(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name
	page.Size = UDim2.new(1, -8, 1, -8)
	page.Position = UDim2.new(0, 4, 0, 4)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.Visible = false
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Parent = ContentHolder

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.Parent = page

	trackConn(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
	end))

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 26)
	btn.Position = UDim2.new(0, 3, 0, 
