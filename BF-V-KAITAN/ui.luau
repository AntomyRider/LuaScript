local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Rep = game:GetService("ReplicatedStorage")

local LANGUAGE = "TH" -- "TH" หรือ "EN"
local IsThai = LANGUAGE == "TH"

local Player = Players.LocalPlayer
local ItemReplicationService, ItemConfig, Keys
setthreadidentity(2)
ItemReplicationService = require(Rep:WaitForChild("ItemReplicationService"))
ItemConfig = require(Rep:WaitForChild("ItemConfig"))
Keys = require(Rep.ItemReplicationService.KEYS)
setthreadidentity(8)

local Remotes = Rep:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")

local MAX_LEVEL = 2800

local WorldMap = {
    [2753915549] = "Main",
    [4442272183] = "Dressrosa", [79091703265657] = "Dressrosa",
    [7449423635] = "Zou",       [100117331123089] = "Zou",
}

-- ================= TRANSLATION =================
local TH = {
    ["PROFILE"] = "โปรไฟล์", ["OTHER"] = "อื่นๆ", ["QUEST"] = "เควสต์",
    ["MELEE"] = "หมัด", ["SWORD"] = "ดาบ",
    ["Name"] = "ชื่อ", ["Level"] = "เลเวล", ["Beli"] = "เบลี", ["Fragments"] = "เศษ",
    ["Fruit"] = "ผลปีศาจ", ["Race"] = "เผ่า",
    ["Valkyrie Helm"] = "หมวกวาลคีรี", ["Mirror Fractal"] = "กระจกเฟรกทัล",
    ["Bone"] = "กระดูก", ["Dark Fragment"] = "เศษมืด",
    ["Quest Main"] = "เควสหลัก", ["Quest Bartilo"] = "เควสบาร์ติโล", ["Pull Lever"] = "ดึงคันโยก",
    ["Black Leg"] = "ขาดำ", ["Electro"] = "อิเล็กโทร", ["Fishman Karate"] = "คาราเต้เงือก",
    ["Dragon Claw"] = "กรงเล็บมังกร", ["Superhuman"] = "ซูเปอร์ฮิวแมน", ["Death Step"] = "เดธสเต็ป",
    ["Sharkman Karate"] = "คาราเต้ฉลาม", ["Electric Claw"] = "กรงเล็บไฟฟ้า",
    ["Dragon Talon"] = "เล็บมังกร", ["Godhuman"] = "โกดฮิวแมน", ["Sanguine Art"] = "ศิลปะโลหิต",
    ["Saber"] = "เซเบอร์", ["Yama"] = "ยามะ", ["Tushita"] = "ทูชิตะ",
    ["Cursed Dual Katana"] = "คาตานะคู่สาป",
    ["LEVEL"] = "เลเวล", ["TASK"] = "งาน", ["Idle"] = "ว่าง", ["None"] = "ไม่มี",
    ["Main"] = "ทะเลที่ 1", ["Dressrosa"] = "ทะเลที่ 2", ["Zou"] = "ทะเลที่ 3",
}

local RaceTH = {
    ["Human"] = "มนุษย์", ["Mink"] = "มิงค์", ["Fishman"] = "มนุษย์เงือก",
    ["Skypiean"] = "ชาวสกายเปีย", ["Skypiea"] = "ชาวสกายเปีย",
    ["Ghoul"] = "กูล", ["Cyborg"] = "ไซบอร์ก", ["Angel"] = "เทวดา",
}

-- แปลข้อความ (คีย์ภายในยังเป็นอังกฤษ)
local function L(key)
    if IsThai and TH[key] then return TH[key] end
    return key
end

-- ตัดข้อความที่ยาวเกินกำหนด (นับตามอักขระ UTF-8)
local function Cut(text, maxLen)
    text = tostring(text)
    local len = utf8.len(text)
    if len and len > maxLen then
        return text:sub(1, utf8.offset(text, maxLen + 1) - 1) .. "…"
    end
    return text
end

local function TranslateRace(text)
    if not IsThai then return text end
    for en, th in pairs(RaceTH) do
        if text:find(en, 1, true) then
            return (text:gsub(en, th))
        end
    end
    return text
end

