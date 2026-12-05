repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")
local enemies = workspace:WaitForChild("Enemies")

if playerGui:FindFirstChild("M7clrHubGui") then
	playerGui.M7clrHubGui:Destroy()
end

local farmRunning = false
local chestFarmRunning = false
local islandMoveRunning = false
local fruitGrabMoving = false
local waterWalkEnabled = false
local highJumpEnabled = false
local targetIslandPos = nil
local activeChestGoal = nil
local activeFruitGoal = nil
local fruitEspEnabled = false
local autoGrabEnabled = false
local fruitMenuOpen = false
local islandMenuOpen = false
local extrasMenuOpen = false
local isMinimized = false
local killCount = 0
local chestCount = 0

local farmSpeed = 150
local fruitMoveSpeed = 150
local farmRange = 75
local farmOffset = Vector3.new(0, 22, 0)
local normalJumpPower = 50
local boostedJumpPower = 95

local arabicFont = Enum.Font.GothamMedium

local sea = ({
	[2753915549] = "sea1", [85211729168715] = "sea1",
	[4442272183] = "sea2", [79091703265657] = "sea2",
	[7449423635] = "sea3", [100117331123089] = "sea3",
})[game.PlaceId]

local comm, registerAttack, registerHit
pcall(function()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	comm = remotes and remotes:FindFirstChild("CommF_")
	local modules = ReplicatedStorage:FindFirstChild("Modules")
	local net = modules and modules:FindFirstChild("Net")
	if net then
		registerAttack = net:FindFirstChild("RE/RegisterAttack") or net:FindFirstChild("RegisterAttack")
		registerHit = net:FindFirstChild("RE/RegisterHit") or net:FindFirstChild("RegisterHit")
	end
	if comm then
		pcall(function() comm:InvokeServer("SetTeam", "Pirates") end)
	end
end)

local islandsBySea = {
	sea1 = {
		{name = "Starter Island (البداية)", pos = Vector3.new(1045, 30, 1560)},
		{name = "Jungle (الغابة)", pos = Vector3.new(-1448, 70, 11)},
		{name = "Pirate Village (قرية القراصنة)", pos = Vector3.new(-1103, 25, 3896)},
		{name = "Desert (الصحراء)", pos = Vector3.new(924, 20, 4481)},
		{name = "Frozen Village (القرية الثلجية)", pos = Vector3.new(1354, 90, -1393)},
		{name = "Marine Fortress (قلعة البحرية)", pos = Vector3.new(-4881, 30, 4273)},
		{name = "Skylands (جزر السماء)", pos = Vector3.new(-4953, 300, -2899)},
		{name = "Prison (السجن)", pos = Vector3.new(5098, 15, 474)},
		{name = "Colosseum (الكولوسيوم)", pos = Vector3.new(-1820, 55, -2740)},
		{name = "Magma Village (قرية الحمم)", pos = Vector3.new(-5411, 20, 8454)},
		{name = "Fountain City (مدينة النافورة)", pos = Vector3.new(5551, 85, 3930)},
	},
	sea2 = {
		{name = "Kingdom of Rose (الميناء / الوسط)", pos = Vector3.new(-285, 75, 305)},
		{name = "Green Zone (المنطقة الخضراء)", pos = Vector3.new(-2448, 78, -3210)},
		{name = "Graveyard (المقبرة)", pos = Vector3.new(-5411, 55, -782)},
		{name = "Snow Mountain (الجبل الثلجي)", pos = Vector3.new(1384, 130, -1324)},
		{name = "Hot and Cold (النار والجليد)", pos = Vector3.new(-5927, 25, -5025)},
		{name = "Cursed Ship (السفينة الملعونة)", pos = Vector3.new(923, 130, 32853)},
		{name = "Ice Castle (قلعة الجليد)", pos = Vector3.new(6148, 300, -6741)},
		{name = "Forgotten Island (الجزيرة المنسية)", pos = Vector3.new(-3032, 320, -2975)},
		{name = "Colosseum Sea 2 (الكولوسيوم)", pos = Vector3.new(-1850, 80, 1295)},
	},
	sea3 = {
		{name = "Port Town (ميناء العالم الثالث)", pos = Vector3.new(-246, 52, 5584)},
		{name = "Hydra Island (جزيرة الهيدرا)", pos = Vector3.new(4704, 1048, 679)},
		{name = "Great Tree (الشجرة العظيمة)", pos = Vector3.new(2286, 80, -7159)},
		{name = "Floating Turtle (السلحفاة العائمة)", pos = Vector3.new(-13274, 338, -7769)},
		{name = "Haunted Castle (القلعة المسكونة)", pos = Vector3.new(-9505, 178, 6158)},
		{name = "Sea of Treats / Cake (جزيرة الكيك)", pos = Vector3.new(-2374, 42, -12125)},
		{name = "Tiki Outpost (تيكي أوتبوست)", pos = Vector3.new(-16303, 195, -268)},
	}
}

local currentSeaIslands = islandsBySea[sea] or islandsBySea.sea2
local selectedIslandIndex = 1

