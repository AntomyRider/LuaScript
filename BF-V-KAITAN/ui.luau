local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Rep = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local ItemReplicationService = require(Rep:WaitForChild("ItemReplicationService"))
local ItemConfig = require(Rep:WaitForChild("ItemConfig"))
local Keys = require(Rep.ItemReplicationService.KEYS)

local WorldMap = {
    [2753915549] = "Main",
    [4442272183] = "Dressrosa", [79091703265657] = "Dressrosa",
    [7449423635] = "Zou",       [100117331123089] = "Zou",
}

-- ================= FONT LOADER (JetBrains Mono) =================
local function LoadJetBrainsMono()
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
    RowHeight = 20,
    RowGap    = 2,
    TextSize  = 12,
    TitleSize = 12,
    TitleH    = 26,
    CheckSize = 14,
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

-- ================= SELF-CONTAINED DATA FETCHERS =================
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
        if Clean ~= "" then return Clean end
    end

    local Data = Player:FindFirstChild("Data")
    if Data and Data:FindFirstChild("Race") then
        return tostring(Data.Race.Value)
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

-- ================= MAIN SHELL =================
pcall(function()
    local OldCore = game:GetService("CoreGui"):FindFirstChild("GridUI")
    if OldCore then OldCore:Destroy() end
end)

local PlayerGui = Player:WaitForChild("PlayerGui")
local Old = PlayerGui:FindFirstChild("GridUI")
if Old then Old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GridUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.AutoLocalize = false
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- ฉากดำเต็มจอ 80%
local Backdrop = Instance.new("Frame")
Backdrop.Name = "Backdrop"
Backdrop.Size = UDim2.fromScale(1, 1)
Backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Backdrop.BackgroundTransparency = 0.2 -- ดำ 80% (โปร่งใส 20%)
Backdrop.BorderSizePixel = 0
Backdrop.ZIndex = 1
Backdrop.Parent = ScreenGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(456, 478)
Main.Position = UDim2.new(0.5, -228, 0.5, -239)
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
HeaderTitle.Size = UDim2.new(1, -20, 1, 0)
HeaderTitle.Position = UDim2.fromOffset(10, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "TERMINAL HUB | BLOX FRUITS"
HeaderTitle.TextColor3 = Theme.Text
HeaderTitle.TextSize = 14
HeaderTitle.FontFace = FontMedium
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

local HeaderBorder = Instance.new("Frame")
HeaderBorder.Size = UDim2.new(1, 0, 0, 1)
HeaderBorder.Position = UDim2.new(0, 0, 1, -1)
HeaderBorder.BackgroundColor3 = Theme.Border
HeaderBorder.BorderSizePixel = 0
HeaderBorder.Parent = Header

-- Content (2 Columns)
local Content = Instance.new("Frame")
Content.Position = UDim2.new(0, 0, 0, 42)
Content.Size = UDim2.new(1, 0, 1, -42)
Content.BackgroundTransparency = 1
Content.Parent = Main

local function CreateColumn(xOffset)
    local Col = Instance.new("Frame")
    Col.Size = UDim2.fromOffset(216, 420)
    Col.Position = UDim2.fromOffset(xOffset, 8)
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

-- ================= REUSABLE CARD BUILDER =================
local function SetCheck(entry, owned, subText, subGreen)
    entry.Label.TextColor3 = owned and Theme.Text or Theme.Muted
    entry.Box.BackgroundColor3 = owned and Theme.CheckBg or Theme.TileBg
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
    TitleLbl.Text = cfg.Title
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
            Lbl.Text = Name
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

            local Mark = Instance.new("TextLabel")
            Mark.Size = UDim2.fromScale(1, 1)
            Mark.BackgroundTransparency = 1
            Mark.Text = "✓"
            Mark.TextColor3 = Theme.Green
            Mark.TextSize = 11
            Mark.FontFace = FontMedium
            Mark.Visible = false
            Mark.Parent = CheckBox

            Refs[Name] = { Label = Lbl, Box = CheckBox, Stroke = CheckStroke, Mark = Mark, Sub = Sub }
        else
            local Lbl = Instance.new("TextLabel")
            Lbl.Size = UDim2.new(Ratio, -4, 1, 0)
            Lbl.BackgroundTransparency = 1
            Lbl.Text = Name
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

-- ================= BUILD ALL 5 CARDS VIA LOOP =================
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
    { Col = LeftCol, Order = 3, Title = "STATUS", Ratio = 0.36, Rows = {
        {"World", WorldMap[game.PlaceId] or "-"},
        {"Task", "Idle"},
        {"Time", "00:00:00"},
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
        "Cursed Dual Katana",
        "Hallow Scythe",
        "Shark Anchor",
    }},
}