-- ================= FONT LOADER =================
local function LoadJetBrainsMono()
    if IsThai then
        -- JetBrains Mono ไม่มีอักษรไทย
        return Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular),
               Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold)
    end

    local FallbackReg = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular)
    local FallbackMed = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium)
    if not (writefile and isfile and getcustomasset) then
        return FallbackReg, FallbackMed
    end

    local BaseUrl = "https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/fonts/ttf/"
    local Files = {
        { Name = "Regular", Weight = 400, File = "JetBrainsMono-Regular.ttf" },
        { Name = "Medium",  Weight = 500, File = "JetBrainsMono-Medium.ttf" },
    }

    local Faces = {}
    for _, f in ipairs(Files) do
        if not isfile(f.File) then
            local Ok, Data = pcall(game.HttpGet, game, BaseUrl .. f.File)
            if not Ok or not Data or #Data == 0 then
                return FallbackReg, FallbackMed
            end
            writefile(f.File, Data)
        end
        table.insert(Faces, {
            name = f.Name,
            weight = f.Weight,
            style = "normal",
            assetId = getcustomasset(f.File)
        })
    end

    local JsonFile = "JetBrainsMono.json"
    writefile(JsonFile, HttpService:JSONEncode({
        name = "JetBrainsMono",
        faces = Faces
    }))

    local Family = getcustomasset(JsonFile)
    return Font.new(Family, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
           Font.new(Family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
end

local FontRegular, FontMedium = LoadJetBrainsMono()

-- ================= THEME & METRICS =================
local Theme = {
    MainBg  = Color3.fromRGB(18, 18, 18),
    BarBg   = Color3.fromRGB(22, 22, 22),
    CardBg  = Color3.fromRGB(23, 23, 23),
    TileBg  = Color3.fromRGB(16, 16, 16),
    CheckBg = Color3.fromRGB(20, 46, 30),
    Border  = Color3.fromRGB(45, 45, 45),
    Title   = Color3.fromRGB(200, 200, 200),
    Text    = Color3.fromRGB(225, 225, 225),
    Muted   = Color3.fromRGB(145, 145, 145),
    Green   = Color3.fromRGB(74, 222, 128),
}

local Metrics = {
    RowHeight    = 20,
    RowGap       = 2,
    TextSize     = IsThai and 15 or 12,
    SmallSize    = IsThai and 14 or 11,
    TitleSize    = IsThai and 15 or 12,
    HeaderSize   = IsThai and 17 or 14,
    TitleH       = 26,
    CheckSize    = 14,
    CheckPadding = 3,
    BarSectionH  = 30,
    BarHeight    = 12,
    BarSegments  = 28,
    TaskBarH     = 28,
}

local function AddStroke(parent, color)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = 1
    s.Parent = parent
    return s
end

local function FormatNum(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    while true do
        local k
        s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

local function FormatTime(sec)
    sec = math.floor(sec)
    return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

-- ================= DATA FETCHERS =================
local function GetRaceText()
    local Gui = Player:FindFirstChild("PlayerGui")
    local Node = Gui
        and Gui:FindFirstChild("StatsRoot")
        and Gui.StatsRoot:FindFirstChild("Root")
        and Gui.StatsRoot.Root:FindFirstChild("Menu")
        and Gui.StatsRoot.Root.Menu:FindFirstChild("Content")
        and Gui.StatsRoot.Root.Menu.Content:FindFirstChild("Race")
        and Gui.StatsRoot.Root.Menu.Content.Race:FindFirstChild("Race")

    if Node and (Node:IsA("TextLabel") or Node:IsA("TextButton")) and Node.Text ~= "" then
        local Clean = Node.Text:gsub("^%s*Race%s*:%s*", ""):gsub("%s+$", "")
        if Clean ~= "" then return TranslateRace(Clean) end
    end

    local Data = Player:FindFirstChild("Data")
    if Data and Data:FindFirstChild("Race") then
        return TranslateRace(tostring(Data.Race.Value))
    end
    return "-"
end

local function HasItem(inv, mas, name)
    if (inv[name] or 0) > 0 then return true end
    if (mas[name] or 0) > 0 then return true end
    local Backpack = Player:FindFirstChild("Backpack")
    if Backpack and Backpack:FindFirstChild(name) then return true end
    local Char = Player.Character
    if Char and Char:FindFirstChild(name) then return true end
    return false
end

local function FetchInventorySnapshot()
    local Inv, Mas = {}, {}

    local OkQty, QtyItems = pcall(function() return ItemReplicationService:GetItems(Keys.QUANTITY) end)
    if OkQty and type(QtyItems) == "table" then
        for _, item in pairs(QtyItems) do
            if item.Value <= 0 then continue end
            local OkCfg, Cfg = pcall(function() return ItemConfig.match(item.ItemId):unwrap() end)
            if not OkCfg or not Cfg or not Cfg.Index then continue end
            local Label = Cfg.Index.DebugLabel or ""
            local CleanName = Label:match("^(.-)%s*%[") or Label
            Inv[CleanName] = (Inv[CleanName] or 0) + item.Value
        end
    end

    local OkMas, MasItems = pcall(function() return ItemReplicationService:GetItems(Keys.MASTERY) end)
    if OkMas and type(MasItems) == "table" then
        for _, item in pairs(MasItems) do
            local OkCfg, Cfg = pcall(function() return ItemConfig.match(item.ItemId):unwrap() end)
            if not OkCfg or not Cfg or not Cfg.Index then continue end
            local Label = Cfg.Index.DebugLabel or ""
            local CleanName = Label:match("^(.-)%s*%[") or Label
            Mas[CleanName] = item.Value
        end
    end

    return Inv, Mas
end

local QuestDone = {
    ["Quest Main"]    = false,
    ["Quest Bartilo"] = false,
    ["Pull Lever"]    = false,
}

local function RefreshQuestStates(worldName, inv, mas)
    if not CommF then
        Remotes = Rep:FindFirstChild("Remotes")
        CommF = Remotes and Remotes:FindFirstChild("CommF_")
    end

    if not QuestDone["Quest Main"] then
        if worldName == "Dressrosa" or worldName == "Zou" then
            QuestDone["Quest Main"] = true
        elseif CommF then
            local ok, res = pcall(CommF.InvokeServer, CommF, "DressrosaQuestProgress")
            if ok and type(res) == "table" and (res.Dressrosa == true or res.KilledIceBoss == true) then
                QuestDone["Quest Main"] = true
            end
        end
    end

    if not QuestDone["Quest Bartilo"] then
        if worldName == "Zou" or HasItem(inv, mas, "Warrior Helmet") then
            QuestDone["Quest Bartilo"] = true
        elseif CommF then
            local ok, res = pcall(CommF.InvokeServer, CommF, "BartiloQuestProgress", "Bartilo")
            if ok and res == 3 then
                QuestDone["Quest Bartilo"] = true
            end
        end
    end

    if not QuestDone["Pull Lever"] and CommF then
        local ok, res = pcall(CommF.InvokeServer, CommF, "CheckTempleDoor")
        if ok and res == true then
            QuestDone["Pull Lever"] = true
        end
    end
end

-- ================= MAIN SHELL =================
local PlayerGui = Player:WaitForChild("PlayerGui")
local GuiParent = (gethui and gethui()) or PlayerGui

local Containers = { PlayerGui }
pcall(function() table.insert(Containers, game:GetService("CoreGui")) end)
if gethui then pcall(function() table.insert(Containers, gethui()) end) end

for _, Container in ipairs(Containers) do
    for _, Child in ipairs(Container:GetChildren()) do
        if Child.Name == "GridUI" then
            Child:Destroy()
        end
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GridUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.AutoLocalize = false
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local BrandIcon = Instance.new("ImageLabel")
BrandIcon.Name = "BrandIcon"
BrandIcon.Size = UDim2.fromScale(1, 1)
BrandIcon.AnchorPoint = Vector2.new(0.5, 0.5)
BrandIcon.Position = UDim2.fromScale(0.5, 0.5)
BrandIcon.BackgroundTransparency = 1
BrandIcon.Image = "rbxassetid://126888886738570"
BrandIcon.ScaleType = Enum.ScaleType.Fit
BrandIcon.ImageTransparency = 0.7
BrandIcon.ZIndex = 0
BrandIcon.Parent = ScreenGui

local Backdrop = Instance.new("Frame")
Backdrop.Name = "Backdrop"
Backdrop.Size = UDim2.fromScale(1, 1)
Backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Backdrop.BackgroundTransparency = 0.2
Backdrop.BorderSizePixel = 0
Backdrop.ZIndex = 1
Backdrop.Parent = ScreenGui

local ColTopY = 8 + Metrics.BarSectionH + 8 + Metrics.TaskBarH + 8
local MainHeight = 42 + ColTopY + 420 + 8

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(456, MainHeight)
Main.Position = UDim2.new(0.5, -228, 0.5, -math.floor(MainHeight / 2))
Main.BackgroundColor3 = Theme.MainBg
Main.BorderSizePixel = 0
Main.ZIndex = 2
Main.Parent = ScreenGui
AddStroke(Main)

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = Theme.BarBg
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(0.6, -10, 1, 0)
HeaderTitle.Position = UDim2.fromOffset(10, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "TERMINAL HUB | BLOX FRUITS"
HeaderTitle.TextColor3 = Theme.Text
HeaderTitle.TextSize = Metrics.HeaderSize
HeaderTitle.FontFace = FontMedium
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

local HeaderMeta = Instance.new("TextLabel")
HeaderMeta.Name = "HeaderMeta"
HeaderMeta.Size = UDim2.new(0.45, -10, 1, 0)
HeaderMeta.Position = UDim2.new(0.55, 0, 0, 0)
HeaderMeta.BackgroundTransparency = 1
HeaderMeta.RichText = true
HeaderMeta.Text = string.format('<font color="#919191">( %s )</font> <font color="#E1E1E1">00:00:00</font>', L(WorldMap[game.PlaceId] or "-"))
HeaderMeta.TextColor3 = Theme.Text
HeaderMeta.TextSize = Metrics.TextSize
HeaderMeta.FontFace = FontMedium
HeaderMeta.TextXAlignment = Enum.TextXAlignment.Right
HeaderMeta.Parent = Header

local HeaderBorder = Instance.new("Frame")
HeaderBorder.Size = UDim2.new(1, 0, 0, 1)
HeaderBorder.Position = UDim2.new(0, 0, 1, -1)
HeaderBorder.BackgroundColor3 = Theme.Border
HeaderBorder.BorderSizePixel = 0
HeaderBorder.Parent = Header

-- Content
local Content = Instance.new("Frame")
Content.Position = UDim2.new(0, 0, 0, 42)
Content.Size = UDim2.new(1, 0, 1, -42)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- ================= LEVEL PROGRESS BAR =================
local LevelSection = Instance.new("Frame")
LevelSection.Name = "LevelProgressSection"
LevelSection.Position = UDim2.fromOffset(8, 8)
LevelSection.Size = UDim2.fromOffset(440, Metrics.BarSectionH)
LevelSection.BackgroundTransparency = 1
LevelSection.Parent = Content

local LevelLeftLbl = Instance.new("TextLabel")
LevelLeftLbl.Size = UDim2.new(0.5, 0, 0, 14)
LevelLeftLbl.Position = UDim2.fromOffset(2, 0)
LevelLeftLbl.BackgroundTransparency = 1
LevelLeftLbl.RichText = true
LevelLeftLbl.Text = string.format('<font color="#919191">%s</font> <font color="#4ADE80">0</font>', L("LEVEL"))
LevelLeftLbl.TextColor3 = Theme.Text
LevelLeftLbl.TextSize = Metrics.SmallSize
LevelLeftLbl.FontFace = FontMedium
LevelLeftLbl.TextXAlignment = Enum.TextXAlignment.Left
LevelLeftLbl.Parent = LevelSection

local LevelRightLbl = Instance.new("TextLabel")
LevelRightLbl.Size = UDim2.new(0.5, -2, 0, 14)
LevelRightLbl.Position = UDim2.new(0.5, 0, 0, 0)
LevelRightLbl.BackgroundTransparency = 1
LevelRightLbl.Text = string.format("0 / %s (0.0%%)", FormatNum(MAX_LEVEL))
LevelRightLbl.TextColor3 = Theme.Muted
LevelRightLbl.TextSize = Metrics.SmallSize
LevelRightLbl.FontFace = FontRegular
LevelRightLbl.TextXAlignment = Enum.TextXAlignment.Right
LevelRightLbl.Parent = LevelSection

local BarTrack = Instance.new("Frame")
BarTrack.Name = "LevelBarTrack"
BarTrack.Position = UDim2.fromOffset(0, 18)
BarTrack.Size = UDim2.new(1, 0, 0, Metrics.BarHeight)
BarTrack.BackgroundColor3 = Theme.TileBg
BarTrack.BorderSizePixel = 0
BarTrack.ClipsDescendants = true
BarTrack.Parent = LevelSection

local TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius = UDim.new(1, 0)
TrackCorner.Parent = BarTrack

local TrackStroke = AddStroke(BarTrack, Theme.Border)
TrackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local BarFill = Instance.new("Frame")
BarFill.Name = "Fill"
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = Theme.Green
BarFill.BorderSizePixel = 0
BarFill.Visible = false
BarFill.ZIndex = 1
BarFill.Parent = BarTrack

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = BarFill

local FillGrad = Instance.new("UIGradient")
FillGrad.Rotation = 90
FillGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 242, 160)),
    ColorSequenceKeypoint.new(0.5, Theme.Green),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 185, 100)),
})
FillGrad.Parent = BarFill