local quests = {
	sea1 = {
		{min = 1, max = 9, mob = "Bandit", id = "BanditQuest1", index = 1, position = CFrame.new(1045.96, 27.00, 1560.82)},
		{min = 10, max = 14, mob = "Monkey", id = "JungleQuest", index = 1, position = CFrame.new(-1448.51, 67.85, 11.46)},
		{min = 15, max = 29, mob = "Gorilla", id = "JungleQuest", index = 2, position = CFrame.new(-1129.88, 40.46, -525.42)},
		{min = 30, max = 39, mob = "Pirate", id = "BuggyQuest1", index = 1, position = CFrame.new(-1103.51, 13.75, 3896.09)},
		{min = 40, max = 59, mob = "Brute", id = "BuggyQuest1", index = 2, position = CFrame.new(-1140.08, 14.80, 4322.92)},
		{min = 60, max = 74, mob = "Desert Bandit", id = "DesertQuest", index = 1, position = CFrame.new(924.79, 6.44, 4481.58)},
		{min = 75, max = 89, mob = "Desert Officer", id = "DesertQuest", index = 2, position = CFrame.new(1608.28, 8.61, 4371.00)},
		{min = 90, max = 99, mob = "Snow Bandit", id = "SnowQuest", index = 1, position = CFrame.new(1354.34, 87.27, -1393.94)},
		{min = 100, max = 119, mob = "Snowman", id = "SnowQuest", index = 2, position = CFrame.new(1201.64, 144.57, -1550.06)},
		{min = 120, max = 149, mob = "Chief Petty Officer", id = "MarineQuest2", index = 1, position = CFrame.new(-4881.23, 22.65, 4273.75)},
		{min = 150, max = 174, mob = "Sky Bandit", id = "SkyQuest", index = 1, position = CFrame.new(-4953.20, 295.74, -2899.22)},
		{min = 175, max = 189, mob = "Dark Master", id = "SkyQuest", index = 2, position = CFrame.new(-5259.84, 391.39, -2229.03)},
		{min = 190, max = 209, mob = "Prisoner", id = "PrisonerQuest", index = 1, position = CFrame.new(5098.97, -0.32, 474.23)},
		{min = 210, max = 249, mob = "Dangerous Prisoner", id = "PrisonerQuest", index = 2, position = CFrame.new(5654.56, 15.63, 866.29)},
		{min = 250, max = 274, mob = "Toga Warrior", id = "ColosseumQuest", index = 1, position = CFrame.new(-1820.21, 51.68, -2740.66)},
		{min = 275, max = 299, mob = "Gladiator", id = "ColosseumQuest", index = 2, position = CFrame.new(-1292.83, 56.38, -3339.03)},
		{min = 300, max = 324, mob = "Military Soldier", id = "MagmaQuest", index = 1, position = CFrame.new(-5411.16, 11.08, 8454.29)},
		{min = 325, max = 374, mob = "Military Spy", id = "MagmaQuest", index = 2, position = CFrame.new(-5802.86, 86.26, 8828.85)},
		{min = 375, max = 399, mob = "Fishman Warrior", id = "FishmanQuest", index = 1, position = CFrame.new(60878.30, 18.48, 1543.75)},
		{min = 400, max = 449, mob = "Fishman Commando", id = "FishmanQuest", index = 2, position = CFrame.new(61922.63, 18.48, 1493.93)},
		{min = 450, max = 474, mob = "God's Guard", id = "SkyExp1Quest", index = 1, position = CFrame.new(-4710.04, 845.27, -1927.30)},
		{min = 475, max = 524, mob = "Shanda", id = "SkyExp1Quest", index = 2, position = CFrame.new(-7678.48, 5566.40, -497.21)},
		{min = 525, max = 549, mob = "Royal Squad", id = "SkyExp2Quest", index = 1, position = CFrame.new(-7624.25, 5658.13, -1467.35)},
		{min = 550, max = 624, mob = "Royal Soldier", id = "SkyExp2Quest", index = 2, position = CFrame.new(-7836.75, 5645.66, -1790.62)},
		{min = 625, max = 649, mob = "Galley Pirate", id = "FountainQuest", index = 1, position = CFrame.new(5551.02, 78.90, 3930.41)},
		{min = 650, max = math.huge, mob = "Galley Captain", id = "FountainQuest", index = 2, position = CFrame.new(5441.95, 42.50, 4950.09)},
	},
	sea2 = {
		{min = 700, max = 724, mob = "Raider", id = "Area1Quest", index = 1, position = CFrame.new(-728.32, 52.77, 2345.77)},
		{min = 725, max = 774, mob = "Mercenary", id = "Area1Quest", index = 2, position = CFrame.new(-1004.32, 80.15, 1424.61)},
		{min = 775, max = 799, mob = "Swan Pirate", id = "Area2Quest", index = 1, position = CFrame.new(1068.66, 137.61, 1322.10)},
		{min = 800, max = 874, mob = "Factory Staff", id = "Area2Quest", index = 2, position = CFrame.new(73.07, 81.86, -27.47)},
		{min = 875, max = 899, mob = "Marine Lieutenant", id = "MarineQuest3", index = 1, position = CFrame.new(-2821.37, 75.89, -3070.08)},
		{min = 900, max = 949, mob = "Marine Captain", id = "MarineQuest3", index = 2, position = CFrame.new(-1861.23, 80.17, -3254.69)},
		{min = 950, max = 974, mob = "Zombie", id = "ZombieQuest", index = 1, position = CFrame.new(-5657.77, 78.96, -928.68)},
		{min = 975, max = 999, mob = "Vampire", id = "ZombieQuest", index = 2, position = CFrame.new(-6037.66, 32.18, -1340.65)},
		{min = 1000, max = 1049, mob = "Snow Trooper", id = "SnowMountainQuest", index = 1, position = CFrame.new(549.14, 427.38, -5563.69)},
		{min = 1050, max = 1099, mob = "Winter Warrior", id = "SnowMountainQuest", index = 2, position = CFrame.new(1142.74, 475.63, -5199.41)},
		{min = 1100, max = 1124, mob = "Lab Subordinate", id = "IceSideQuest", index = 1, position = CFrame.new(-5707.47, 15.95, -4513.39)},
		{min = 1125, max = 1174, mob = "Horned Warrior", id = "IceSideQuest", index = 2, position = CFrame.new(-6341.36, 15.95, -5723.16)},
		{min = 1175, max = 1199, mob = "Magma Ninja", id = "FireSideQuest", index = 1, position = CFrame.new(-5449.67, 76.65, -5808.20)},
		{min = 1200, max = 1249, mob = "Lava Pirate", id = "FireSideQuest", index = 2, position = CFrame.new(-5213.33, 49.73, -4701.45)},
		{min = 1250, max = 1274, mob = "Ship Deckhand", id = "ShipQuest1", index = 1, position = CFrame.new(1206.05859, 149.568085, 33092.4883)},
		{min = 1275, max = 1299, mob = "Ship Engineer", id = "ShipQuest1", index = 2, position = CFrame.new(1036.78174, 64.2843781, 33074.1406)},
		{min = 1300, max = 1324, mob = "Ship Steward", id = "ShipQuest2", index = 1, position = CFrame.new(1006.87549, 149.008331, 33366.9531)},
		{min = 1325, max = 1349, mob = "Ship Officer", id = "ShipQuest2", index = 2, position = CFrame.new(1182.53186, 204.897339, 33445.6094)},
		{min = 1350, max = 1374, mob = "Arctic Warrior", id = "FrostQuest", index = 1, position = CFrame.new(5966.24, 62.97, -6179.38)},
		{min = 1375, max = 1424, mob = "Snow Lurker", id = "FrostQuest", index = 2, position = CFrame.new(5407.07, 69.19, -6880.88)},
		{min = 1425, max = 1450, mob = "Sea Soldier", id = "ForgottenQuest", index = 1, position = CFrame.new(-2898.77637, 27.0079823, -9776.4082)},
		{min = 1450, max = math.huge, mob = "Water Fighter", id = "ForgottenQuest", index = 2, position = CFrame.new(-3309.07349, 325.16803, -10422.4375)}
	},
	sea3 = {
		{min = 1500, max = 1524, mob = "Pirate Millionaire", id = "PiratePortQuest", index = 1, position = CFrame.new(-246.00, 47.31, 5584.10)},
		{min = 1525, max = 1574, mob = "Pistol Billionaire", id = "PiratePortQuest", index = 2, position = CFrame.new(-187.33, 86.24, 6013.51)},
		{min = 1575, max = 1599, mob = "Dragon Crew Warrior", id = "DragonCrewQuest", index = 1, position = CFrame.new(7014.84, 196.36, -1024.29)},
		{min = 1600, max = 1624, mob = "Dragon Crew Archer", id = "DragonCrewQuest", index = 2, position = CFrame.new(6792.60, 535.42, 454.47)},
		{min = 1625, max = 1649, mob = "Hydra Enforcer", id = "VenomCrewQuest", index = 1, position = CFrame.new(4704.02, 1043.86, 679.61)},
		{min = 1650, max = 1699, mob = "Venomous Assailant", id = "VenomCrewQuest", index = 2, position = CFrame.new(4731.27, 1090.17, 1078.17)},
		{min = 1700, max = 1724, mob = "Marine Commodore", id = "MarineTreeIsland", index = 1, position = CFrame.new(2286.00, 73.13, -7159.80)},
		{min = 1725, max = 1774, mob = "Marine Rear Admiral", id = "MarineTreeIsland", index = 2, position = CFrame.new(3656.77, 160.52, -7001.59)},
		{min = 1775, max = 1824, mob = "Fishman Raider", id = "DeepForestIsland3", index = 1, position = CFrame.new(-10407.52, 331.76, -8368.51)},
		{min = 1825, max = 1849, mob = "Forest Pirate", id = "DeepForestIsland", index = 1, position = CFrame.new(-13274.47, 332.37, -7769.58)},
		{min = 1850, max = 1899, mob = "Mythological Pirate", id = "DeepForestIsland", index = 2, position = CFrame.new(-13680.60, 501.08, -6991.18)},
		{min = 1900, max = 1924, mob = "Jungle Pirate", id = "DeepForestIsland2", index = 1, position = CFrame.new(-12256.16, 331.73, -10485.83)},
		{min = 1925, max = 1974, mob = "Musketeer Pirate", id = "DeepForestIsland2", index = 2, position = CFrame.new(-13457.90, 391.54, -9859.17)},
		{min = 1975, max = 1999, mob = "Reborn Skeleton", id = "HauntedQuest1", index = 1, position = CFrame.new(-8763.72, 165.72, 6159.86)},
		{min = 2000, max = 2024, mob = "Living Zombie", id = "HauntedQuest1", index = 2, position = CFrame.new(-10144.13, 138.62, 5838.08)},
		{min = 2025, max = 2049, mob = "Demonic Soul", id = "HauntedQuest2", index = 1, position = CFrame.new(-9505.87, 172.10, 6158.99)},
		{min = 2050, max = 2074, mob = "Posessed Mummy", id = "HauntedQuest2", index = 2, position = CFrame.new(-9582.02, 6.25, 6205.47)},
		{min = 2075, max = 2099, mob = "Peanut Scout", id = "NutsIslandQuest", index = 1, position = CFrame.new(-2143.24, 47.72, -10029.99)},
		{min = 2100, max = 2124, mob = "Peanut President", id = "NutsIslandQuest", index = 2, position = CFrame.new(-1859.35, 38.10, -10422.42)},
		{min = 2125, max = 2149, mob = "Ice Cream Chef", id = "IceCreamIslandQuest", index = 1, position = CFrame.new(-872.24, 65.81, -10919.95)},
		{min = 2150, max = 2199, mob = "Ice Cream Commander", id = "IceCreamIslandQuest", index = 2, position = CFrame.new(-558.06, 112.04, -11290.77)},
		{min = 2200, max = 2224, mob = "Cookie Crafter", id = "CakeQuest1", index = 1, position = CFrame.new(-2374.13, 37.79, -12125.30)},
		{min = 2225, max = 2249, mob = "Cake Guard", id = "CakeQuest1", index = 2, position = CFrame.new(-1598.30, 43.77, -12244.58)},
		{min = 2250, max = 2274, mob = "Baking Staff", id = "CakeQuest2", index = 1, position = CFrame.new(-1887.80, 77.61, -12998.35)},
		{min = 2275, max = 2299, mob = "Head Baker", id = "CakeQuest2", index = 2, position = CFrame.new(-2216.18, 82.88, -12869.29)},
		{min = 2300, max = 2324, mob = "Cocoa Warrior", id = "ChocQuest1", index = 1, position = CFrame.new(-21.55, 80.57, -12352.38)},
		{min = 2325, max = 2349, mob = "Chocolate Bar Battler", id = "ChocQuest1", index = 2, position = CFrame.new(582.59, 77.18, -12463.16)},
		{min = 2350, max = 2374, mob = "Sweet Thief", id = "ChocQuest2", index = 1, position = CFrame.new(165.18, 76.05, -12600.83)},
		{min = 2375, max = 2399, mob = "Candy Rebel", id = "ChocQuest2", index = 2, position = CFrame.new(134.86, 77.24, -12876.54)},
		{min = 2400, max = 2449, mob = "Candy Pirate", id = "CandyQuest1", index = 1, position = CFrame.new(-1310.50, 26.01, -14562.40)},
		{min = 2450, max = 2474, mob = "Isle Outlaw", id = "TikiQuest1", index = 1, position = CFrame.new(-16303.14, 188.16, -268.92)},
		{min = 2475, max = 2524, mob = "Island Boy", id = "TikiQuest1", index = 2, position = CFrame.new(-16303.14, 188.16, -268.92)},
		{min = 2525, max = 2549, mob = "Isle Champion", id = "TikiQuest2", index = 2, position = CFrame.new(-16748.46, 94.38, 1129.71)},
		{min = 2550, max = 2599, mob = "Serpent Hunter", id = "TikiQuest3", index = 1, position = CFrame.new(-16959.27, 110.61, 1669.60)},
		{min = 2600, max = 2624, mob = "Reef Bandit", id = "SubmergedQuest1", index = 1, position = CFrame.new(11106, -2058, 9154)},
		{min = 2625, max = 2649, mob = "Coral Pirate", id = "SubmergedQuest1", index = 2, position = CFrame.new(10655, -2018, 9254)},
		{min = 2650, max = 2674, mob = "Sea Chanter", id = "SubmergedQuest2", index = 1, position = CFrame.new(10699, -1988, 9995)},
		{min = 2675, max = 2699, mob = "Ocean Prophet", id = "SubmergedQuest2", index = 2, position = CFrame.new(11110, -1950, 10128)},
		{min = 2700, max = math.huge, mob = "Grand Devotee", id = "SubmergedQuest3", index = 2, position = CFrame.new(9577, -1928, 9936)},
	}
}

