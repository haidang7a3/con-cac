--[[
    Script: haidang Hub - Blox Fruits
    Tác giả: AnhCode (theo yêu cầu của haidang)
    Tính năng: Auto Farm Level, Mastery, Bone, Cake Prince, Dough King, Raid, Race V4, ESP, Auto Dungeon, Auto Fishing, Auto Claim, Auto Bounty...
    Lưu ý: Chỉ sử dụng với executor hỗ trợ getgc, getconstants, hookfunction (Solara, Wave, Arceus X, AWP, v.v.)
--]]

-- Kiểm tra executor
if not (getgc and getconstants and hookfunction) then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Error",
        Text = "Executor không hỗ trợ! Cần getgc, getconstants, hookfunction.",
        Duration = 10
    })
    return
end

-- Tải thư viện UI redzlib
local redzlib = loadstring(game:HttpGet("https://raw.githubusercontent.com/redz9999/RedzLibV5/main/Source.lua"))()

-- Khởi tạo GUI
local Window = redzlib:MakeWindow({
    Title = "haidang Hub",
    Hub = { Text = "haidang Hub Premium" },
    Key = { KeySystem = false }
})

-- Tabs
local MainTab = Window:Tab("Auto Farm", "14477284625")
local MasteryTab = Window:Tab("Mastery & Misc", "11446859498")
local RaidRaceTab = Window:Tab("Raid & Race V4", "10734941354")
local ESPTab = Window:Tab("ESP & Visuals", "10747372167")
local TeleportTab = Window:Tab("Teleport", "10734910680")
local SettingsTab = Window:Tab("Settings", "10709770317")

-- Sections
local AutoFarmSec = MainTab:Section("Auto Farm Level", "Left")
local MasterySec = MasteryTab:Section("Auto Mastery", "Left")
local MiscSec = MasteryTab:Section("Auto Misc", "Right")
local RaidSec = RaidRaceTab:Section("Auto Raid", "Left")
local RaceSec = RaidRaceTab:Section("Race V4", "Right")
local ESPMainSec = ESPTab:Section("ESP Toggles", "Left")
local TeleportSec = TeleportTab:Section("Teleport Islands", "Left")
local SettingsSec = SettingsTab:Section("General Settings", "Left")

-- Biến toàn cục
_G.SelectWeapon = "Melee"
_G.FastAttackDelay = 0
_G.KillPercent = 25
_G.TweenSpeed = 350
_G.BypassTP = true
_G.AutoHaki = true

-- Hàm hỗ trợ
function AutoHaki()
    if not _G.AutoHaki then return end
    local player = game.Players.LocalPlayer
    if player.Character and not player.Character:FindFirstChild("HasBuso") then
        local remote = game:GetService("ReplicatedStorage").Remotes.CommF_
        if remote then remote:InvokeServer("Buso") end
    end
end

function EquipWeapon(toolName)
    local player = game.Players.LocalPlayer
    local char = player.Character
    local backpack = player.Backpack
    if char:FindFirstChild(toolName) then return end
    local tool = backpack:FindFirstChild(toolName) or char:FindFirstChild(toolName)
    if tool and tool:IsA("Tool") then
        char.Humanoid:EquipTool(tool)
    end
end

function TP1(cf)
    local plr = game.Players.LocalPlayer
    if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
    plr.Character.HumanoidRootPart.CFrame = cf
end

local function isAlive(mob)
    return mob and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0
end