local DividerLayer = Instance.new("Frame")
DividerLayer.Name = "Dividers"
DividerLayer.Size = UDim2.fromScale(1, 1)
DividerLayer.BackgroundTransparency = 1
DividerLayer.ZIndex = 2
DividerLayer.Parent = BarTrack

for i = 1, Metrics.BarSegments - 1 do
    local Line = Instance.new("Frame")
    Line.Name = "Tick_" .. i
    Line.Size = UDim2.new(0, 1, 1, 0)
    Line.Position = UDim2.new(i / Metrics.BarSegments, 0, 0, 0)
    Line.BackgroundColor3 = Theme.Border
    Line.BorderSizePixel = 0
    Line.Parent = DividerLayer
end

local LastLevelPct = -1
local ActiveBarTween = nil
local function UpdateLevelBar(level, maxLevel)
    local lv = math.max(0, tonumber(level) or 0)
    local cap = math.max(1, tonumber(maxLevel) or MAX_LEVEL)
    local pct = math.clamp(lv / cap, 0, 1)

    LevelLeftLbl.Text = string.format('<font color="#919191">%s</font> <font color="#4ADE80">%s</font>', L("LEVEL"), FormatNum(lv))
    LevelRightLbl.Text = string.format("%s / %s (%.1f%%)", FormatNum(lv), FormatNum(cap), pct * 100)

    if math.abs(pct - LastLevelPct) > 0.0001 then
        LastLevelPct = pct
        BarFill.Visible = pct > 0
        if ActiveBarTween then ActiveBarTween:Cancel() end
        ActiveBarTween = TweenService:Create(
            BarFill,
            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = UDim2.new(pct, 0, 1, 0) }
        )
        ActiveBarTween:Play()
    end