local function applyCorner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = obj
	return c
end

local function applyStroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function styleArabicText(obj, size)
	obj.Font = arabicFont
	obj.TextSize = size
	obj.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	obj.TextStrokeTransparency = 1
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "M7clrHubGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
screenGui.Parent = playerGui

local function playFullIntroAnimation(onFinish)
	local introBg = Instance.new("Frame")
	introBg.Name = "IntroOverlay"
	introBg.Size = UDim2.fromScale(1, 1)
	introBg.Position = UDim2.fromScale(0, 0)
	introBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	introBg.BorderSizePixel = 0
	introBg.ZIndex = 50
	introBg.Parent = screenGui

	local topCurtain = Instance.new("Frame")
	topCurtain.Size = UDim2.new(1, 0, 0.5, 0)
	topCurtain.Position = UDim2.new(0, 0, 0, 0)
	topCurtain.BackgroundColor3 = Color3.fromRGB(14, 2, 4)
	topCurtain.BorderSizePixel = 0
	topCurtain.ZIndex = 51
	topCurtain.Parent = introBg

	local bottomCurtain = Instance.new("Frame")
	bottomCurtain.Size = UDim2.new(1, 0, 0.5, 0)
	bottomCurtain.Position = UDim2.new(0, 0, 0.5, 0)
	bottomCurtain.BackgroundColor3 = Color3.fromRGB(14, 2, 4)
	bottomCurtain.BorderSizePixel = 0
	bottomCurtain.ZIndex = 51
	bottomCurtain.Parent = introBg

	local centerRing = Instance.new("Frame")
	centerRing.Size = UDim2.fromOffset(10, 10)
	centerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	centerRing.Position = UDim2.fromScale(0.5, 0.5)
	centerRing.BackgroundColor3 = Color3.fromRGB(32, 4, 7)
	centerRing.BorderSizePixel = 0
	centerRing.ZIndex = 52
	centerRing.Parent = introBg
	applyCorner(centerRing, 999)
	local ringStroke = applyStroke(centerRing, Color3.fromRGB(235, 35, 45), 3)

	local pulseRing = Instance.new("Frame")
	pulseRing.Size = UDim2.fromOffset(10, 10)
	pulseRing.AnchorPoint = Vector2.new(0.5, 0.5)
	pulseRing.Position = UDim2.fromScale(0.5, 0.5)
	pulseRing.BackgroundTransparency = 1
	pulseRing.ZIndex = 51
	pulseRing.Parent = introBg
	applyCorner(pulseRing, 999)
	local pulseStroke = applyStroke(pulseRing, Color3.fromRGB(255, 65, 75), 2)

	local introTitle = Instance.new("TextLabel")
	introTitle.Size = UDim2.fromOffset(420, 60)
	introTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	introTitle.Position = UDim2.fromScale(0.5, 0.48)
	introTitle.BackgroundTransparency = 1
	introTitle.Text = "M7clr Hub"
	introTitle.TextColor3 = Color3.fromRGB(255, 245, 245)
	introTitle.Font = Enum.Font.GothamBlack
	introTitle.TextSize = 36
	introTitle.TextTransparency = 1
	introTitle.ZIndex = 55
	introTitle.Parent = introBg

	local introSub = Instance.new("TextLabel")
	introSub.Size = UDim2.fromOffset(380, 32)
	introSub.AnchorPoint = Vector2.new(0.5, 0.5)
	introSub.Position = UDim2.fromScale(0.5, 0.55)
	introSub.BackgroundTransparency = 1
	introSub.Text = "BLOX FRUITS EDITION"
	introSub.TextColor3 = Color3.fromRGB(235, 65, 75)
	introSub.Font = Enum.Font.GothamBold
	introSub.TextSize = 15
	introSub.TextTransparency = 1
	introSub.ZIndex = 55
	introSub.Parent = introBg

	local scanLine = Instance.new("Frame")
	scanLine.Size = UDim2.new(0, 0, 0, 3)
	scanLine.AnchorPoint = Vector2.new(0.5, 0.5)
	scanLine.Position = UDim2.fromScale(0.5, 0.515)
	scanLine.BackgroundColor3 = Color3.fromRGB(235, 35, 45)
	scanLine.BorderSizePixel = 0
	scanLine.ZIndex = 55
	scanLine.Parent = introBg

	TweenService:Create(centerRing, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(230, 230)
	}):Play()

	TweenService:Create(pulseRing, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(560, 560)
	}):Play()
	TweenService:Create(pulseStroke, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1
	}):Play()

	task.wait(0.25)
	TweenService:Create(introTitle, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0
	}):Play()
	TweenService:Create(scanLine, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(260, 3)
	}):Play()

	task.wait(0.2)
	TweenService:Create(introSub, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0
	}):Play()

	task.wait(1.1)

	TweenService:Create(introTitle, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
	TweenService:Create(introSub, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
	TweenService:Create(scanLine, TweenInfo.new(0.3), {Size = UDim2.fromOffset(0, 3)}):Play()
	TweenService:Create(centerRing, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1
	}):Play()
	TweenService:Create(ringStroke, TweenInfo.new(0.35), {Transparency = 1}):Play()

	TweenService:Create(topCurtain, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
		Position = UDim2.new(0, 0, -0.55, 0)
	}):Play()
	TweenService:Create(bottomCurtain, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
		Position = UDim2.new(0, 0, 1.05, 0)
	}):Play()
	TweenService:Create(introBg, TweenInfo.new(0.55), {BackgroundTransparency = 1}):Play()

	task.wait(0.58)
	introBg:Destroy()
	if onFinish then onFinish() end