-- Auto Farm Level (sử dụng CheckQuest có sẵn trong script cũ, nhưng viết gọn)
local QuestData = {
    -- World 1
    [1] = {Mon="Bandit", NameQuest="BanditQuest1", Lvl=1, CFrameQuest = CFrame.new(1059.37195, 15.4495068, 1550.4231), CFrameMon = CFrame.new(1045.9626, 27.0025, 1560.8203)},
    [10] = {Mon="Monkey", NameQuest="JungleQuest", Lvl=1, CFrameQuest = CFrame.new(-1598.0891, 35.5501, 153.3778), CFrameMon = CFrame.new(-1448.5181, 67.8530, 11.4658)},
    [15] = {Mon="Gorilla", NameQuest="JungleQuest", Lvl=2, CFrameQuest = CFrame.new(-1598.0891, 35.5501, 153.3778), CFrameMon = CFrame.new(-1129.8837, 40.4635, -525.4237)},
    [30] = {Mon="Pirate", NameQuest="BuggyQuest1", Lvl=1, CFrameQuest = CFrame.new(-1141.0748, 4.1000, 3831.5498), CFrameMon = CFrame.new(-1103.5134, 13.7521, 3896.0911)},
    [40] = {Mon="Brute", NameQuest="BuggyQuest1", Lvl=2, CFrameQuest = CFrame.new(-1141.0748, 4.1000, 3831.5498), CFrameMon = CFrame.new(-1140.0837, 14.8099, 4322.9214)},
    [60] = {Mon="Desert Bandit", NameQuest="DesertQuest", Lvl=1, CFrameQuest = CFrame.new(894.4886, 5.1400, 4392.4336), CFrameMon = CFrame.new(924.7998, 6.4487, 4481.5859)},
    [75] = {Mon="Desert Officer", NameQuest="DesertQuest", Lvl=2, CFrameQuest = CFrame.new(894.4886, 5.1400, 4392.4336), CFrameMon = CFrame.new(1608.2822, 8.6142, 4371.0073)},
    [90] = {Mon="Snow Bandit", NameQuest="SnowQuest", Lvl=1, CFrameQuest = CFrame.new(1389.7445, 88.1519, -1298.9079), CFrameMon = CFrame.new(1354.3479, 87.2728, -1393.9465)},
    [100] = {Mon="Snowman", NameQuest="SnowQuest", Lvl=2, CFrameQuest = CFrame.new(1389.7445, 88.1519, -1298.9079), CFrameMon = CFrame.new(1201.6412, 144.5796, -1550.0670)},
    [120] = {Mon="Chief Petty Officer", NameQuest="MarineQuest2", Lvl=1, CFrameQuest = CFrame.new(-5039.5864, 27.3500, 4324.6802), CFrameMon = CFrame.new(-4881.2310, 22.6520, 4273.7524)},
    [150] = {Mon="Sky Bandit", NameQuest="SkyQuest", Lvl=1, CFrameQuest = CFrame.new(-4839.5303, 716.3686, -2619.4417), CFrameMon = CFrame.new(-4953.2070, 295.7442, -2899.2290)},
    [175] = {Mon="Dark Master", NameQuest="SkyQuest", Lvl=2, CFrameQuest = CFrame.new(-4839.5303, 716.3686, -2619.4417), CFrameMon = CFrame.new(-5259.8447, 391.3977, -2229.0354)},
    [190] = {Mon="Prisoner", NameQuest="PrisonerQuest", Lvl=1, CFrameQuest = CFrame.new(5308.9312, 1.6552, 475.1205), CFrameMon = CFrame.new(5098.9736, -0.3204, 474.2373)},
    [210] = {Mon="Dangerous Prisoner", NameQuest="PrisonerQuest", Lvl=2, CFrameQuest = CFrame.new(5308.9312, 1.6552, 475.1205), CFrameMon = CFrame.new(5654.5635, 15.6334, 866.2992)},
    [250] = {Mon="Toga Warrior", NameQuest="ColosseumQuest", Lvl=1, CFrameQuest = CFrame.new(-1580.0466, 6.3500, -2986.4753), CFrameMon = CFrame.new(-1820.2148, 51.6839, -2740.6650)},
    [275] = {Mon="Gladiator", NameQuest="ColosseumQuest", Lvl=2, CFrameQuest = CFrame.new(-1580.0466, 6.3500, -2986.4753), CFrameMon = CFrame.new(-1292.8381, 56.3809, -3339.0315)},
    [300] = {Mon="Military Soldier", NameQuest="MagmaQuest", Lvl=1, CFrameQuest = CFrame.new(-5313.3701, 10.9500, 8515.2939), CFrameMon = CFrame.new(-5411.1646, 11.0816, 8454.2930)},
    [325] = {Mon="Military Spy", NameQuest="MagmaQuest", Lvl=2, CFrameQuest = CFrame.new(-5313.3701, 10.9500, 8515.2939), CFrameMon = CFrame.new(-5802.8682, 86.2624, 8828.8594)},
    [375] = {Mon="Fishman Warrior", NameQuest="FishmanQuest", Lvl=1, CFrameQuest = CFrame.new(61122.6523, 18.4974, 1569.3998), CFrameMon = CFrame.new(60878.3008, 18.4828, 1543.7574)},
    [400] = {Mon="Fishman Commando", NameQuest="FishmanQuest", Lvl=2, CFrameQuest = CFrame.new(61122.6523, 18.4974, 1569.3998), CFrameMon = CFrame.new(61922.6328, 18.4828, 1493.9343)},
    [450] = {Mon="God's Guard", NameQuest="SkyExp1Quest", Lvl=1, CFrameQuest = CFrame.new(-4721.8887, 843.8747, -1949.9664), CFrameMon = CFrame.new(-4710.0430, 845.2770, -1927.3080)},
    [475] = {Mon="Shanda", NameQuest="SkyExp1Quest", Lvl=2, CFrameQuest = CFrame.new(-7859.0981, 5544.1904, -381.4762), CFrameMon = CFrame.new(-7678.4897, 5566.4038, -497.2156)},
    [525] = {Mon="Royal Squad", NameQuest="SkyExp2Quest", Lvl=1, CFrameQuest = CFrame.new(-7906.8159, 5634.6626, -1411.9919), CFrameMon = CFrame.new(-7624.2524, 5658.1333, -1467.3542)},
    [550] = {Mon="Royal Soldier", NameQuest="SkyExp2Quest", Lvl=2, CFrameQuest = CFrame.new(-7906.8159, 5634.6626, -1411.9919), CFrameMon = CFrame.new(-7836.7534, 5645.6641, -1790.6237)},
    [625] = {Mon="Galley Pirate", NameQuest="FountainQuest", Lvl=1, CFrameQuest = CFrame.new(5259.8198, 37.3500, 4050.0293), CFrameMon = CFrame.new(5551.0220, 78.9014, 3930.4128)},
    [650] = {Mon="Galley Captain", NameQuest="FountainQuest", Lvl=2, CFrameQuest = CFrame.new(5259.8198, 37.3500, 4050.0293), CFrameMon = CFrame.new(5441.9517, 42.5021, 4950.0938)},
    -- World 2
    [700] = {Mon="Raider", NameQuest="Area1Quest", Lvl=1, CFrameQuest = CFrame.new(-429.5435, 71.7700, 1836.1819), CFrameMon = CFrame.new(-728.3267, 52.7793, 2345.7705)},
    [725] = {Mon="Mercenary", NameQuest="Area1Quest", Lvl=2, CFrameQuest = CFrame.new(-429.5435, 71.7700, 1836.1819), CFrameMon = CFrame.new(-1004.3244, 80.1589, 1424.6194)},
    [775] = {Mon="Swan Pirate", NameQuest="Area2Quest", Lvl=1, CFrameQuest = CFrame.new(638.4381, 71.7700, 918.2829), CFrameMon = CFrame.new(1068.6643, 137.6143, 1322.1061)},
    [800] = {Mon="Factory Staff", NameQuest="Area2Quest", Lvl=2, CFrameQuest = CFrame.new(632.6986, 73.1056, 918.6663), CFrameMon = CFrame.new(73.0787, 81.8634, -27.4707)},
    [875] = {Mon="Marine Lieutenant", NameQuest="MarineQuest3", Lvl=1, CFrameQuest = CFrame.new(-2440.7964, 71.7141, -3216.0681), CFrameMon = CFrame.new(-2821.3723, 75.8973, -3070.0891)},
    [900] = {Mon="Marine Captain", NameQuest="MarineQuest3", Lvl=2, CFrameQuest = CFrame.new(-2440.7964, 71.7141, -3216.0681), CFrameMon = CFrame.new(-1861.2311, 80.1766, -3254.6975)},
    [950] = {Mon="Zombie", NameQuest="ZombieQuest", Lvl=1, CFrameQuest = CFrame.new(-5497.0615, 47.5923, -795.2371), CFrameMon = CFrame.new(-5657.7769, 78.9697, -928.6870)},
    [975] = {Mon="Vampire", NameQuest="ZombieQuest", Lvl=2, CFrameQuest = CFrame.new(-5497.0615, 47.5923, -795.2371), CFrameMon = CFrame.new(-6037.6680, 32.1846, -1340.6598)},
    [1000] = {Mon="Snow Trooper", NameQuest="SnowMountainQuest", Lvl=1, CFrameQuest = CFrame.new(609.8588, 400.1199, -5372.2593), CFrameMon = CFrame.new(549.1473, 427.3871, -5563.6987)},
    [1050] = {Mon="Winter Warrior", NameQuest="SnowMountainQuest", Lvl=2, CFrameQuest = CFrame.new(609.8588, 400.1199, -5372.2593), CFrameMon = CFrame.new(1142.7451, 475.6398, -5199.4165)},
    [1100] = {Mon="Lab Subordinate", NameQuest="IceSideQuest", Lvl=1, CFrameQuest = CFrame.new(-6064.0689, 15.2423, -4902.9785), CFrameMon = CFrame.new(-5707.4717, 15.9517, -4513.3921)},
    [1125] = {Mon="Horned Warrior", NameQuest="IceSideQuest", Lvl=2, CFrameQuest = CFrame.new(-6064.0689, 15.2423, -4902.9785), CFrameMon = CFrame.new(-6341.3667, 15.9518, -5723.1621)},
    [1175] = {Mon="Magma Ninja", NameQuest="FireSideQuest", Lvl=1, CFrameQuest = CFrame.new(-5428.0317, 15.0623, -5299.4346), CFrameMon = CFrame.new(-5449.6729, 76.6587, -5808.2007)},
    [1200] = {Mon="Lava Pirate", NameQuest="FireSideQuest", Lvl=2, CFrameQuest = CFrame.new(-5428.0317, 15.0623, -5299.4346), CFrameMon = CFrame.new(-5213.3315, 49.7379, -4701.4512)},
    [1250] = {Mon="Ship Deckhand", NameQuest="ShipQuest1", Lvl=1, CFrameQuest = CFrame.new(1037.8013, 125.0922, 32911.6016), CFrameMon = CFrame.new(1212.0111, 150.7921, 33059.2461)},
    [1275] = {Mon="Ship Engineer", NameQuest="ShipQuest1", Lvl=2, CFrameQuest = CFrame.new(1037.8013, 125.0922, 32911.6016), CFrameMon = CFrame.new(919.4786, 43.5440, 32779.9688)},
    [1300] = {Mon="Ship Steward", NameQuest="ShipQuest2", Lvl=1, CFrameQuest = CFrame.new(968.8096, 125.0922, 33244.1250), CFrameMon = CFrame.new(919.4385, 129.5560, 33436.0352)},
    [1325] = {Mon="Ship Officer", NameQuest="ShipQuest2", Lvl=2, CFrameQuest = CFrame.new(968.8096, 125.0922, 33244.1250), CFrameMon = CFrame.new(1036.0179, 181.4390, 33315.7266)},
    [1350] = {Mon="Arctic Warrior", NameQuest="FrostQuest", Lvl=1, CFrameQuest = CFrame.new(5667.6582, 26.7998, -6486.0898), CFrameMon = CFrame.new(5966.2461, 62.9700, -6179.3828)},
    [1375] = {Mon="Snow Lurker", NameQuest="FrostQuest", Lvl=2, CFrameQuest = CFrame.new(5667.6582, 26.7998, -6486.0898), CFrameMon = CFrame.new(5407.0737, 69.1944, -6880.8804)},
    [1425] = {Mon="Sea Soldier", NameQuest="ForgottenQuest", Lvl=1, CFrameQuest = CFrame.new(-3054.4446, 235.5443, -10142.8193), CFrameMon = CFrame.new(-3028.2236, 64.6745, -9775.4268)},
    [1450] = {Mon="Water Fighter", NameQuest="ForgottenQuest", Lvl=2, CFrameQuest = CFrame.new(-3054.4446, 235.5443, -10142.8193), CFrameMon = CFrame.new(-3352.9014, 285.0156, -10534.8418)},
    -- World 3
    [1500] = {Mon="Pirate Millionaire", NameQuest="PiratePortQuest", Lvl=1, CFrameQuest = CFrame.new(-450.1046, 107.6815, 5950.7261), CFrameMon = CFrame.new(-245.9964, 47.3062, 5584.1006)},
    [1525] = {Mon="Pistol Billionaire", NameQuest="PiratePortQuest", Lvl=2, CFrameQuest = CFrame.new(-450.1046, 107.6815, 5950.7261), CFrameMon = CFrame.new(-54.8110, 83.7699, 5947.8408)},
    [1575] = {Mon="Dragon Crew Warrior", NameQuest="DragonCrewQuest", Lvl=1, CFrameQuest = CFrame.new(6750.4932, 127.4492, -711.0309), CFrameMon = CFrame.new(6709.7637, 52.3443, -1139.0297)},
    [1600] = {Mon="Dragon Crew Archer", NameQuest="DragonCrewQuest", Lvl=2, CFrameQuest = CFrame.new(6750.4932, 127.4492, -711.0309), CFrameMon = CFrame.new(6668.7617, 481.3769, 329.1221)},
    [1625] = {Mon="Hydra Enforcer", NameQuest="VenomCrewQuest", Lvl=1, CFrameQuest = CFrame.new(5206.4019, 1004.1050, 748.3505), CFrameMon = CFrame.new(4547.1152, 1003.1022, 334.1948)},
    [1650] = {Mon="Venomous Assailant", NameQuest="VenomCrewQuest", Lvl=2, CFrameQuest = CFrame.new(5206.4019, 1004.1050, 748.3505), CFrameMon = CFrame.new(4674.9268, 1134.8265, 996.3088)},
    [1700] = {Mon="Marine Commodore", NameQuest="MarineTreeIsland", Lvl=1, CFrameQuest = CFrame.new(2481.0923, 74.2705, -6779.6406), CFrameMon = CFrame.new(2577.2539, 75.6100, -7739.8721)},
    [1725] = {Mon="Marine Rear Admiral", NameQuest="MarineTreeIsland", Lvl=2, CFrameQuest = CFrame.new(2481.0923, 74.2705, -6779.6406), CFrameMon = CFrame.new(3761.8101, 123.9120, -6823.5220)},
    [1775] = {Mon="Fishman Raider", NameQuest="DeepForestIsland3", Lvl=1, CFrameQuest = CFrame.new(-10581.6563, 330.8730, -8761.1865), CFrameMon = CFrame.new(-10407.5264, 331.7626, -8368.5166)},
    [1800] = {Mon="Fishman Captain", NameQuest="DeepForestIsland3", Lvl=2, CFrameQuest = CFrame.new(-10581.6563, 330.8730, -8761.1865), CFrameMon = CFrame.new(-10994.7012, 352.3814, -9002.1104)},
    [1825] = {Mon="Forest Pirate", NameQuest="DeepForestIsland", Lvl=1, CFrameQuest = CFrame.new(-13234.04, 331.4885, -7625.4014), CFrameMon = CFrame.new(-13274.4785, 332.3781, -7769.5806)},
    [1850] = {Mon="Mythological Pirate", NameQuest="DeepForestIsland", Lvl=2, CFrameQuest = CFrame.new(-13234.04, 331.4885, -7625.4014), CFrameMon = CFrame.new(-13680.6074, 501.0815, -6991.1895)},
    [1900] = {Mon="Jungle Pirate", NameQuest="DeepForestIsland2", Lvl=1, CFrameQuest = CFrame.new(-12680.3818, 389.9710, -9902.0195), CFrameMon = CFrame.new(-12256.1602, 331.7383, -10485.8369)},
    [1925] = {Mon="Musketeer Pirate", NameQuest="DeepForestIsland2", Lvl=2, CFrameQuest = CFrame.new(-12680.3818, 389.9710, -9902.0195), CFrameMon = CFrame.new(-13457.9043, 391.5457, -9859.1777)},
    [1975] = {Mon="Reborn Skeleton", NameQuest="HauntedQuest1", Lvl=1, CFrameQuest = CFrame.new(-9479.2168, 141.2151, 5566.0928), CFrameMon = CFrame.new(-8763.7236, 165.7230, 6159.8618)},
    [2000] = {Mon="Living Zombie", NameQuest="HauntedQuest1", Lvl=2, CFrameQuest = CFrame.new(-9479.2168, 141.2151, 5566.0928), CFrameMon = CFrame.new(-10144.1318, 138.6267, 5838.0889)},
    [2025] = {Mon="Demonic Soul", NameQuest="HauntedQuest2", Lvl=1, CFrameQuest = CFrame.new(-9516.9932, 172.0172, 6078.4653), CFrameMon = CFrame.new(-9505.8721, 172.1048, 6158.9932)},
    [2050] = {Mon="Posessed Mummy", NameQuest="HauntedQuest2", Lvl=2, CFrameQuest = CFrame.new(-9516.9932, 172.0172, 6078.4653), CFrameMon = CFrame.new(-9582.0225, 6.2515, 6205.4785)},
    [2075] = {Mon="Peanut Scout", NameQuest="NutsIslandQuest", Lvl=1, CFrameQuest = CFrame.new(-2104.3909, 38.1042, -10194.2188), CFrameMon = CFrame.new(-2143.2419, 47.7220, -10029.9951)},
    [2100] = {Mon="Peanut President", NameQuest="NutsIslandQuest", Lvl=2, CFrameQuest = CFrame.new(-2104.3909, 38.1042, -10194.2188), CFrameMon = CFrame.new(-1859.3540, 38.1032, -10422.4297)},
    [2125] = {Mon="Ice Cream Chef", NameQuest="IceCreamIslandQuest", Lvl=1, CFrameQuest = CFrame.new(-820.6483, 65.8195, -10965.7959), CFrameMon = CFrame.new(-872.2466, 65.8196, -10919.9570)},
    [2150] = {Mon="Ice Cream Commander", NameQuest="IceCreamIslandQuest", Lvl=2, CFrameQuest = CFrame.new(-820.6483, 65.8195, -10965.7959), CFrameMon = CFrame.new(-558.0610, 112.0490, -11290.7744)},
    [2200] = {Mon="Cookie Crafter", NameQuest="CakeQuest1", Lvl=1, CFrameQuest = CFrame.new(-2021.3201, 37.7982, -12028.7295), CFrameMon = CFrame.new(-2374.1367, 37.7983, -12125.3086)},
    [2225] = {Mon="Cake Guard", NameQuest="CakeQuest1", Lvl=2, CFrameQuest = CFrame.new(-2021.3201, 37.7982, -12028.7295), CFrameMon = CFrame.new(-1598.3070, 43.7732, -12244.5811)},
    [2250] = {Mon="Baking Staff", NameQuest="CakeQuest2", Lvl=1, CFrameQuest = CFrame.new(-1927.9160, 37.7981, -12842.5391), CFrameMon = CFrame.new(-1887.8099, 77.6185, -12998.3506)},
    [2275] = {Mon="Head Baker", NameQuest="CakeQuest2", Lvl=2, CFrameQuest = CFrame.new(-1927.9160, 37.7981, -12842.5391), CFrameMon = CFrame.new(-2216.1882, 82.8845, -12869.2939)},
    [2300] = {Mon="Cocoa Warrior", NameQuest="ChocQuest1", Lvl=1, CFrameQuest = CFrame.new(233.2284, 29.8760, -12201.2334), CFrameMon = CFrame.new(-21.5533, 80.5750, -12352.3877)},
    [2325] = {Mon="Chocolate Bar Battler", NameQuest="ChocQuest1", Lvl=2, CFrameQuest = CFrame.new(233.2284, 29.8760, -12201.2334), CFrameMon = CFrame.new(582.5906, 77.1881, -12463.1621)},
    [2350] = {Mon="Sweet Thief", NameQuest="ChocQuest2", Lvl=1, CFrameQuest = CFrame.new(150.5066, 30.6937, -12774.5029), CFrameMon = CFrame.new(165.1885, 76.0589, -12600.8369)},
    [2375] = {Mon="Candy Rebel", NameQuest="ChocQuest2", Lvl=2, CFrameQuest = CFrame.new(150.5066, 30.6937, -12774.5029), CFrameMon = CFrame.new(134.8656, 77.2477, -12876.5479)},
    [2400] = {Mon="Candy Pirate", NameQuest="CandyQuest1", Lvl=1, CFrameQuest = CFrame.new(-1150.0400, 20.3789, -14446.3349), CFrameMon = CFrame.new(-1310.5004, 26.0165, -14562.4043)},
    [2425] = {Mon="Snow Demon", NameQuest="CandyQuest1", Lvl=2, CFrameQuest = CFrame.new(-1150.0400, 20.3789, -14446.3349), CFrameMon = CFrame.new(-880.2006, 71.2478, -14538.6094)},
    [2450] = {Mon="Isle Outlaw", NameQuest="TikiQuest1", Lvl=1, CFrameQuest = CFrame.new(-16547.7480, 61.1353, -173.4136), CFrameMon = CFrame.new(-16442.8145, 116.1390, -264.4638)},
    [2475] = {Mon="Island Boy", NameQuest="TikiQuest1", Lvl=2, CFrameQuest = CFrame.new(-16547.7480, 61.1353, -173.4136), CFrameMon = CFrame.new(-16901.2617, 84.0676, -192.8891)},
    [2525] = {Mon="Isle Champion", NameQuest="TikiQuest2", Lvl=2, CFrameQuest = CFrame.new(-16539.0781, 55.6863, 1051.5739), CFrameMon = CFrame.new(-16641.6797, 235.7825, 1031.2829)},
    [2550] = {Mon="Serpent Hunter", NameQuest="TikiQuest3", Lvl=1, CFrameQuest = CFrame.new(-16665.1914, 104.5964, 1579.6943), CFrameMon = CFrame.new(-16521.0625, 106.0929, 1488.7847)},
    [2575] = {Mon="Skull Slayer", NameQuest="TikiQuest3", Lvl=2, CFrameQuest = CFrame.new(-16665.1914, 104.5964, 1579.6943), CFrameMon = CFrame.new(-16855.0430, 122.4573, 1478.1531)},
}