end

-- ================= TASK BAR =================
local TaskBar = Instance.new("Frame")
TaskBar.Name = "TaskBar"
TaskBar.Position = UDim2.fromOffset(8, 8 + Metrics.BarSectionH + 8)
TaskBar.Size = UDim2.fromOffset(440, Metrics.TaskBarH)
TaskBar.BackgroundColor3 = Theme.CardBg
TaskBar.BorderSizePixel = 0
TaskBar.Parent = Content
AddStroke(TaskBar)

local TaskTag = Instance.new("TextLabel")
TaskTag.Size = UDim2.new(0, 36, 1, 0)
TaskTag.Position = UDim2.fromOffset(10, 0)
TaskTag.BackgroundTransparency = 1
TaskTag.Text = L("TASK")
TaskTag.TextColor3 = Theme.Muted
TaskTag.TextSize = Metrics.SmallSize
TaskTag.FontFace = FontMedium
TaskTag.TextXAlignment = Enum.TextXAlignment.Left
TaskTag.Parent = TaskBar

local TaskSep = Instance.new("Frame")
TaskSep.Size = UDim2.fromOffset(1, 12)
TaskSep.Position = UDim2.new(0, 48, 0.5, -6)
TaskSep.BackgroundColor3 = Theme.Border
TaskSep.BorderSizePixel = 0
TaskSep.Parent = TaskBar