end

local iconBtn = Instance.new("TextButton")
iconBtn.Name = "M7Icon"
iconBtn.Size = UDim2.fromOffset(64, 64)
iconBtn.Position = UDim2.new(0.03, 0, 0.25, 0)
iconBtn.BackgroundColor3 = Color3.fromRGB(185, 18, 32)
iconBtn.BorderSizePixel = 0
iconBtn.Text = "M7"
iconBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
iconBtn.Font = Enum.Font.GothamBlack
iconBtn.TextSize = 22
iconBtn.ZIndex = 10
iconBtn.AutoButtonColor = false
iconBtn.Active = true
iconBtn.Draggable = true
iconBtn.Visible = false
iconBtn.Parent = screenGui
applyCorner(iconBtn, 16)
applyStroke(iconBtn, Color3.fromRGB(255, 95, 105), 2)

local menuWidth = 460

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(menuWidth, 328)
mainFrame.Position = UDim2.new(0.5, -menuWidth / 2, 0.12, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(175, 18, 32)
mainFrame.BorderSizePixel = 0
mainFrame.ZIndex = 1
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = false
mainFrame.Parent = screenGui
applyCorner(mainFrame, 14)
applyStroke(mainFrame, Color3.fromRGB(255, 95, 105), 1.6)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 50)
topBar.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
topBar.BorderSizePixel = 0
topBar.ZIndex = 2
topBar.Parent = mainFrame
applyCorner(topBar, 14)