local UI = {}
for _, cfg in ipairs(CardsConfig) do
    UI[cfg.Title] = CreateListCard(cfg)
end
UI.STATUS["Task"].TextColor3 = Theme.Green

-- ================= KEYBIND: CTRL + ALT (ซ้าย/ขวา) HIDE/SHOW UI =================
local CtrlKeys = { [Enum.KeyCode.LeftControl] = true, [Enum.KeyCode.RightControl] = true }
local AltKeys  = { [Enum.KeyCode.LeftAlt] = true,     [Enum.KeyCode.RightAlt] = true }
local Held = {}
local Visible = true
local ComboTriggered = false

local function ApplyVisible(state)
    Visible = state == true
    ScreenGui.Enabled = Visible
    Backdrop.Visible = Visible
    Main.Visible = Visible
end

local function HasCtrl()
    return Held[Enum.KeyCode.LeftControl] or Held[Enum.KeyCode.RightControl]
        or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
        or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
end

local function HasAlt()
    return Held[Enum.KeyCode.LeftAlt] or Held[Enum.KeyCode.RightAlt]
        or UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt)
        or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
end

local InputBeganConn = UserInputService.InputBegan:Connect(function(input)
    local Code = input.KeyCode
    if CtrlKeys[Code] or AltKeys[Code] then
        Held[Code] = true
        if not ComboTriggered and HasCtrl() and HasAlt() then
            ComboTriggered = true
            ApplyVisible(not Visible)
        end
    end
end)

local InputEndedConn = UserInputService.InputEnded:Connect(function(input)
    local Code = input.KeyCode
    if CtrlKeys[Code] or AltKeys[Code] then
        Held[Code] = false
        if not (HasCtrl() and HasAlt()) then
            ComboTriggered = false
        end
    end
end)

local FocusConn = UserInputService.WindowFocusReleased:Connect(function()
    table.clear(Held)
    ComboTriggered = false
end)

ScreenGui.Destroying:Connect(function()
    InputBeganConn:Disconnect()
    InputEndedConn:Disconnect()
    FocusConn:Disconnect()
end)

-- ================= PUBLIC API (รับ Task จากโค้ดหลัก) =================
function UI.SetTask(text)
    UI.STATUS["Task"].Text = tostring(text or "Idle")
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

task.spawn(function()
    while ScreenGui.Parent do
        UI.STATUS["Time"].Text = FormatTime(os.clock() - StartClock)
        UI.STATUS["World"].Text = WorldMap[game.PlaceId] or "-"

        local Data = Player:FindFirstChild("Data")
        if Data then
            UI.PROFILE["Name"].Text = Player.Name
            if Data:FindFirstChild("Level") then UI.PROFILE["Level"].Text = FormatNum(Data.Level.Value) end
            if Data:FindFirstChild("Beli") then UI.PROFILE["Beli"].Text = FormatNum(Data.Beli.Value) end
            if Data:FindFirstChild("Fragments") then UI.PROFILE["Fragments"].Text = FormatNum(Data.Fragments.Value) end
            if Data:FindFirstChild("DevilFruit") then
                local F = Data.DevilFruit.Value
                UI.PROFILE["Fruit"].Text = (F ~= "" and (F:match("^([^%-]+)") or F)) or "None"
            end
        end
        UI.PROFILE["Race"].Text = GetRaceText()

        local Inv, Mas = FetchInventorySnapshot()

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

        task.wait(1)
    end
end)

return UI