local TaskValue = Instance.new("TextLabel")
TaskValue.Name = "TaskValue"
TaskValue.Size = UDim2.new(1, -66, 1, 0)
TaskValue.Position = UDim2.fromOffset(56, 0)
TaskValue.BackgroundTransparency = 1
TaskValue.Text = L("Idle")
TaskValue.TextColor3 = Theme.Green
TaskValue.TextSize = Metrics.TextSize
TaskValue.FontFace = FontMedium
TaskValue.TextXAlignment = Enum.TextXAlignment.Left
TaskValue.TextTruncate = Enum.TextTruncate.AtEnd
TaskValue.Parent = TaskBar

-- Columns
local function CreateColumn(xOffset)
    local Col = Instance.new("Frame")
    Col.Size = UDim2.fromOffset(216, 420)
    Col.Position = UDim2.fromOffset(xOffset, ColTopY)
    Col.BackgroundTransparency = 1
    Col.Parent = Content

    local Layout = Instance.new("UIListLayout")
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, 8)
    Layout.Parent = Col
    return Col
end

local LeftCol = CreateColumn(8)
local RightCol = CreateColumn(232)

-- ================= CARD BUILDER =================
local function SetCheck(entry, owned, subText, subGreen)
    entry.Label.TextColor3 = owned and Theme.Text or Theme.Muted
    entry.Box.BackgroundColor3 = Theme.TileBg
    entry.Stroke.Color = owned and Theme.Green or Theme.Border
    entry.Mark.Visible = owned
    if entry.Sub then
        entry.Sub.Text = owned and tostring(subText or "") or ""
        entry.Sub.TextColor3 = subGreen and Theme.Green or Theme.Muted
    end