local topBarBottom = Instance.new("Frame")
topBarBottom.Size = UDim2.new(1, 0, 0, 12)
topBarBottom.Position = UDim2.fromOffset(0, 38)
topBarBottom.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
topBarBottom.BorderSizePixel = 0
topBarBottom.ZIndex = 2
topBarBottom.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -96, 1, 0)
titleLabel.Position = UDim2.fromOffset(48, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "M7clr Hub"
titleLabel.TextColor3 = Color3.fromRGB(255, 245, 245)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 20
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.ZIndex = 3
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(36, 34)
minBtn.Position = UDim2.new(1, -84, 0.5, -17)
minBtn.BackgroundColor3 = Color3.fromRGB(120, 12, 22)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 20
minBtn.ZIndex = 4
minBtn.AutoButtonColor = false
minBtn.Parent = topBar
applyCorner(minBtn, 8)
applyStroke(minBtn, Color3.fromRGB(255, 95, 105), 1)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(36, 34)
closeBtn.Position = UDim2.new(1, -42, 0.5, -17)
closeBtn.BackgroundColor3 = Color3.fromRGB(135, 14, 24)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15
closeBtn.ZIndex = 4
closeBtn.AutoButtonColor = false
closeBtn.Parent = topBar
applyCorner(closeBtn, 8)
applyStroke(closeBtn, Color3.fromRGB(255, 95, 105), 1)

local farmBtn = Instance.new("TextButton")
farmBtn.Size = UDim2.new(1, -28, 0, 48)
farmBtn.Position = UDim2.fromOffset(14, 58)
farmBtn.BackgroundColor3 = Color3.fromRGB(150, 15, 27)
farmBtn.BorderSizePixel = 0
farmBtn.Text = "⚔️ التلفيل: متوقف"
farmBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
farmBtn.ZIndex = 3
farmBtn.AutoButtonColor = false
farmBtn.Parent = mainFrame
styleArabicText(farmBtn, 18)
applyCorner(farmBtn, 10)
local farmStroke = applyStroke(farmBtn, Color3.fromRGB(255, 95, 105), 1.2)

local islandMenuBtn = Instance.new("TextButton")
islandMenuBtn.Size = UDim2.new(1, -28, 0, 46)
islandMenuBtn.Position = UDim2.fromOffset(14, 114)
islandMenuBtn.BackgroundColor3 = Color3.fromRGB(150, 15, 27)
islandMenuBtn.BorderSizePixel = 0
islandMenuBtn.Text = "🧭 الجزر"
islandMenuBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
islandMenuBtn.ZIndex = 3
islandMenuBtn.AutoButtonColor = false
islandMenuBtn.Parent = mainFrame
styleArabicText(islandMenuBtn, 18)
applyCorner(islandMenuBtn, 10)
local islandMenuStroke = applyStroke(islandMenuBtn, Color3.fromRGB(255, 95, 105), 1.2)

local islandSubFrame = Instance.new("Frame")
islandSubFrame.Name = "IslandSubFrame"
islandSubFrame.Size = UDim2.new(1, -28, 0, 128)
islandSubFrame.Position = UDim2.fromOffset(14, 166)
islandSubFrame.BackgroundColor3 = Color3.fromRGB(140, 14, 25)
islandSubFrame.BorderSizePixel = 0
islandSubFrame.ZIndex = 5
islandSubFrame.Visible = false
islandSubFrame.Parent = mainFrame
applyCorner(islandSubFrame, 10)
applyStroke(islandSubFrame, Color3.fromRGB(255, 95, 105), 1.2)

local islandSelectBtn = Instance.new("TextButton")
islandSelectBtn.Size = UDim2.new(1, -18, 0, 42)
islandSelectBtn.Position = UDim2.fromOffset(9, 9)
islandSelectBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
islandSelectBtn.BorderSizePixel = 0
islandSelectBtn.Text = "🏝️ " .. currentSeaIslands[selectedIslandIndex].name
islandSelectBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
islandSelectBtn.TextWrapped = true
islandSelectBtn.ZIndex = 6
islandSelectBtn.AutoButtonColor = false
islandSelectBtn.Parent = islandSubFrame
styleArabicText(islandSelectBtn, 15)
applyCorner(islandSelectBtn, 8)
applyStroke(islandSelectBtn, Color3.fromRGB(255, 95, 105), 1)

local islandGoBtn = Instance.new("TextButton")
islandGoBtn.Size = UDim2.new(1, -18, 0, 42)
islandGoBtn.Position = UDim2.fromOffset(9, 57)
islandGoBtn.BackgroundColor3 = Color3.fromRGB(115, 14, 22)
islandGoBtn.BorderSizePixel = 0
islandGoBtn.Text = "✈️ انطلاق"
islandGoBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
islandGoBtn.ZIndex = 6
islandGoBtn.AutoButtonColor = false
islandGoBtn.Parent = islandSubFrame
styleArabicText(islandGoBtn, 17)
applyCorner(islandGoBtn, 8)
applyStroke(islandGoBtn, Color3.fromRGB(255, 95, 105), 1)

local islandStatusLabel = Instance.new("TextLabel")
islandStatusLabel.Size = UDim2.new(1, -18, 0, 22)
islandStatusLabel.Position = UDim2.fromOffset(9, 102)
islandStatusLabel.BackgroundTransparency = 1
islandStatusLabel.Text = "جاهز"
islandStatusLabel.TextColor3 = Color3.fromRGB(255, 210, 215)
islandStatusLabel.ZIndex = 6
islandStatusLabel.Parent = islandSubFrame
styleArabicText(islandStatusLabel, 14)

local fruitMenuBtn = Instance.new("TextButton")
fruitMenuBtn.Size = UDim2.new(1, -28, 0, 46)
fruitMenuBtn.Position = UDim2.fromOffset(14, 170)
fruitMenuBtn.BackgroundColor3 = Color3.fromRGB(150, 15, 27)
fruitMenuBtn.BorderSizePixel = 0
fruitMenuBtn.Text = "🍎 الفواكه"
fruitMenuBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
fruitMenuBtn.ZIndex = 3
fruitMenuBtn.AutoButtonColor = false
fruitMenuBtn.Parent = mainFrame
styleArabicText(fruitMenuBtn, 18)
applyCorner(fruitMenuBtn, 10)
local fruitMenuStroke = applyStroke(fruitMenuBtn, Color3.fromRGB(255, 95, 105), 1.2)

local fruitSubFrame = Instance.new("Frame")
fruitSubFrame.Name = "FruitSubFrame"
fruitSubFrame.Size = UDim2.new(1, -28, 0, 108)
fruitSubFrame.Position = UDim2.fromOffset(14, 222)
fruitSubFrame.BackgroundColor3 = Color3.fromRGB(140, 14, 25)
fruitSubFrame.BorderSizePixel = 0
fruitSubFrame.ZIndex = 5
fruitSubFrame.Visible = false
fruitSubFrame.Parent = mainFrame
applyCorner(fruitSubFrame, 10)
applyStroke(fruitSubFrame, Color3.fromRGB(255, 95, 105), 1.2)

local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(1, -18, 0, 42)
espBtn.Position = UDim2.fromOffset(9, 9)
espBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
espBtn.BorderSizePixel = 0
espBtn.Text = "👁️ كشف الفواكه: متوقف"
espBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
espBtn.ZIndex = 6
espBtn.AutoButtonColor = false
espBtn.Parent = fruitSubFrame
styleArabicText(espBtn, 16)
applyCorner(espBtn, 8)
applyStroke(espBtn, Color3.fromRGB(255, 95, 105), 1)

local grabBtn = Instance.new("TextButton")
grabBtn.Size = UDim2.new(1, -18, 0, 42)
grabBtn.Position = UDim2.fromOffset(9, 57)
grabBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
grabBtn.BorderSizePixel = 0
grabBtn.Text = "🧲 التقاط الفواكه: متوقف"
grabBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
grabBtn.ZIndex = 6
grabBtn.AutoButtonColor = false
grabBtn.Parent = fruitSubFrame
styleArabicText(grabBtn, 16)
applyCorner(grabBtn, 8)
applyStroke(grabBtn, Color3.fromRGB(255, 95, 105), 1)

local extrasMenuBtn = Instance.new("TextButton")
extrasMenuBtn.Size = UDim2.new(1, -28, 0, 46)
extrasMenuBtn.Position = UDim2.fromOffset(14, 226)
extrasMenuBtn.BackgroundColor3 = Color3.fromRGB(150, 15, 27)
extrasMenuBtn.BorderSizePixel = 0
extrasMenuBtn.Text = "🛠️ اضافات"
extrasMenuBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
extrasMenuBtn.ZIndex = 3
extrasMenuBtn.AutoButtonColor = false
extrasMenuBtn.Parent = mainFrame
styleArabicText(extrasMenuBtn, 18)
applyCorner(extrasMenuBtn, 10)
local extrasMenuStroke = applyStroke(extrasMenuBtn, Color3.fromRGB(255, 95, 105), 1.2)

local extrasSubFrame = Instance.new("Frame")
extrasSubFrame.Name = "ExtrasSubFrame"
extrasSubFrame.Size = UDim2.new(1, -28, 0, 108)
extrasSubFrame.Position = UDim2.fromOffset(14, 278)
extrasSubFrame.BackgroundColor3 = Color3.fromRGB(140, 14, 25)
extrasSubFrame.BorderSizePixel = 0
extrasSubFrame.ZIndex = 5
extrasSubFrame.Visible = false
extrasSubFrame.Parent = mainFrame
applyCorner(extrasSubFrame, 10)
applyStroke(extrasSubFrame, Color3.fromRGB(255, 95, 105), 1.2)

local waterWalkBtn = Instance.new("TextButton")
waterWalkBtn.Size = UDim2.new(1, -18, 0, 42)
waterWalkBtn.Position = UDim2.fromOffset(9, 9)
waterWalkBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
waterWalkBtn.BorderSizePixel = 0
waterWalkBtn.Text = "🌊 المشي على الماء: متوقف"
waterWalkBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
waterWalkBtn.ZIndex = 6
waterWalkBtn.AutoButtonColor = false
waterWalkBtn.Parent = extrasSubFrame
styleArabicText(waterWalkBtn, 16)
applyCorner(waterWalkBtn, 8)
applyStroke(waterWalkBtn, Color3.fromRGB(255, 95, 105), 1)

local highJumpBtn = Instance.new("TextButton")
highJumpBtn.Size = UDim2.new(0.5, -13, 0, 42)
highJumpBtn.Position = UDim2.fromOffset(9, 57)
highJumpBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
highJumpBtn.BorderSizePixel = 0
highJumpBtn.Text = "🦘 قفزة: متوقف"
highJumpBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
highJumpBtn.ZIndex = 6
highJumpBtn.AutoButtonColor = false
highJumpBtn.Parent = extrasSubFrame
styleArabicText(highJumpBtn, 16)
applyCorner(highJumpBtn, 8)
applyStroke(highJumpBtn, Color3.fromRGB(255, 95, 105), 1)

-- Conditional Stats Bar (Visible ONLY when Auto Farm is active)
local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -28, 0, 44)
statsLabel.Position = UDim2.fromOffset(14, 282)
statsLabel.BackgroundColor3 = Color3.fromRGB(135, 14, 24)
statsLabel.BorderSizePixel = 0
statsLabel.Text = "💀 القتلى: 0"
statsLabel.TextColor3 = Color3.fromRGB(255, 245, 245)
statsLabel.ZIndex = 3
statsLabel.Visible = false
statsLabel.Parent = mainFrame
styleArabicText(statsLabel, 17)
applyCorner(statsLabel, 10)
applyStroke(statsLabel, Color3.fromRGB(255, 95, 105), 1.2)

-- Conditional Fruit Notice Bar (Visible ONLY when Fruit ESP is active)
local fruitNoticeLabel = Instance.new("TextLabel")
fruitNoticeLabel.Size = UDim2.new(1, -28, 0, 42)
fruitNoticeLabel.Position = UDim2.fromOffset(14, 332)
fruitNoticeLabel.BackgroundColor3 = Color3.fromRGB(135, 14, 24)
fruitNoticeLabel.BorderSizePixel = 0
fruitNoticeLabel.Text = "🍇 لا توجد فاكهة"
fruitNoticeLabel.TextColor3 = Color3.fromRGB(255, 210, 215)
fruitNoticeLabel.ZIndex = 3
fruitNoticeLabel.Visible = false
fruitNoticeLabel.Parent = mainFrame
styleArabicText(fruitNoticeLabel, 16)
applyCorner(fruitNoticeLabel, 9)
local fruitNoticeStroke = applyStroke(fruitNoticeLabel, Color3.fromRGB(255, 95, 105), 1)

local function refreshStatsText()
	if farmRunning then
		statsLabel.Text = "💀 القتلى: " .. tostring(killCount)
	end
end

