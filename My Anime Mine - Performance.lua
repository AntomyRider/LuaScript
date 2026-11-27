local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local LocalPlayer = Players.LocalPlayer
local Modules = ReplicatedStorage:WaitForChild("Modules")

-- =========================================================
-- 1) เปิดระบบลดแลคแท้ของเกม (MineLagToggles)
-- =========================================================
local okLT, MineLagToggles = pcall(require, Modules:WaitForChild("MineLagToggles"))
if okLT and type(MineLagToggles) == "table" and type(MineLagToggles.Set) == "function" then
    local settingsMap = {
        -- Plot (เก็บ Plot ตัวเองไว้แค่โครงเพื่อคลิก NodeClick, ปิดของคนอื่นหมด)
        Plots       = "Others",
        Characters  = "All",
        Mutation    = "All",
        Enchant     = "All",
        Flights     = "All",
        Hits        = "All",
        Damage      = "All",
        PickaxeAnim = "All",
        Actions     = "All",
        RoomMotion  = "All",
        Spells      = "All",
        LabFX       = "All",
        MegaFX      = "All",

        -- Player
        Avatars     = "All",
        Nameplates  = "All",
        Emojis      = "All",
        Aces        = "All",
        Accessories = "All",
        Footprints  = "All",

        -- World
        Weather     = "Hide",
        WorldFX     = "Hide",
        PostFX      = "Hide",
        ChatAnim    = "Hide",
        SnowLayer   = "Hide",
    }

    for key, scope in pairs(settingsMap) do
        pcall(MineLagToggles.Set, key, scope)
    end
end

-- =========================================================
-- 2) ลดกราฟิก Lighting / Terrain / Quality
-- =========================================================
pcall(function()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 1e9
    Lighting.Brightness = 1
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("Sky") then
            if v:IsA("PostEffect") then
                v.Enabled = false
            else
                v:Destroy()
            end
        end
    end
end)

pcall(function()
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 0
        terrain.Decoration = false
    end
end)

pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)

-- =========================================================
-- 3) ปิด Particles / Beams / Trails / Lights / Shadows ใน Workspace
-- =========================================================
local function stripFX(obj)
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
        obj.Enabled = false
    elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        obj.Enabled = false
    elseif obj:IsA("BasePart") then
        obj.CastShadow = false
        obj.Material = Enum.Material.SmoothPlastic
        obj.Reflectance = 0
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        obj.Transparency = 1
    end
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    pcall(stripFX, obj)
end

Workspace.DescendantAdded:Connect(function(obj)
    pcall(stripFX, obj)
end)

-- ซ่อนของตกแต่งตามฤดูกาลใน MineWorld
pcall(function()
    local mw = Workspace:FindFirstChild("MineWorld")
    local decor = mw and mw:FindFirstChild("SeasonalDecor")
    if decor then
        decor:Destroy()
    end
end)

-- =========================================================
-- 4) จำกัด FPS สำหรับเปิดฟาร์มยาว + ปุ่ม F8 ปิด/เปิด 3D Render (AFK Mode)
-- =========================================================
if setfpscap then
    setfpscap(30) -- ปรับเป็น 60 หรือ 15 (ตอน AFK) ได้ตามต้องการ
end

local render3D = true
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F8 then
        render3D = not render3D
        pcall(function()
            RunService:Set3dRenderingEnabled(render3D)
        end)
    end
end)

-- =========================================================
-- 5) ปิด Notifications / Toast / Cutscene / Intro ต่างๆ
-- =========================================================


-- 5.1 ปิด ScreenGui แจ้งเตือนและคัตซีนทั้งหมด (ล็อกไม่ให้เกมเปิดกลับ)
local blockScreenGuis = {
    "NotificationsGui",
    "MineCutsceneGui",
    "MineZoneIntroGui",
    "MineUpdateIntroGui",
    "MineWeatherShowGui",
    "MineChainedFilmGui",
    "MineTutorialGui",
}

local function lockGuiOff(gui)
    if gui and gui:IsA("ScreenGui") then
        gui.Enabled = false
        gui:GetPropertyChangedSignal("Enabled"):Connect(function()
            if gui.Enabled then
                gui.Enabled = false
            end
        end)
    end
end

for _, name in ipairs(blockScreenGuis) do
    lockGuiOff(PlayerGui:FindFirstChild(name))
end

PlayerGui.ChildAdded:Connect(function(child)
    if table.find(blockScreenGuis, child.Name) then
        lockGuiOff(child)
    end
end)

-- 5.2 ปิด Popup แจ้งเตือนตอนเจอไอเทม (FoundToast) ใน MineGui
local mineGui = PlayerGui:FindFirstChild("MineGui")
if mineGui then
    local toast = mineGui:FindFirstChild("FoundToast")
    if toast and toast:IsA("GuiObject") then
        toast.Visible = false
        toast:GetPropertyChangedSignal("Visible"):Connect(function()
            if toast.Visible then
                toast.Visible = false
            end
        end)
    end
end

-- 5.3 ตัดฟังก์ชันสร้าง Notification ตั้งแต่ต้นทาง (ลดการสร้าง Instance & Tween ฟรี)
pcall(function()
    local ClientPlayerFunctions = require(Modules:WaitForChild("ClientPlayerFunctions"))
    ClientPlayerFunctions.AddNotification = function() end
    ClientPlayerFunctions.SendNotification = function() end
end)

pcall(function()
    local ClientUtility = require(Modules:WaitForChild("ClientUtility"))
    ClientUtility.AddImportantNotification = function() end
end)

print("[Performance] My Anime Mine Optimizer Enabled (กด F8 เพื่อปิด/เปิดภาพ 3D ตอน AFK)")