end

local function CreateListCard(cfg)
    local Box = Instance.new("Frame")
    Box.Name = cfg.Title
    Box.Size = cfg.Height and UDim2.new(1, 0, 0, cfg.Height) or UDim2.new(1, 0, 0, 0)
    if not cfg.Height then Box.AutomaticSize = Enum.AutomaticSize.Y end
    Box.BackgroundColor3 = Theme.CardBg
    Box.BorderSizePixel = 0
    Box.LayoutOrder = cfg.Order
    Box.Parent = cfg.Col
    AddStroke(Box)

    local Pad = Instance.new("UIPadding")
    Pad.PaddingTop = UDim.new(0, 4)
    Pad.PaddingBottom = UDim.new(0, 6)
    Pad.PaddingLeft = UDim.new(0, 10)
    Pad.PaddingRight = UDim.new(0, 10)
    Pad.Parent = Box

    local Layout = Instance.new("UIListLayout")
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = Box

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.Size = UDim2.new(1, 0, 0, Metrics.TitleH)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text = L(cfg.Title)
    TitleLbl.TextColor3 = Theme.Title
    TitleLbl.TextSize = Metrics.TitleSize
    TitleLbl.FontFace = FontMedium
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.LayoutOrder = 1
    TitleLbl.Parent = Box

    local Border = Instance.new("Frame")
    Border.Size = UDim2.new(1, 0, 0, 1)
    Border.BackgroundColor3 = Theme.Border
    Border.BorderSizePixel = 0
    Border.LayoutOrder = 2
    Border.Parent = Box

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 0)
    Container.AutomaticSize = Enum.AutomaticSize.Y
    Container.BackgroundTransparency = 1
    Container.LayoutOrder = 3
    Container.Parent = Box

    local TopPad = Instance.new("UIPadding")
    TopPad.PaddingTop = UDim.new(0, 4)
    TopPad.Parent = Container

    local ListLayout = Instance.new("UIListLayout")
    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ListLayout.Padding = UDim.new(0, Metrics.RowGap)
    ListLayout.Parent = Container

    local Ratio = cfg.Ratio or 0.5
    local Refs = {}

    for i, item in ipairs(cfg.Rows) do
        local Name = type(item) == "table" and item[1] or item
        local Default = type(item) == "table" and item[2] or "-"
        local Mode = (type(item) == "table" and item[3]) or cfg.Mode or "value"

        local Row = Instance.new("Frame")
        Row.Size = UDim2.new(1, 0, 0, Metrics.RowHeight)
        Row.BackgroundTransparency = 1
        Row.LayoutOrder = i
        Row.Parent = Container

        if Mode == "check" then
            local ShowSub = cfg.ShowSub == true
            local RightSpace = ShowSub and 50 or 20

            local Lbl = Instance.new("TextLabel")
            Lbl.Size = UDim2.new(1, -RightSpace, 1, 0)
            Lbl.BackgroundTransparency = 1
            Lbl.Text = Cut(L(Name), 16)
            Lbl.TextColor3 = Theme.Muted
            Lbl.TextSize = Metrics.TextSize
            Lbl.FontFace = FontRegular
            Lbl.TextXAlignment = Enum.TextXAlignment.Left
            Lbl.TextTruncate = Enum.TextTruncate.AtEnd
            Lbl.Parent = Row

            local Sub = nil
            if ShowSub then
                Sub = Instance.new("TextLabel")
                Sub.Size = UDim2.new(0, 30, 1, 0)
                Sub.AnchorPoint = Vector2.new(1, 0)
                Sub.Position = UDim2.new(1, -18, 0, 0)
                Sub.BackgroundTransparency = 1
                Sub.Text = ""
                Sub.TextColor3 = Theme.Muted
                Sub.TextSize = Metrics.TextSize
                Sub.FontFace = FontMedium
                Sub.TextXAlignment = Enum.TextXAlignment.Right
                Sub.Parent = Row
            end

            local CheckBox = Instance.new("Frame")
            CheckBox.Size = UDim2.fromOffset(Metrics.CheckSize, Metrics.CheckSize)
            CheckBox.AnchorPoint = Vector2.new(1, 0.5)
            CheckBox.Position = UDim2.new(1, 0, 0.5, 0)
            CheckBox.BackgroundColor3 = Theme.TileBg
            CheckBox.BorderSizePixel = 0
            CheckBox.Parent = Row

            local CheckStroke = AddStroke(CheckBox, Theme.Border)

            local Mark = Instance.new("Frame")
            Mark.Size = UDim2.new(1, -Metrics.CheckPadding * 2, 1, -Metrics.CheckPadding * 2)
            Mark.Position = UDim2.fromOffset(Metrics.CheckPadding, Metrics.CheckPadding)
            Mark.BackgroundColor3 = Theme.Green
            Mark.BorderSizePixel = 0
            Mark.Visible = false
            Mark.Parent = CheckBox

            Refs[Name] = { Label = Lbl, Box = CheckBox, Stroke = CheckStroke, Mark = Mark, Sub = Sub }
        else
            local Lbl = Instance.new("TextLabel")
            Lbl.Size = UDim2.new(Ratio, -4, 1, 0)
            Lbl.BackgroundTransparency = 1
            Lbl.Text = Cut(L(Name), 14)
            Lbl.TextColor3 = Theme.Muted
            Lbl.TextSize = Metrics.TextSize
            Lbl.FontFace = FontRegular
            Lbl.TextXAlignment = Enum.TextXAlignment.Left
            Lbl.TextTruncate = Enum.TextTruncate.AtEnd
            Lbl.Parent = Row

            local Val = Instance.new("TextLabel")
            Val.Size = UDim2.new(1 - Ratio, -4, 1, 0)
            Val.Position = UDim2.new(Ratio, 4, 0, 0)
            Val.BackgroundTransparency = 1
            Val.Text = Default
            Val.TextColor3 = Theme.Text
            Val.TextSize = Metrics.TextSize
            Val.FontFace = FontMedium
            Val.TextXAlignment = Enum.TextXAlignment.Right
            Val.TextTruncate = Enum.TextTruncate.AtEnd
            Val.Parent = Row

            Refs[Name] = Val
        end
    end

    return Refs