local function refreshMenuLayout()
	islandSubFrame.Visible = islandMenuOpen
	fruitSubFrame.Visible = fruitMenuOpen
	extrasSubFrame.Visible = extrasMenuOpen

	islandMenuBtn.BackgroundColor3 = islandMenuOpen and Color3.fromRGB(205, 24, 38) or Color3.fromRGB(150, 15, 27)
	islandMenuStroke.Color = islandMenuOpen and Color3.fromRGB(255, 130, 140) or Color3.fromRGB(255, 95, 105)

	fruitMenuBtn.BackgroundColor3 = fruitMenuOpen and Color3.fromRGB(205, 24, 38) or Color3.fromRGB(150, 15, 27)
	fruitMenuStroke.Color = fruitMenuOpen and Color3.fromRGB(255, 130, 140) or Color3.fromRGB(255, 95, 105)

	extrasMenuBtn.BackgroundColor3 = extrasMenuOpen and Color3.fromRGB(205, 24, 38) or Color3.fromRGB(150, 15, 27)
	extrasMenuStroke.Color = extrasMenuOpen and Color3.fromRGB(255, 130, 140) or Color3.fromRGB(255, 95, 105)

	local currentY = 166
	if islandMenuOpen then
		islandSubFrame.Position = UDim2.fromOffset(14, currentY)
		currentY += 136
	end

	fruitMenuBtn.Position = UDim2.fromOffset(14, currentY)
	currentY += 52

	if fruitMenuOpen then
		fruitSubFrame.Position = UDim2.fromOffset(14, currentY)
		currentY += 116
	end

	extrasMenuBtn.Position = UDim2.fromOffset(14, currentY)
	currentY += 52

	if extrasMenuOpen then
		extrasSubFrame.Position = UDim2.fromOffset(14, currentY)
		currentY += 116
	end

	local showStats = farmRunning
	statsLabel.Visible = showStats
	if showStats then
		refreshStatsText()
		statsLabel.Position = UDim2.fromOffset(14, currentY)
		currentY += 50
	end

	fruitNoticeLabel.Visible = fruitEspEnabled
	if fruitEspEnabled then
		fruitNoticeLabel.Position = UDim2.fromOffset(14, currentY)
		currentY += 48
	end

	mainFrame.Size = UDim2.fromOffset(menuWidth, currentY + 8)
end

local busoActivatedForCurrentLife = false
local function activateBusoOnce()
	if busoActivatedForCurrentLife then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then return end

	busoActivatedForCurrentLife = true
	pcall(function()
		if comm then
			comm:InvokeServer("Buso")
		end
	end)

	task.delay(0.15, function()
		if farmRunning and player.Character and not player.Character:FindFirstChild("HasBuso") then
			pcall(function()
				if VirtualInputManager then
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.J, false, game)
					task.wait(0.03)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.J, false, game)
				end
			end)
		end
	end)
end

player.CharacterAdded:Connect(function()
	busoActivatedForCurrentLife = false
	if farmRunning then
		task.wait(0.5)
		activateBusoOnce()
	end
end)

local trackedMobs = {}
local function watchEnemyKills(mob)
	if not mob:IsA("Model") or trackedMobs[mob] then return end
	local hum = mob:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	trackedMobs[mob] = true

	local conn
	conn = hum.Died:Connect(function()
		if farmRunning and screenGui.Parent then
			killCount += 1
			refreshStatsText()
		end
		trackedMobs[mob] = nil
		if conn then conn:Disconnect() end
	end)
end

for _, m in ipairs(enemies:GetChildren()) do
	watchEnemyKills(m)
end
local enemyAddedConn = enemies.ChildAdded:Connect(function(m)
	task.defer(function()
		watchEnemyKills(m)
	end)
end)

local cachedChests = {}
local lastChestScan = -math.huge

local function isChestPartActive(obj)
	if not obj or not obj:IsA("BasePart") or not obj.Parent then return false end
	if obj.Transparency >= 0.98 then return false end
	local parentModel = obj.Parent
	if parentModel and parentModel:IsA("Model") then
		if obj:GetAttribute("Enabled") == false or parentModel:GetAttribute("Enabled") == false then
			return false
		end
	end
	return true
end

local function isValidChestPart(obj)
	if not isChestPartActive(obj) then return false end
	local n = obj.Name:lower()
	local pn = obj.Parent.Name:lower()
	if n:find("chest") or pn:find("chest") then
		return true
	end
	if obj:FindFirstChildWhichIsA("TouchTransmitter") and (n:find("gold") or n:find("silver") or n:find("diamond") or n:find("coin") or n:find("beli")) then
		return true
	end
	return false
end

local function refreshChestCache()
	local list = {}
	local collection = workspace:FindFirstChild("ChestModels") or workspace:FindFirstChild("Chests")
	if collection then
		for _, desc in ipairs(collection:GetDescendants()) do
			if desc:IsA("BasePart") and isChestPartActive(desc) then
				table.insert(list, desc)
			end
		end
	end

	if #list == 0 then
		for _, desc in ipairs(workspace:GetDescendants()) do
			if isValidChestPart(desc) then
				table.insert(list, desc)
			end
		end
	end
	cachedChests = list
	lastChestScan = os.clock()
end

local function getNearestChestPart(fromPos, blacklist, forceScan)
	if forceScan or os.clock() - lastChestScan >= 1.0 or #cachedChests == 0 then
		refreshChestCache()
	end

	local bestPart, bestDist = nil, math.huge
	for _, part in ipairs(cachedChests) do
		if isChestPartActive(part) and not blacklist[part] then
			local d = (part.Position - fromPos).Magnitude
			if d < bestDist then
				bestDist = d
				bestPart = part
			end
		end
	end

	if not bestPart and not forceScan then
		refreshChestCache()
		for _, part in ipairs(cachedChests) do
			if isChestPartActive(part) and not blacklist[part] then
				local d = (part.Position - fromPos).Magnitude
				if d < bestDist then
					bestDist = d
					bestPart = part
				end
			end
		end
	end

	return bestPart
end

local styles = {
	["combat"] = true, ["dark step"] = true, ["black leg"] = true,
	["electric"] = true, ["water kung fu"] = true, ["dragon breath"] = true,
	["superhuman"] = true, ["death step"] = true, ["sharkman karate"] = true,
	["electric claw"] = true, ["dragon talon"] = true, ["godhuman"] = true,
	["sanguine art"] = true,
}

local function isMelee(tool)
	if not tool or not tool:IsA("Tool") then return false end
	if styles[tool.Name:lower()] then return true end
	local category = tostring(tool:GetAttribute("WeaponType") or tool.ToolTip or ""):lower()
	return category == "melee" or category == "fighting style"
end

local function equipMelee()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	if isMelee(character:FindFirstChildOfClass("Tool")) then return end

	local bag = player:FindFirstChildOfClass("Backpack")
	if not bag then return end
	local choice
	for _, tool in ipairs(bag:GetChildren()) do
		if isMelee(tool) then
			choice = tool
			if tool.Name:lower() == "combat" then break end
		end
	end
	if choice then humanoid:EquipTool(choice) end
end

local function characterRoot()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 then return root end
end