function GetQuestData(level)
    local found = nil
    for minLvl, data in pairs(QuestData) do
        if level >= minLvl then
            found = data
        else
            break
        end
    end
    return found
end

_G.AutoFarm = false
_G.AutoMastery = false
_G.AutoBone = false
_G.AutoCakePrince = false
_G.AutoDoughKing = false
_G.AutoFactory = false
_G.AutoBartilo = false
_G.AutoThirdSea = false
_G.AutoElite = false
_G.AutoRaid = false
_G.AutoRaceV4 = false
_G.AutoDungeon = false
_G.AutoFishing = false
_G.AutoClaim = false
_G.AutoBounty = false

-- Auto Farm Level
task.spawn(function()
    while wait() do
        if not _G.AutoFarm then continue end
        pcall(function()
            local level = game.Players.LocalPlayer.Data.Level.Value
            local quest = GetQuestData(level)
            if not quest then return end
            
            local questGui = game.Players.LocalPlayer.PlayerGui.Main.Quest
            if questGui.Visible == false or not string.find(questGui.Container.QuestTitle.Title.Text, quest.Mon) then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AbandonQuest")
                TP1(quest.CFrameQuest)
                if (quest.CFrameQuest.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 20 then
                    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("StartQuest", quest.NameQuest, quest.Lvl)
                end
            else
                local enemies = workspace.Enemies:GetChildren()
                local target = nil
                for _, v in pairs(enemies) do
                    if v.Name == quest.Mon and isAlive(v) then
                        target = v
                        break
                    end
                end
                if target then
                    repeat
                        AutoHaki()
                        EquipWeapon(_G.SelectWeapon)
                        TP1(target.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                        target.HumanoidRootPart.Size = Vector3.new(60,60,60)
                        target.HumanoidRootPart.CanCollide = false
                        game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                        wait(_G.FastAttackDelay)
                    until not _G.AutoFarm or not target.Parent or not isAlive(target)
                else
                    TP1(quest.CFrameMon)
                end
            end
        end)
    end
end)

-- Auto Mastery (tương tự nhưng không cần quest)
_G.AutoMastery = false
task.spawn(function()
    while wait() do
        if not _G.AutoMastery then continue end
        pcall(function()
            local level = game.Players.LocalPlayer.Data.Level.Value
            local quest = GetQuestData(level)
            if not quest then return end
            for _, v in pairs(workspace.Enemies:GetChildren()) do
                if v.Name == quest.Mon and isAlive(v) then
                    repeat
                        AutoHaki()
                        EquipWeapon(_G.SelectWeapon)
                        TP1(v.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                        v.HumanoidRootPart.Size = Vector3.new(60,60,60)
                        v.HumanoidRootPart.CanCollide = false
                        game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                        wait(_G.FastAttackDelay)
                    until not _G.AutoMastery or not v.Parent or not isAlive(v)
                end
            end
        end)
    end
end)

-- Auto Bone (World 3)
_G.AutoBone = false
task.spawn(function()
    while wait() do
        if not _G.AutoBone or game.PlaceId ~= 7449423635 then continue end
        pcall(function()
            local boneCF = CFrame.new(-9508.5673828125, 142.1398468017578, 5737.3603515625)
            TP1(boneCF)
            local mobs = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"}
            for _, name in pairs(mobs) do
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if v.Name == name and isAlive(v) then
                        repeat
                            AutoHaki()
                            EquipWeapon(_G.SelectWeapon)
                            TP1(v.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                            v.HumanoidRootPart.Size = Vector3.new(60,60,60)
                            v.HumanoidRootPart.CanCollide = false
                            game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                            wait(_G.FastAttackDelay)
                        until not _G.AutoBone or not v.Parent or not isAlive(v)
                    end
                end
            end
        end)
    end
end)

-- Auto Cake Prince (Dough King tương tự, có thể thêm)
_G.AutoCakePrince = false
task.spawn(function()
    while wait() do
        if not _G.AutoCakePrince or game.PlaceId ~= 7449423635 then continue end
        pcall(function()
            local prince = workspace.Enemies:FindFirstChild("Cake Prince")
            if prince and isAlive(prince) then
                repeat
                    AutoHaki()
                    EquipWeapon(_G.SelectWeapon)
                    TP1(prince.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                    prince.HumanoidRootPart.Size = Vector3.new(80,80,80)
                    prince.HumanoidRootPart.CanCollide = false
                    game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                    wait(_G.FastAttackDelay)
                until not _G.AutoCakePrince or not prince.Parent or not isAlive(prince)
            else
                TP1(CFrame.new(-2130.8071, 69.9563, -12327.8398))
            end
        end)
    end
end)

-- Auto Factory (World 2)
_G.AutoFactory = false
task.spawn(function()
    while wait() do
        if not _G.AutoFactory or game.PlaceId ~= 4442272183 then continue end
        pcall(function()
            local core = workspace.Enemies:FindFirstChild("Core")
            if core and isAlive(core) then
                repeat
                    AutoHaki()
                    EquipWeapon(_G.SelectWeapon)
                    TP1(core.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                    core.HumanoidRootPart.Size = Vector3.new(60,60,60)
                    core.HumanoidRootPart.CanCollide = false
                    game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                    wait(_G.FastAttackDelay)
                until not _G.AutoFactory or not core.Parent or not isAlive(core)
            else
                TP1(CFrame.new(448.4676, 199.3568, -441.3893))
            end
        end)
    end
end)

-- Auto Bartilo (World 2)
_G.AutoBartilo = false
task.spawn(function()
    while wait() do
        if not _G.AutoBartilo or game.PlaceId ~= 4442272183 then continue end
        pcall(function()
            local progress = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("BartiloQuestProgress","Bartilo")
            if progress == 0 then
                -- Làm nhiệm vụ 50 Swan Pirate
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if v.Name == "Swan Pirate" and isAlive(v) then
                        repeat
                            AutoHaki()
                            EquipWeapon(_G.SelectWeapon)
                            TP1(v.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                            v.HumanoidRootPart.Size = Vector3.new(60,60,60)
                            v.HumanoidRootPart.CanCollide = false
                            game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                            wait(_G.FastAttackDelay)
                        until not _G.AutoBartilo or not v.Parent or not isAlive(v)
                    end
                end
                TP1(CFrame.new(932.6245, 156.1061, 1180.2747))
            elseif progress == 1 then
                -- Đánh Jeremy
                local jeremy = workspace.Enemies:FindFirstChild("Jeremy")
                if jeremy and isAlive(jeremy) then
                    repeat
                        AutoHaki()
                        EquipWeapon(_G.SelectWeapon)
                        TP1(jeremy.HumanoidRootPart.CFrame * CFrame.new(0, 30, 0))
                        jeremy.HumanoidRootPart.Size = Vector3.new(80,80,80)
                        jeremy.HumanoidRootPart.CanCollide = false
                        game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 672))
                        wait(_G.FastAttackDelay)
                    until not _G.AutoBartilo or not jeremy.Parent or not isAlive(jeremy)
                else
                    TP1(CFrame.new(2099.8816, 448.9310, 648.9974))
                end
            elseif progress == 2 then
                -- Hoàn thành chuỗi đi bộ
                local steps = {
                    CFrame.new(-1850.4933, 13.17896, 1750.8969),
                    CFrame.new(-1858.8730, 19.37775, 1712.0181),
                    CFrame.new(-1803.9432, 16.57892, 1750.8969),
                    CFrame.new(-1858.5584, 16.86043, 1724.7954),
                    CFrame.new(-1869.5422, 15.98785, 1681.0066),
                    CFrame.new(-1800.0979, 16.49780, 1684.5237),
                    CFrame.new(-1819.2634, 14.79517, 1717.9063),
                    CFrame.new(-1813.5184, 14.86047, 1724.7954)
                }
                for _, cf in ipairs(steps) do
                    TP1(cf)
                    wait(1)
                end
            end
        end)
    end
end)

-- Auto Third Sea
_G.AutoThirdSea = false
task.spawn(function()
    while wait() do
        if not _G.AutoThirdSea or game.PlaceId ~= 4442272183 or game.Players.LocalPlayer.Data.Level.Value < 1500 then continue end
        pcall(function()
            if game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("ZQuestProgress", "General") == 0 then
                TP1(CFrame.new(-1926.3221, 12.81985, 1738.3092))
                wait(1.5)
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("ZQuestProgress","Begin")
                wait(1.8)
                local rip_indra = workspace.Enemies:FindFirstChild("rip_indra")
                if rip_indra and isAlive(rip_indra) then
                    repeat
                        AutoHaki()
                        EquipWeapon(_G.SelectWeapon)
                        TP1(rip_indra.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                        rip_indra.HumanoidRootPart.Size = Vector3.new(80,80,80)
                        rip_indra.HumanoidRootPart.CanCollide = false
                        game:GetService("VirtualUser"):Button1Down(Vector2.new(1280,672))
                        wait(_G.FastAttackDelay)
                    until not _G.AutoThirdSea or not rip_indra.Parent or not isAlive(rip_indra)
                end
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("TravelZou")
            end
        end)
    end
end)

-- Auto Elite Hunter (World 3)
_G.AutoElite = false
task.spawn(function()
    while wait() do
        if not _G.AutoElite or game.PlaceId ~= 7449423635 then continue end
        pcall(function()
            local quest = game.Players.LocalPlayer.PlayerGui.Main.Quest
            if quest.Visible then
                local title = quest.Container.QuestTitle.Title.Text
                local eliteName = nil
                if string.find(title, "Diablo") then eliteName = "Diablo"
                elseif string.find(title, "Deandre") then eliteName = "Deandre"
                elseif string.find(title, "Urban") then eliteName = "Urban"
                end
                if eliteName then
                    local elite = workspace.Enemies:FindFirstChild(eliteName)
                    if elite and isAlive(elite) then
                        repeat
                            AutoHaki()
                            EquipWeapon(_G.SelectWeapon)
                            TP1(elite.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                            elite.HumanoidRootPart.Size = Vector3.new(80,80,80)
                            elite.HumanoidRootPart.CanCollide = false
                            game:GetService("VirtualUser"):Button1Down(Vector2.new(1280,672))
                            wait(_G.FastAttackDelay)
                        until not _G.AutoElite or not elite.Parent or not isAlive(elite)
                    else
                        TP1(CFrame.new(-5420, 314, -2828)) -- NPC Elite Hunter
                    end
                end
            else
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EliteHunter")
            end
        end)
    end
end)

-- Auto Raid (Flame, Ice, etc.)
_G.AutoRaid = false
_G.SelectedRaidChip = "Flame"
task.spawn(function()
    while wait() do
        if not _G.AutoRaid then continue end
        pcall(function()
            local timer = game.Players.LocalPlayer.PlayerGui.Main.Timer
            if timer.Visible == false then
                if not workspace._WorldOrigin.Locations:FindFirstChild("Island 1") and (game.Players.LocalPlayer.Backpack:FindFirstChild("Special Microchip") or game.Players.LocalPlayer.Character:FindFirstChild("Special Microchip")) then
                    if game.PlaceId == 4442272183 then -- World 2
                        TP1(CFrame.new(-6438.7354, 250.6454, -4501.5068))
                        fireclickdetector(workspace.Map.CircleIsland.RaidSummon2.Button.Main.ClickDetector)
                    elseif game.PlaceId == 7449423635 then -- World 3
                        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-5075.5093, 314.5155, -3150.0225))
                        TP1(CFrame.new(-5017.4087, 314.8441, -2823.0127))
                        fireclickdetector(workspace.Map["Boat Castle"].RaidSummon2.Button.Main.ClickDetector)
                    end
                end
            else
                -- Auto attack enemies trong raid
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if isAlive(v) then
                        repeat
                            AutoHaki()
                            EquipWeapon(_G.SelectWeapon)
                            TP1(v.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                            v.HumanoidRootPart.Size = Vector3.new(60,60,60)
                            v.HumanoidRootPart.CanCollide = false
                            game:GetService("VirtualUser"):Button1Down(Vector2.new(1280,672))
                            wait(_G.FastAttackDelay)
                        until not _G.AutoRaid or not v.Parent or not isAlive(v)
                    end
                end
                -- Di chuyển đến đảo tiếp theo
                local nextIsland = nil
                for i = 5,1,-1 do
                    local island = workspace._WorldOrigin.Locations:FindFirstChild("Island " .. i)
                    if island then
                        nextIsland = island
                        break
                    end
                end
                if nextIsland then
                    TP1(nextIsland.CFrame * CFrame.new(0,60,0))
                end
            end
        end)
    end
end)

-- Auto Race V4 (Trial)
_G.AutoRaceV4 = false
task.spawn(function()
    while wait() do
        if not _G.AutoRaceV4 then continue end
        pcall(function()
            -- Tự động vào temple of time
            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(28286.3555, 14895.3018, 102.6247))
            TP1(CFrame.new(28286.3555, 14895.3018, 102.6247))
            wait(1)
            -- Tự động chọn trial theo race
            local race = game.Players.LocalPlayer.Data.Race.Value
            local trialCF = nil
            if race == "Human" then trialCF = CFrame.new(29221.8223, 14890.9756, -205.9911)
            elseif race == "Skypiea" then trialCF = CFrame.new(28960.1582, 14919.6240, 235.0395)
            elseif race == "Fishman" then trialCF = CFrame.new(28231.1758, 14890.9756, -211.6417)
            elseif race == "Cyborg" then trialCF = CFrame.new(28502.6816, 14895.9756, -423.7279)
            elseif race == "Ghoul" then trialCF = CFrame.new(28674.2441, 14890.6768, 445.4311)
            elseif race == "Mink" then trialCF = CFrame.new(29012.3418, 14890.9756, -380.1493)
            end
            if trialCF then
                TP1(trialCF)
                wait(2)
                -- Kích hoạt trial (giả sử cần nhấn Y)
                game:GetService("VirtualInputManager"):SendKeyEvent(true, "Y", false, game)
                wait(0.2)
                game:GetService("VirtualInputManager"):SendKeyEvent(false, "Y", false, game)
            end
        end)
    end
end)

-- Auto Dungeon (Sea 4, tọa độ giả định)
_G.AutoDungeon = false
task.spawn(function()
    while wait() do
        if not _G.AutoDungeon then continue end
        pcall(function()
            local dungeonGate = workspace.Map:FindFirstChild("DungeonGate")
            if dungeonGate then
                TP1(dungeonGate.CFrame)
                fireclickdetector(dungeonGate.ClickDetector)
                wait(2)
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if v.Name:find("Dungeon") and isAlive(v) then
                        repeat
                            AutoHaki()
                            EquipWeapon(_G.SelectWeapon)
                            TP1(v.HumanoidRootPart.CFrame * CFrame.new(0,30,0))
                            v.HumanoidRootPart.Size = Vector3.new(60,60,60)
                            v.HumanoidRootPart.CanCollide = false
                            game:GetService("VirtualUser"):Button1Down(Vector2.new(1280,672))
                            wait(_G.FastAttackDelay)
                        until not _G.AutoDungeon or not v.Parent or not isAlive(v)
                    end
                end
            end
        end)
    end
end)

-- Auto Fishing (giả định)
_G.AutoFishing = false
task.spawn(function()
    while wait() do
        if not _G.AutoFishing then continue end
        pcall(function()
            local fishingSpot = workspace.Map:FindFirstChild("FishingSpot")
            if fishingSpot then
                TP1(fishingSpot.CFrame)
                wait(1)
                local remote = game:GetService("ReplicatedStorage").Remotes:FindFirstChild("StartFishing")
                if remote then remote:InvokeServer() end
            end
        end)
    end
end)

-- Auto Claim (daily, event)
_G.AutoClaim = false
task.spawn(function()
    while wait(3600) do
        if not _G.AutoClaim then continue end
        pcall(function()
            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("DailyReward")
            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("EventReward")
        end)
    end
end)

-- Auto Bounty (PvP)
_G.AutoBounty = false
task.spawn(function()
    while wait() do
        if not _G.AutoBounty then continue end
        pcall(function()
            for _, v in pairs(game.Players:GetPlayers()) do
                if v ~= game.Players.LocalPlayer and v.Character and isAlive(v.Character) then
                    repeat
                        AutoHaki()
                        EquipWeapon(_G.SelectWeapon)
                        TP1(v.Character.HumanoidRootPart.CFrame * CFrame.new(0,10,0))
                        game:GetService("VirtualUser"):Button1Down(Vector2.new(1280,672))
                        wait(_G.FastAttackDelay)
                    until not _G.AutoBounty or not v.Character or not isAlive(v.Character)
                end
            end
        end)
    end
end)

-- GUI Elements
AutoFarmSec:Toggle("Auto Farm Level", false, function(v) _G.AutoFarm = v end)
AutoFarmSec:Toggle("Auto Farm Mastery", false, function(v) _G.AutoMastery = v end)
AutoFarmSec:Toggle("Auto Farm Bone", false, function(v) _G.AutoBone = v end)
AutoFarmSec:Toggle("Auto Cake Prince", false, function(v) _G.AutoCakePrince = v end)
AutoFarmSec:Toggle("Auto Factory", false, function(v) _G.AutoFactory = v end)
AutoFarmSec:Toggle("Auto Bartilo", false, function(v) _G.AutoBartilo = v end)
AutoFarmSec:Toggle("Auto Third Sea", false, function(v) _G.AutoThirdSea = v end)
AutoFarmSec:Toggle("Auto Elite Hunter", false, function(v) _G.AutoElite = v end)
AutoFarmSec:Toggle("Auto Raid", false, function(v) _G.AutoRaid = v end)
AutoFarmSec:Toggle("Auto Race V4", false, function(v) _G.AutoRaceV4 = v end)
AutoFarmSec:Toggle("Auto Dungeon", false, function(v) _G.AutoDungeon = v end)
AutoFarmSec:Toggle("Auto Fishing", false, function(v) _G.AutoFishing = v end)
AutoFarmSec:Toggle("Auto Claim Rewards", false, function(v) _G.AutoClaim = v end)
AutoFarmSec:Toggle("Auto Bounty (PvP)", false, function(v) _G.AutoBounty = v end)

AutoFarmSec:Dropdown("Select Weapon", {"Melee","Sword","Gun","Blox Fruit"}, function(v) _G.SelectWeapon = v end)
AutoFarmSec:Slider("Attack Delay (s)", 1, 0, 1, 0, function(v) _G.FastAttackDelay = v end)
AutoFarmSec:Slider("Kill Percent", 1, 1, 100, 25, function(v) _G.KillPercent = v end)

-- ESP Toggles
local function createESP(color, obj)
    -- Đơn giản: highlight
    local highlight = Instance.new("Highlight")
    highlight.FillColor = color
    highlight.OutlineColor = Color3.new(1,1,1)
    highlight.Parent = obj
    return highlight
end

ESPMainSec:Toggle("ESP Player", false, function(v)
    _G.ESPPlayer = v
    while _G.ESPPlayer do
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= game.Players.LocalPlayer and p.Character then
                if not p.Character:FindFirstChild("Highlight") then
                    createESP(Color3.new(1,0,0), p.Character)
                end
            end
        end
        wait(0.5)
    end
    for _, p in pairs(game.Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("Highlight") then
            p.Character.Highlight:Destroy()
        end
    end
end)

ESPMainSec:Toggle("ESP Chest", false, function(v)
    _G.ChestESP = v
    while _G.ChestESP do
        for _, chest in pairs(game:GetService("CollectionService"):GetTagged("_ChestTagged")) do
            if not chest:FindFirstChild("Highlight") then
                createESP(Color3.new(1,1,0), chest)
            end
        end
        wait(0.5)
    end
    for _, chest in pairs(game:GetService("CollectionService"):GetTagged("_ChestTagged")) do
        if chest:FindFirstChild("Highlight") then
            chest.Highlight:Destroy()
        end
    end
end)

ESPMainSec:Toggle("ESP Fruit", false, function(v)
    _G.FruitESP = v
    while _G.FruitESP do
        for _, obj in pairs(workspace:GetChildren()) do
            if obj.Name:find("Fruit") and obj:FindFirstChild("Handle") then
                if not obj.Handle:FindFirstChild("Highlight") then
                    createESP(Color3.new(1,0.5,0), obj.Handle)
                end
            end
        end
        wait(0.5)
    end
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:FindFirstChild("Handle") and obj.Handle:FindFirstChild("Highlight") then
            obj.Handle.Highlight:Destroy()
        end
    end
end)

-- Teleport Islands (cơ bản)
local islands = {
    ["Sea 1 - Middle Town"] = CFrame.new(-690.3308, 15.0943, 1582.2380),
    ["Sea 1 - Pirate Village"] = CFrame.new(-1181.3093, 4.7515, 3803.5457),
    ["Sea 1 - Marine Ford"] = CFrame.new(-4914.8213, 50.9636, 4281.0278),
    ["Sea 1 - Sky Island 1"] = CFrame.new(-4869.1025, 733.4605, -2667.0181),
    ["Sea 2 - The Cafe"] = CFrame.new(-380.4793, 77.2204, 255.8255),
    ["Sea 2 - Green Zone"] = CFrame.new(-2448.5300, 73.0161, -3210.6306),
    ["Sea 2 - Cursed Ship"] = CFrame.new(923.4020, 125.0571, 32885.8750),
    ["Sea 3 - Port Town"] = CFrame.new(-290.7377, 6.7300, 5343.5537),
    ["Sea 3 - Hydra Island"] = CFrame.new(5255.1049, 1004.1949, 344.7700),
    ["Sea 3 - Floating Turtle"] = CFrame.new(-13274.5283, 531.8207, -7579.2227),
    ["Sea 3 - Castle on Sea"] = CFrame.new(-5074.4556, 314.5155, -2991.0544),
    ["Sea 3 - Haunted Castle"] = CFrame.new(-9515.3721, 164.0062, 5786.0610),
}
for name, cf in pairs(islands) do
    TeleportSec:Button(name, function() TP1(cf) end)
end

-- Settings
SettingsSec:Toggle("Auto Haki", true, function(v) _G.AutoHaki = v end)
SettingsSec:Toggle("Bypass TP (fast travel)", true, function(v) _G.BypassTP = v end)
SettingsSec:Slider("Tween Speed", 1, 100, 500, 350, function(v) _G.TweenSpeed = v end)

-- Thông báo hoàn tất
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "haidang Hub",
    Text = "Đã tải thành công! Chúc mày chơi vui.",
    Duration = 5
})