end

-- ================= BUILD CARDS =================
local CardsConfig = {
    { Col = LeftCol, Order = 1, Title = "PROFILE", Ratio = 0.45, Rows = {
        {"Name", Player.Name},
        {"Level", "0"},
        {"Beli", "0"},
        {"Fragments", "0"},
        {"Fruit", "-"},
        {"Race", "-"},
    }},
    { Col = LeftCol, Order = 2, Title = "OTHER", Ratio = 0.68, Rows = {
        {"Valkyrie Helm", nil, "check"},
        {"Mirror Fractal", nil, "check"},
        {"Bone", "0", "value"},
        {"Dark Fragment", "0", "value"},
    }},
    { Col = LeftCol, Order = 3, Title = "QUEST", Mode = "check", Rows = {
        "Quest Main",
        "Quest Bartilo",
        "Pull Lever",
    }},
    { Col = RightCol, Order = 1, Title = "MELEE", Mode = "check", ShowSub = true, Rows = {
        "Black Leg",
        "Electro",
        "Fishman Karate",
        "Dragon Claw",
        "Superhuman",
        "Death Step",
        "Sharkman Karate",
        "Electric Claw",
        "Dragon Talon",
        "Godhuman",
        "Sanguine Art",
    }},
    { Col = RightCol, Order = 2, Title = "SWORD", Height = 130, Mode = "check", ShowSub = true, Rows = {
        "Saber",
        "Yama",
        "Tushita",
        "Cursed Dual Katana",
    }},
}