local lastAttackTick = 0
local function attackMob(mob)
	local now = os.clock()
	if now - lastAttackTick < 0.08 then return end

	local root = characterRoot()
	local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
	if not root or not mob or not tool or not isMelee(tool) then return end
	if not registerAttack or not registerHit then return end

	lastAttackTick = now
	local hits, primary, closest = {}, nil, math.huge
	for _, enemy in ipairs(enemies:GetChildren()) do
		if enemy:IsA("Model") and enemy.Name == mob.Name then
			local humanoid = enemy:FindFirstChildOfClass("Humanoid")
			local targetRoot = enemy:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and targetRoot then
				local distance = (targetRoot.Position - root.Position).Magnitude
				if distance <= farmRange then
					if distance < closest then
						closest = distance
						primary = enemy:FindFirstChild("Head") or targetRoot
					end
					local hitPart = enemy:FindFirstChild("HumanoidRootPart") or enemy:FindFirstChild("Head")
					if hitPart then
						hits[#hits + 1] = {enemy, hitPart}
					end
				end
			end
		end
	end
	if primary and #hits > 0 then
		pcall(function()
			registerAttack:FireServer(0)
			registerHit:FireServer(primary, hits)
		end)
	end
end

local function getLevel()
	local data = player:FindFirstChild("Data")
	local value = data and data:FindFirstChild("Level")
	return value and value.Value or 1
end

local function getCurrentQuest()
	if not sea or not quests[sea] then return nil end
	local currentLevel = getLevel()
	for _, quest in ipairs(quests[sea]) do
		if currentLevel >= quest.min and currentLevel <= quest.max then
			return quest
		end
	end
end

local function questShown()
	local main = playerGui:FindFirstChild("Main")
	local frame = main and (main:FindFirstChild("Quest") or main:FindFirstChild("Quest", true))
	if not frame or not frame:IsA("GuiObject") or not frame.Visible then return false end
	local parent = frame.Parent
	while parent and parent ~= main do
		if parent:IsA("GuiObject") and not parent.Visible then return false end
		parent = parent.Parent
	end
	return true
end

local questMissingSince
local lastQuestAttempt = -math.huge
local function ensureQuest(quest)
	if not comm or not quest then return end
	if questShown() then
		questMissingSince = nil
		return
	end

	local now = os.clock()
	if not questMissingSince then
		questMissingSince = now
		return
	end
	if now - questMissingSince < 2 or now - lastQuestAttempt < 5 then return end

	lastQuestAttempt = now
	pcall(function()
		comm:InvokeServer("StartQuest", quest.id, quest.index)
	end)
end

local function findMob(name)
	local root = characterRoot()
	if not root then return end
	local closest, target, prefix = math.huge, nil, name .. " ["
	for _, mob in ipairs(enemies:GetChildren()) do
		if mob.Name == name or mob.Name:sub(1, #prefix) == prefix then
			local humanoid = mob:FindFirstChildOfClass("Humanoid")
			local part = mob:FindFirstChild("HumanoidRootPart")
			if humanoid and part and humanoid.Health > 0 then
				local distance = (part.Position - root.Position).Magnitude
				if distance < closest then
					closest, target = distance, mob
				end
			end
		end
	end
	return target
end

local waterPlatform = Instance.new("Part")
waterPlatform.Name = "M7clrWaterWalkPart"
waterPlatform.Size = Vector3.new(12, 1, 12)
waterPlatform.Anchored = true
waterPlatform.Transparency = 1
waterPlatform.CanCollide = false
waterPlatform.Parent = workspace

local activeGoalPosition = nil
local heartbeatMoveConn = RunService.Heartbeat:Connect(function(dt)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then
		waterPlatform.CanCollide = false
		return
	end

	if highJumpEnabled then
		hum.UseJumpPower = true
		hum.JumpPower = boostedJumpPower
	elseif hum.JumpPower == boostedJumpPower then
		hum.JumpPower = normalJumpPower
	end

	local isMovingFlight = islandMoveRunning or farmRunning or chestFarmRunning or fruitGrabMoving
	if waterWalkEnabled and not isMovingFlight then
		waterPlatform.CanCollide = true
		waterPlatform.Position = Vector3.new(root.Position.X, -1.6, root.Position.Z)
	else
		waterPlatform.CanCollide = false
	end

	if islandMoveRunning and targetIslandPos then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end

		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero

		local currentPos = root.Position
		local delta = targetIslandPos - currentPos
		local dist = delta.Magnitude

		if dist <= 5 then
			root.CFrame = CFrame.new(targetIslandPos)
			islandMoveRunning = false
			targetIslandPos = nil
			islandGoBtn.Text = "✈️ انطلاق"
			islandGoBtn.BackgroundColor3 = Color3.fromRGB(115, 14, 22)
			islandStatusLabel.Text = "تم الوصول"
			return
		end

		local step = math.min(dist, 150 * dt)
		local nextPos = currentPos + delta.Unit * step
		root.CFrame = CFrame.new(nextPos)
		return
	end

	local goal = activeFruitGoal or (chestFarmRunning and activeChestGoal) or (farmRunning and activeGoalPosition) or nil
	local moveSpeed = activeFruitGoal and fruitMoveSpeed or farmSpeed
	if not goal then
		return
	end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero

	local currentPos = root.Position
	local delta = goal - currentPos
	local dist = delta.Magnitude
	if dist <= 3 then
		root.CFrame = CFrame.lookAt(goal, goal + Vector3.new(0, -1, 0))
		return
	end

	local step = math.min(dist, moveSpeed * dt)
	local nextPos = currentPos + delta.Unit * step
	root.CFrame = CFrame.new(nextPos)
end)

local function clearFruitVisuals(v)
	local tag = v:FindFirstChild("M7clrFruitESP")
	if tag then tag:Destroy() end
	local hl = v:FindFirstChild("M7clrFruitHighlight")
	if hl then hl:Destroy() end
end

local function updateFruitEspTag(v, targetPart, myRoot)
	local b = v:FindFirstChild("M7clrFruitESP")
	if not b then
		b = Instance.new("BillboardGui")
		b.Name = "M7clrFruitESP"
		b.AlwaysOnTop = true
		b.MaxDistance = math.huge
		b.Size = UDim2.new(0, 260, 0, 75)
		b.StudsOffset = Vector3.new(0, 4.5, 0)
		b.Parent = v

		local l = Instance.new("TextLabel")
		l.Name = "FruitNameLabel"
		l.Size = UDim2.new(1, 0, 1, 0)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.TextScaled = true
		l.TextColor3 = Color3.fromRGB(255, 235, 40)
		l.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		l.TextStrokeTransparency = 0
		l.Parent = b
	end

	local l = b:FindFirstChild("FruitNameLabel")
	if l then
		if targetPart and myRoot then
			local distMeters = math.floor((targetPart.Position - myRoot.Position).Magnitude)
			l.Text = "🍎 " .. v.Name .. " [" .. tostring(distMeters) .. "m]"
		else
			l.Text = "🍎 " .. v.Name
		end
	end

	local h = v:FindFirstChild("M7clrFruitHighlight")
	if not h then
		h = Instance.new("Highlight")
		h.Name = "M7clrFruitHighlight"
		h.FillColor = Color3.fromRGB(255, 110, 0)
		h.OutlineColor = Color3.fromRGB(255, 240, 60)
		h.FillTransparency = 0.35
		h.OutlineTransparency = 0
		h.Parent = v
	end
end

local function stopAllAutoModesExcept(keep)
	if keep ~= "farm" then
		farmRunning = false
		activeGoalPosition = nil
		farmBtn.Text = "⚔️ التلفيل: متوقف"
		farmBtn.BackgroundColor3 = Color3.fromRGB(150, 15, 27)
		farmStroke.Color = Color3.fromRGB(255, 95, 105)
	end
	chestFarmRunning = false
	activeChestGoal = nil
	if keep ~= "island" then
		islandMoveRunning = false
		targetIslandPos = nil
		islandGoBtn.Text = "✈️ انطلاق"
		islandGoBtn.BackgroundColor3 = Color3.fromRGB(115, 14, 22)
	end
end

minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	mainFrame.Visible = not isMinimized
	iconBtn.Visible = isMinimized
end)

iconBtn.MouseButton1Click:Connect(function()
	isMinimized = false
	mainFrame.Visible = true
	iconBtn.Visible = false
end)

closeBtn.MouseButton1Click:Connect(function()
	stopAllAutoModesExcept(nil)
	fruitGrabMoving = false
	activeFruitGoal = nil
	waterWalkEnabled = false
	highJumpEnabled = false
	waterPlatform:Destroy()
	fruitEspEnabled = false
	autoGrabEnabled = false
	for _, v in ipairs(workspace:GetChildren()) do
		clearFruitVisuals(v)
	end
	if heartbeatMoveConn then heartbeatMoveConn:Disconnect() end
	if enemyAddedConn then enemyAddedConn:Disconnect() end
	screenGui:Destroy()
end)

farmBtn.MouseButton1Click:Connect(function()
	farmRunning = not farmRunning
	if farmRunning then
		stopAllAutoModesExcept("farm")
		farmBtn.Text = "⚔️ التلفيل: شغال"
		farmBtn.BackgroundColor3 = Color3.fromRGB(205, 24, 38)
		farmStroke.Color = Color3.fromRGB(255, 130, 140)
		busoActivatedForCurrentLife = false
		activateBusoOnce()
	else
		activeGoalPosition = nil
		farmSpeed = 150
		farmBtn.Text = "⚔️ التلفيل: متوقف"
		farmBtn.BackgroundColor3 = Color3.fromRGB(150, 15, 27)
		farmStroke.Color = Color3.fromRGB(255, 95, 105)
	end
	refreshMenuLayout()
end)

islandMenuBtn.MouseButton1Click:Connect(function()
	islandMenuOpen = not islandMenuOpen
	refreshMenuLayout()
end)

islandSelectBtn.MouseButton1Click:Connect(function()
	selectedIslandIndex += 1
	if selectedIslandIndex > #currentSeaIslands then
		selectedIslandIndex = 1
	end
	islandSelectBtn.Text = "🏝️ " .. currentSeaIslands[selectedIslandIndex].name
end)

islandGoBtn.MouseButton1Click:Connect(function()
	if islandMoveRunning then
		stopAllAutoModesExcept(nil)
		islandStatusLabel.Text = "متوقف"
		refreshMenuLayout()
		return
	end

	local chosen = currentSeaIslands[selectedIslandIndex]
	if not chosen then return end

	stopAllAutoModesExcept("island")
	targetIslandPos = chosen.pos
	islandMoveRunning = true
	islandGoBtn.Text = "⏹️ ايقاف"
	islandGoBtn.BackgroundColor3 = Color3.fromRGB(165, 20, 30)
	islandStatusLabel.Text = chosen.name
	refreshMenuLayout()
end)

fruitMenuBtn.MouseButton1Click:Connect(function()
	fruitMenuOpen = not fruitMenuOpen
	refreshMenuLayout()
end)

extrasMenuBtn.MouseButton1Click:Connect(function()
	extrasMenuOpen = not extrasMenuOpen
	refreshMenuLayout()
end)

waterWalkBtn.MouseButton1Click:Connect(function()
	waterWalkEnabled = not waterWalkEnabled
	waterWalkBtn.Text = waterWalkEnabled and "🌊 المشي على الماء: شغال" or "🌊 المشي على الماء: متوقف"
	waterWalkBtn.BackgroundColor3 = waterWalkEnabled and Color3.fromRGB(205, 24, 38) or Color3.fromRGB(165, 18, 30)
end)

highJumpBtn.MouseButton1Click:Connect(function()
	highJumpEnabled = not highJumpEnabled
	highJumpBtn.Text = highJumpEnabled and "🦘 قفزة: شغال" or "🦘 قفزة: متوقف"
	highJumpBtn.BackgroundColor3 = highJumpEnabled and Color3.fromRGB(205, 24, 38) or Color3.fromRGB(165, 18, 30)
end)

espBtn.MouseButton1Click:Connect(function()
	fruitEspEnabled = not fruitEspEnabled
	if fruitEspEnabled then
		espBtn.Text = "👁️ كشف الفواكه: شغال"
		espBtn.BackgroundColor3 = Color3.fromRGB(205, 24, 38)
	else
		espBtn.Text = "👁️ كشف الفواكه: متوقف"
		espBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
		for _, v in ipairs(workspace:GetChildren()) do
			clearFruitVisuals(v)
		end
	end
	refreshMenuLayout()
end)

grabBtn.MouseButton1Click:Connect(function()
	autoGrabEnabled = not autoGrabEnabled
	if autoGrabEnabled then
		grabBtn.Text = "🧲 التقاط الفواكه: شغال"
		grabBtn.BackgroundColor3 = Color3.fromRGB(205, 24, 38)
	else
		grabBtn.Text = "🧲 التقاط الفواكه: متوقف"
		grabBtn.BackgroundColor3 = Color3.fromRGB(165, 18, 30)
		fruitGrabMoving = false
		activeFruitGoal = nil
	end
end)

task.spawn(function()
	while screenGui.Parent do
		task.wait(0.08)
		if farmRunning and not islandMoveRunning and not chestFarmRunning and not fruitGrabMoving then
			pcall(function()
				activateBusoOnce()
				local root = characterRoot()
				local quest = getCurrentQuest()
				if root and quest then
					equipMelee()
					ensureQuest(quest)
					local mob = findMob(quest.mob)
					if mob then
						local targetRoot = mob:FindFirstChild("HumanoidRootPart")
						local targetHum = mob:FindFirstChildOfClass("Humanoid")
						if targetRoot and targetHum and targetHum.Health > 0 then
							activeGoalPosition = targetRoot.Position + farmOffset
							if (targetRoot.Position - root.Position).Magnitude <= farmRange then
								farmSpeed = 1000
								attackMob(mob)
							else
								farmSpeed = 150
							end
						end
					else
						farmSpeed = 150
						activeGoalPosition = quest.position.Position + farmOffset
					end
				else
					farmSpeed = 150
					activeGoalPosition = nil
				end
			end)
		else
			activeGoalPosition = nil
		end
	end
end)

local collectedChestBlacklist = {}
local currentLockedChest = nil
task.spawn(function()
	while screenGui.Parent do
		task.wait(0.06)
		if chestFarmRunning and not islandMoveRunning and not fruitGrabMoving then
			pcall(function()
				local root = characterRoot()
				if not root then
					currentLockedChest = nil
					activeChestGoal = nil
					return
				end

				if not isChestPartActive(currentLockedChest) or collectedChestBlacklist[currentLockedChest] then
					currentLockedChest = getNearestChestPart(root.Position, collectedChestBlacklist, false)
				end

				if currentLockedChest then
					activeChestGoal = currentLockedChest.Position
					local dist = (currentLockedChest.Position - root.Position).Magnitude
					if dist <= 5.5 then
						pcall(function()
							if firetouchinterest then
								firetouchinterest(root, currentLockedChest, 0)
								firetouchinterest(root, currentLockedChest, 1)
							end
						end)
						collectedChestBlacklist[currentLockedChest] = true
						chestCount += 1
						refreshStatsText()
						currentLockedChest = getNearestChestPart(root.Position, collectedChestBlacklist, false)
						activeChestGoal = currentLockedChest and currentLockedChest.Position or nil
					end
				else
					activeChestGoal = nil
				end
			end)
		else
			currentLockedChest = nil
			activeChestGoal = nil
		end
	end
end)

local lastAlertSignature = ""
task.spawn(function()
	while screenGui.Parent and task.wait(0.35) do
		local foundNames = {}
		local nearestFruitPart = nil
		local nearestDist = math.huge
		local myRoot = characterRoot()

		for _, v in ipairs(workspace:GetChildren()) do
			if v:IsA("Tool") and (v.Name:find("Fruit") or v:FindFirstChild("Handle")) then
				table.insert(foundNames, v.Name)
				local targetPart = v:FindFirstChild("Handle") or v:FindFirstChildWhichIsA("BasePart")

				if fruitEspEnabled then
					updateFruitEspTag(v, targetPart, myRoot)
				else
					clearFruitVisuals(v)
				end

				if targetPart and myRoot then
					local d = (targetPart.Position - myRoot.Position).Magnitude
					if d < nearestDist then
						nearestDist = d
						nearestFruitPart = targetPart
					end
				end
			end
		end

		if fruitEspEnabled then
			local signature = table.concat(foundNames, "|")
			if #foundNames > 0 then
				fruitNoticeLabel.Text = "🍇 (" .. tostring(#foundNames) .. "): " .. table.concat(foundNames, ", ")
				if signature ~= lastAlertSignature then
					lastAlertSignature = signature
					fruitNoticeLabel.BackgroundColor3 = Color3.fromRGB(95, 12, 20)
					fruitNoticeStroke.Color = Color3.fromRGB(255, 75, 85)
				end
			else
				lastAlertSignature = ""
				fruitNoticeLabel.Text = "🍇 لا توجد فاكهة"
				fruitNoticeLabel.BackgroundColor3 = Color3.fromRGB(135, 14, 24)
				fruitNoticeStroke.Color = Color3.fromRGB(255, 95, 105)
			end
		end

		if autoGrabEnabled and not islandMoveRunning and nearestFruitPart and myRoot then
			fruitGrabMoving = true
			activeFruitGoal = nearestFruitPart.Position + Vector3.new(0, 2, 0)
			if (nearestFruitPart.Position - myRoot.Position).Magnitude <= 5 then
				myRoot.CFrame = CFrame.new(nearestFruitPart.Position + Vector3.new(0, 1.5, 0))
				task.wait(0.25)
				fruitGrabMoving = false
				activeFruitGoal = nil
			end
		else
			fruitGrabMoving = false
			activeFruitGoal = nil
		end
	end
end)

refreshMenuLayout()

task.spawn(function()
	playFullIntroAnimation(function()
		if screenGui.Parent then
			mainFrame.Visible = true
		end
	end)
end)