local UI = {}
for _, cfg in ipairs(CardsConfig) do
    UI[cfg.Title] = CreateListCard(cfg)
end

-- ================= KEYBIND: RIGHT CTRL =================
local TOGGLE_KEY = Enum.KeyCode.RightControl
local Visible = true

local function ApplyVisible(state)
    Visible = state == true
    BrandIcon.Visible = Visible
    Backdrop.Visible = Visible
    Main.Visible = Visible
end

local InputBeganConn = UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == TOGGLE_KEY then
        ApplyVisible(not Visible)
    end
end)

ScreenGui.Destroying:Connect(function()
    InputBeganConn:Disconnect()
end)

-- ================= PUBLIC API =================
function UI.SetTask(text)
    TaskValue.Text = Cut(L(tostring(text or "Idle")), 40)
end

function UI.SetQuest(name, done)
    if UI.QUEST and UI.QUEST[name] then
        QuestDone[name] = done == true
        SetCheck(UI.QUEST[name], QuestDone[name])
    end
end

function UI.SetMaxLevel(maxLevel)
    MAX_LEVEL = math.max(1, tonumber(maxLevel) or MAX_LEVEL)
end

function UI.SetLevel(level, maxLevel)
    UpdateLevelBar(level, maxLevel or MAX_LEVEL)
end

function UI.SetVisible(state)
    ApplyVisible(state)
end

function UI.Toggle()
    ApplyVisible(not Visible)
end

-- ================= AUTO REFRESH LOOP =================
local OtherChecks = { "Valkyrie Helm", "Mirror Fractal" }
local StartClock = os.clock()
local NextQuestCheck = 0

task.spawn(function()
    setthreadidentity(8)
    while ScreenGui.Parent do
        setthreadidentity(8)
        local WorldName = WorldMap[game.PlaceId] or "-"
        local Elapsed = FormatTime(os.clock() - StartClock)
        HeaderMeta.Text = string.format('<font color="#919191">( %s )</font> <font color="#E1E1E1">%s</font>', L(WorldName), Elapsed)

        local Data = Player:FindFirstChild("Data")
        if Data then
            UI.PROFILE["Name"].Text = Cut(Player.Name, 14)
            if Data:FindFirstChild("Level") then
                local Lv = tonumber(Data.Level.Value) or 0
                UI.PROFILE["Level"].Text = FormatNum(Lv)
                UpdateLevelBar(Lv, MAX_LEVEL)
            end
            if Data:FindFirstChild("Beli") then UI.PROFILE["Beli"].Text = FormatNum(Data.Beli.Value) end
            if Data:FindFirstChild("Fragments") then UI.PROFILE["Fragments"].Text = FormatNum(Data.Fragments.Value) end
            if Data:FindFirstChild("DevilFruit") then
                local F = Data.DevilFruit.Value
                local FruitName = (F ~= "" and (F:match("^([^%-]+)") or F)) or L("None")
                UI.PROFILE["Fruit"].Text = Cut(FruitName, 12)
            end
        end
        UI.PROFILE["Race"].Text = Cut(GetRaceText(), 12)

        local Inv, Mas = FetchInventorySnapshot()
        setthreadidentity(8)

        for Name, Entry in pairs(UI.MELEE) do
            local Owned = HasItem(Inv, Mas, Name)
            local M = Mas[Name] or 0
            SetCheck(Entry, Owned, M, M >= 400)
        end

        for Name, Entry in pairs(UI.SWORD) do
            local Owned = HasItem(Inv, Mas, Name)
            local M = Mas[Name] or 0
            SetCheck(Entry, Owned, M, M >= 350)
        end

        for _, Name in ipairs(OtherChecks) do
            SetCheck(UI.OTHER[Name], HasItem(Inv, Mas, Name))
        end

        UI.OTHER["Bone"].Text = FormatNum(Inv["Bones"] or Inv["Bone"] or 0)
        UI.OTHER["Dark Fragment"].Text = FormatNum(Inv["Dark Fragment"] or 0)

        local Now = os.clock()
        if Now >= NextQuestCheck then
            NextQuestCheck = Now + 5
            RefreshQuestStates(WorldName, Inv, Mas)
            setthreadidentity(8)
        end
        for Name, Entry in pairs(UI.QUEST) do
            SetCheck(Entry, QuestDone[Name] == true)
        end

        task.wait(1)
    end
end)

return UI
