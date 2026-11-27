local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local StringMod, GameStateMod, ItemsMod = nil, nil, nil
pcall(function()
    local mods = ReplicatedStorage:WaitForChild("Modules")
    StringMod = require(mods:WaitForChild("String"))
    GameStateMod = require(mods:WaitForChild("GameState"))
    ItemsMod = require(mods:WaitForChild("Items"))
end)

-- โหลด Lucide Icons
local LucideIcons = nil
pcall(function()
    LucideIcons = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))()
    LucideIcons.SetIconsType("lucide")
end)

local function applyLucideIcon(imgLabel, iconName, color)
    if not LucideIcons or not iconName then
        return false
    end
    local ok, data = pcall(LucideIcons.Icon, iconName)
    if ok and type(data) == "table" and data[1] then
        imgLabel.Image = data[1]
        if type(data[2]) == "table" then
            if data[2].ImageRectPosition then
                imgLabel.ImageRectOffset = data[2].ImageRectPosition
            end
            if data[2].ImageRectSize then
                imgLabel.ImageRectSize = data[2].ImageRectSize
            end
        end
        imgLabel.ImageColor3 = color or Color3.fromRGB(255, 255, 255)
        return true
    end
    return false
end

local function getSafeGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            return hui
        end
    end
    local okCore, core = pcall(function()
        local cg = game:GetService("CoreGui")
        cg:FindFirstChild("__test")
        return cg
    end)
    if okCore and core then
        return core
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local TerminalUI = {}
TerminalUI.__index = TerminalUI

local function formatElapsed(sec)
    sec = math.max(0, math.floor(sec))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function loadMonoFont(customFont, weight)
    if typeof(customFont) == "Font" then
        return Font.new(customFont.Family, weight or customFont.Weight, customFont.Style)
    end
    local ok, f = pcall(function()
        return Font.new("rbxasset://fonts/families/RobotoMono.json", weight or Enum.FontWeight.Regular)
    end)
    if ok and f then
        return f
    end
    return Font.fromEnum(Enum.Font.Code)
end

local function percentToColor(pct)
    pct = math.clamp(pct, 0, 1)
    return Color3.fromHSV(pct * 0.35, 0.88, 0.96)
end

local function shadeColor(c, mult)
    return Color3.new(
        math.clamp(c.R * mult, 0, 1),
        math.clamp(c.G * mult, 0, 1),
        math.clamp(c.B * mult, 0, 1)
    )
end

local function formatShortNumber(n)
    n = tonumber(n) or 0
    if StringMod then
        local ok, res = pcall(function()
            return StringMod:ToMoney(n)
        end)
        if ok and type(res) == "string" then
            return (res:gsub("^%$", ""))
        end
    end
    return string.format("%.2e", n)
end

local function readPower()
    local p = tonumber(LocalPlayer:GetAttribute("MinePower")) or 0
    return formatShortNumber(p)
end

local function readCash()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local cash = ls and ls:FindFirstChild("Cash")
    return cash and tostring(cash.Value) or "$0"
end

local function readGems()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local ok, text = pcall(function()
        return pg.MineGui.GemsHolder.Body.Row.Amount.Text
    end)
    return (ok and text and text ~= "") and tostring(text) or "0"
end

function TerminalUI.new(props)
    props = props or {}
    local self = setmetatable({}, TerminalUI)

    self._fontRegular = loadMonoFont(props.fontFace, Enum.FontWeight.Regular)
    self._fontBold = loadMonoFont(props.fontFace, Enum.FontWeight.Bold)

    local guiName = props.name or "TerminalHubUI"
    local parentGui = getSafeGuiParent()
    local old = parentGui:FindFirstChild(guiName)
    if old then
        old:Destroy()
    end

    -- ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = guiName
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parentGui
    self._gui = gui

    -- Blackscreen 80% (Transparency 0.2 = ทึบ 80%)
    local blackScreen = Instance.new("Frame")
    blackScreen.Name = "BlackScreen"
    blackScreen.Size = UDim2.fromScale(1, 1)
    blackScreen.Position = UDim2.fromScale(0, 0)
    blackScreen.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    blackScreen.BackgroundTransparency = props.blackTransparency or 0.2
    blackScreen.BorderSizePixel = 0
    blackScreen.Visible = (props.blackScreen ~= false)
    blackScreen.ZIndex = 1
    blackScreen.Parent = gui
    self._blackScreen = blackScreen

    -- กรอบหลัก (Main Frame)
    local main = Instance.new("Frame")
    main.Name = "MainFrame"
    main.ZIndex = 2
    main.Size = props.size or UDim2.fromOffset(460, 560)
    main.Position = props.position or UDim2.new(0.5, -230, 0.5, -280)
    main.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
    main.BackgroundTransparency = 0.05
    main.BorderSizePixel = 0
    main.Parent = gui
    self._main = main

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 10)
    mainCorner.Parent = main

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Color3.fromRGB(48, 54, 70)
    mainStroke.Thickness = 1.2
    mainStroke.Parent = main

    -- แถบ Title Bar
    local topBar = Instance.new("Frame")
    topBar.Name = "TopBar"
    topBar.Size = UDim2.new(1, 0, 0, 38)
    topBar.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
    topBar.BorderSizePixel = 0
    topBar.Parent = main

    local topCorner = Instance.new("UICorner")
    topCorner.CornerRadius = UDim.new(0, 10)
    topCorner.Parent = topBar

    local topFix = Instance.new("Frame")
    topFix.Size = UDim2.new(1, 0, 0, 10)
    topFix.Position = UDim2.new(0, 0, 1, -10)
    topFix.BackgroundColor3 = topBar.BackgroundColor3
    topFix.BorderSizePixel = 0
    topFix.Parent = topBar

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.new(0, 0, 1, -1)
    divider.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
    divider.BorderSizePixel = 0
    divider.Parent = topBar

    -- Title ฝั่งซ้าย
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(0.65, -12, 1, 0)
    titleLabel.Position = UDim2.fromOffset(14, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = self._fontBold
    titleLabel.Text = props.title or "Terminal Hub x My Anime My"
    titleLabel.TextColor3 = Color3.fromRGB(238, 242, 250)
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Parent = topBar
    self._titleLabel = titleLabel

    -- Time ฝั่งขวา
    local timeLabel = Instance.new("TextLabel")
    timeLabel.Name = "Time"
    timeLabel.Size = UDim2.new(0.35, -14, 1, 0)
    timeLabel.Position = UDim2.new(0.65, 0, 0, 0)
    timeLabel.BackgroundTransparency = 1
    timeLabel.FontFace = self._fontRegular
    timeLabel.Text = "Time : 00:00:00"
    timeLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    timeLabel.TextSize = 13
    timeLabel.TextXAlignment = Enum.TextXAlignment.Right
    timeLabel.Parent = topBar
    self._timeLabel = timeLabel

    -- พื้นที่เนื้อหา (Content)
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, 0, 1, -68)
    content.Position = UDim2.fromOffset(0, 38)
    content.BackgroundTransparency = 1
    content.Parent = main
    self._content = content

    local contentPad = Instance.new("UIPadding")
    contentPad.PaddingTop = UDim.new(0, 12)
    contentPad.PaddingBottom = UDim.new(0, 12)
    contentPad.PaddingLeft = UDim.new(0, 14)
    contentPad.PaddingRight = UDim.new(0, 14)
    contentPad.Parent = content

    local contentList = Instance.new("UIListLayout")
    contentList.Padding = UDim.new(0, 10)
    contentList.SortOrder = Enum.SortOrder.LayoutOrder
    contentList.Parent = content

    -- =========================================================
    -- แถวที่ 1: Zone Grid 1–15 (1–7 บน | 8–14 ล่าง | 15 ใหญ่ขวา)
    -- =========================================================
    local zoneGrid = Instance.new("Frame")
    zoneGrid.Name = "ZoneGrid"
    zoneGrid.LayoutOrder = 1
    zoneGrid.Size = UDim2.new(1, 0, 0, 76)
    zoneGrid.BackgroundTransparency = 1
    zoneGrid.Parent = content

    local leftGrid = Instance.new("Frame")
    leftGrid.Name = "LeftGrid"
    leftGrid.Size = UDim2.new(1, -78, 1, 0)
    leftGrid.Position = UDim2.new(0, 0, 0, 0)
    leftGrid.BackgroundTransparency = 1
    leftGrid.Parent = zoneGrid

    local zoneBoxes = {}

    local function createZoneCell(parent, zoneNum, pos, size, textSize)
        local cell = Instance.new("Frame")
        cell.Name = "Zone_" .. zoneNum
        cell.Position = pos
        cell.Size = size
        cell.BackgroundColor3 = Color3.fromRGB(18, 21, 30)
        cell.BorderSizePixel = 0
        cell.ClipsDescendants = true
        cell.Parent = parent

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = cell

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(44, 50, 68)
        stroke.Thickness = 1.1
        stroke.Parent = cell

        local fill = Instance.new("Frame")
        fill.Name = "Fill"
        fill.AnchorPoint = Vector2.new(0, 1)
        fill.Position = UDim2.new(0, 0, 1, 0)
        fill.Size = UDim2.fromScale(1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        fill.BorderSizePixel = 0
        fill.ZIndex = 2
        fill.Parent = cell

        local fillGrad = Instance.new("UIGradient")
        fillGrad.Rotation = 90
        fillGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(74, 222, 128)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 197, 94)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(21, 128, 61)),
        })
        fillGrad.Parent = fill

        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -4, 0.35, 0)
        gloss.Position = UDim2.fromOffset(2, 2)
        gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        gloss.BackgroundTransparency = 0.82
        gloss.BorderSizePixel = 0
        gloss.ZIndex = 3
        gloss.Parent = fill
        local gc = Instance.new("UICorner")
        gc.CornerRadius = UDim.new(0, 4)
        gc.Parent = gloss

        local numLabel = Instance.new("TextLabel")
        numLabel.Size = UDim2.fromScale(1, 1)
        numLabel.BackgroundTransparency = 1
        numLabel.FontFace = self._fontBold
        numLabel.Text = tostring(zoneNum)
        numLabel.TextColor3 = Color3.fromRGB(110, 122, 148)
        numLabel.TextSize = textSize or 14
        numLabel.TextXAlignment = Enum.TextXAlignment.Center
        numLabel.TextYAlignment = Enum.TextYAlignment.Center
        numLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        numLabel.TextStrokeTransparency = 0.4
        numLabel.ZIndex = 4
        numLabel.Parent = cell

        zoneBoxes[zoneNum] = {
            cell = cell,
            stroke = stroke,
            fill = fill,
            fillGrad = fillGrad,
            label = numLabel,
        }
    end

    local rowTop = Instance.new("Frame")
    rowTop.Size = UDim2.new(1, 0, 0, 35)
    rowTop.Position = UDim2.new(0, 0, 0, 0)
    rowTop.BackgroundTransparency = 1
    rowTop.Parent = leftGrid

    local rowBot = Instance.new("Frame")
    rowBot.Size = UDim2.new(1, 0, 0, 35)
    rowBot.Position = UDim2.new(0, 0, 0, 41)
    rowBot.BackgroundTransparency = 1
    rowBot.Parent = leftGrid

    for col = 0, 6 do
        local xScale = col / 7
        local cellSize = UDim2.new(1 / 7, -4, 1, 0)
        local cellPos = UDim2.new(xScale, 2, 0, 0)
        createZoneCell(rowTop, col + 1, cellPos, cellSize, 14)
        createZoneCell(rowBot, col + 8, cellPos, cellSize, 14)
    end

    createZoneCell(
        zoneGrid,
        15,
        UDim2.new(1, -72, 0, 0),
        UDim2.new(0, 72, 1, 0),
        22
    )

    self._zoneBoxes = zoneBoxes

    -- =========================================================
    -- Helper: กล่อง UX แนว Squircle คลีน ๆ
    -- =========================================================
    local function makeIconBox(parent, opts)
        local box = Instance.new("Frame")
        box.Name = opts.name or "Box"
        box.LayoutOrder = opts.order or 0
        box.Position = opts.pos or UDim2.new(0, 0, 0, 0)
        box.Size = opts.size or UDim2.new(0.5, -5, 1, 0)
        box.BackgroundColor3 = Color3.fromRGB(20, 23, 32)
        box.BorderSizePixel = 0
        box.Parent = parent

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 10)
        c.Parent = box

        local s = Instance.new("UIStroke")
        s.Color = Color3.fromRGB(44, 50, 68)
        s.Thickness = 1
        s.Parent = box

        local topCol = opts.gradTop or opts.badgeColor or Color3.fromRGB(250, 175, 20)
        local botCol = opts.gradBottom or shadeColor(topCol, 0.68)

        local iconBg = Instance.new("Frame")
        iconBg.Name = "IconBg"
        iconBg.AnchorPoint = Vector2.new(0.5, 0.5)
        iconBg.Position = UDim2.new(0, 29, 0.5, 0)
        iconBg.Size = UDim2.fromOffset(34, 34)
        iconBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        iconBg.BorderSizePixel = 0
        iconBg.ClipsDescendants = true
        iconBg.Parent = box

        local bgCorner = Instance.new("UICorner")
        bgCorner.CornerRadius = UDim.new(0, 10)
        bgCorner.Parent = iconBg

        local bgGrad = Instance.new("UIGradient")
        bgGrad.Rotation = 90
        bgGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, topCol),
            ColorSequenceKeypoint.new(1.0, botCol),
        })
        bgGrad.Parent = iconBg

        if opts.image then
            local avatar = Instance.new("ImageLabel")
            avatar.Size = UDim2.fromScale(1, 1)
            avatar.BackgroundTransparency = 1
            avatar.Image = opts.image
            avatar.ScaleType = Enum.ScaleType.Crop
            avatar.Parent = iconBg
        else
            local img = Instance.new("ImageLabel")
            img.AnchorPoint = Vector2.new(0.5, 0.5)
            img.Position = UDim2.fromScale(0.5, 0.5)
            img.Size = UDim2.fromOffset(20, 20)
            img.BackgroundTransparency = 1
            img.ScaleType = Enum.ScaleType.Fit
            img.Parent = iconBg

            if not applyLucideIcon(img, opts.lucide, opts.iconColor or Color3.fromRGB(255, 252, 240)) then
                img:Destroy()
                local fallback = Instance.new("TextLabel")
                fallback.Size = UDim2.fromScale(1, 1)
                fallback.BackgroundTransparency = 1
                fallback.FontFace = self._fontBold
                fallback.Text = opts.fallback or "•"
                fallback.TextColor3 = Color3.fromRGB(255, 255, 255)
                fallback.TextSize = 16
                fallback.Parent = iconBg
            end
        end

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -68, 0, 16)
        lbl.Position = UDim2.fromOffset(58, 8)
        lbl.BackgroundTransparency = 1
        lbl.FontFace = self._fontRegular
        lbl.Text = opts.label or ""
        lbl.TextColor3 = Color3.fromRGB(130, 145, 175)
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = box

        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(1, -68, 0, 22)
        val.Position = UDim2.fromOffset(58, 26)
        val.BackgroundTransparency = 1
        val.FontFace = self._fontBold
        val.Text = opts.value or "-"
        val.TextColor3 = opts.valueColor or Color3.fromRGB(238, 242, 250)
        val.TextSize = 15
        val.TextXAlignment = Enum.TextXAlignment.Left
        val.TextTruncate = Enum.TextTruncate.AtEnd
        val.Parent = box

        return val
    end

    local function makeRow(name, order)
        local row = Instance.new("Frame")
        row.Name = name
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 56)
        row.BackgroundTransparency = 1
        row.Parent = content
        return row
    end

    -- =========================================================
    -- แถวที่ 2: STATUS (เต็มแถว)
    -- =========================================================
    self._statusValue = makeIconBox(content, {
        name = "StatusBox",
        order = 2,
        size = UDim2.new(1, 0, 0, 56),
        lucide = "activity",
        gradTop = Color3.fromRGB(56, 189, 248),
        gradBottom = Color3.fromRGB(2, 132, 199),
        iconColor = Color3.fromRGB(240, 249, 255),
        label = "STATUS",
        value = props.status or "Idle",
        valueColor = Color3.fromRGB(56, 189, 248),
    })

    -- =========================================================
    -- แถวที่ 3: Player (ซ้าย) + Power Team (ขวา)
    -- =========================================================
    local row1 = makeRow("Row1", 3)
    local avatarUrl = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=100&h=100", LocalPlayer.UserId)

    self._nameValue = makeIconBox(row1, {
        name = "PlayerBox",
        pos = UDim2.new(0, 0, 0, 0),
        size = UDim2.new(0.5, -5, 1, 0),
        image = avatarUrl,
        gradTop = Color3.fromRGB(129, 140, 248),
        gradBottom = Color3.fromRGB(79, 70, 229),
        label = "PLAYER",
        value = props.playerName or LocalPlayer.Name,
        valueColor = Color3.fromRGB(238, 242, 250),
    })

    self._powerValue = makeIconBox(row1, {
        name = "PowerBox",
        pos = UDim2.new(0.5, 5, 0, 0),
        size = UDim2.new(0.5, -5, 1, 0),
        lucide = "zap",
        gradTop = Color3.fromRGB(251, 191, 36),
        gradBottom = Color3.fromRGB(217, 119, 6),
        iconColor = Color3.fromRGB(255, 251, 235),
        label = "POWER TEAM",
        value = props.power or readPower(),
        valueColor = Color3.fromRGB(251, 191, 36),
    })

    -- =========================================================
    -- แถวที่ 4: Cash (ซ้าย) + Gems สีม่วง (ขวา)
    -- =========================================================
    local row2 = makeRow("Row2", 4)

    self._cashValue = makeIconBox(row2, {
        name = "CashBox",
        pos = UDim2.new(0, 0, 0, 0),
        size = UDim2.new(0.5, -5, 1, 0),
        lucide = "coins",
        gradTop = Color3.fromRGB(52, 211, 153),
        gradBottom = Color3.fromRGB(5, 150, 105),
        iconColor = Color3.fromRGB(240, 255, 248),
        label = "CASH",
        value = props.cash or readCash(),
        valueColor = Color3.fromRGB(64, 215, 130),
    })

    self._gemsValue = makeIconBox(row2, {
        name = "GemsBox",
        pos = UDim2.new(0.5, 5, 0, 0),
        size = UDim2.new(0.5, -5, 1, 0),
        lucide = "gem",
        gradTop = Color3.fromRGB(192, 132, 252),
        gradBottom = Color3.fromRGB(126, 34, 206),
        iconColor = Color3.fromRGB(250, 245, 255),
        label = "GEMS",
        value = props.gems or readGems(),
        valueColor = Color3.fromRGB(192, 132, 252),
    })

    -- =========================================================
    -- แถวที่ 5: TEAM UNITS ใน Slot (M1–M8 แบบ 2x4)
    -- =========================================================
    local unitsWrap = Instance.new("Frame")
    unitsWrap.Name = "UnitsGrid"
    unitsWrap.LayoutOrder = 5
    unitsWrap.Size = UDim2.new(1, 0, 0, 174)
    unitsWrap.BackgroundTransparency = 1
    unitsWrap.Parent = content

    local unitCards = {}
    for i = 1, 8 do
        local col = (i - 1) % 2
        local row = math.floor((i - 1) / 2)

        local card = Instance.new("Frame")
        card.Name = "Slot_M" .. i
        card.Size = UDim2.new(0.5, -4, 0, 39)
        card.Position = UDim2.new(col * 0.5, col == 0 and 0 or 4, 0, row * 45)
        card.BackgroundColor3 = Color3.fromRGB(20, 23, 32)
        card.BorderSizePixel = 0
        card.Parent = unitsWrap

        local cc = Instance.new("UICorner")
        cc.CornerRadius = UDim.new(0, 8)
        cc.Parent = card

        local cs = Instance.new("UIStroke")
        cs.Color = Color3.fromRGB(44, 50, 68)
        cs.Thickness = 1
        cs.Parent = card

        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.fromOffset(29, 29)
        iconBox.Position = UDim2.new(0, 6, 0.5, -14)
        iconBox.BackgroundColor3 = Color3.fromRGB(28, 33, 46)
        iconBox.BorderSizePixel = 0
        iconBox.ClipsDescendants = true
        iconBox.Parent = card

        local ic = Instance.new("UICorner")
        ic.CornerRadius = UDim.new(0, 6)
        ic.Parent = iconBox

        local iconImg = Instance.new("ImageLabel")
        iconImg.Size = UDim2.fromScale(1, 1)
        iconImg.BackgroundTransparency = 1
        iconImg.ScaleType = Enum.ScaleType.Fit
        iconImg.Parent = iconBox

        local slotBadge = Instance.new("TextLabel")
        slotBadge.Size = UDim2.fromScale(1, 1)
        slotBadge.BackgroundTransparency = 1
        slotBadge.FontFace = self._fontBold
        slotBadge.Text = "M" .. i
        slotBadge.TextColor3 = Color3.fromRGB(110, 122, 148)
        slotBadge.TextSize = 11
        slotBadge.Parent = iconBox

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -84, 0, 16)
        nameLbl.Position = UDim2.fromOffset(42, 4)
        nameLbl.BackgroundTransparency = 1
        nameLbl.FontFace = self._fontBold
        nameLbl.Text = "EMPTY"
        nameLbl.TextColor3 = Color3.fromRGB(110, 122, 148)
        nameLbl.TextSize = 11
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.Parent = card

        local lvlLbl = Instance.new("TextLabel")
        lvlLbl.Size = UDim2.fromOffset(38, 16)
        lvlLbl.Position = UDim2.new(1, -44, 0, 4)
        lvlLbl.BackgroundTransparency = 1
        lvlLbl.FontFace = self._fontBold
        lvlLbl.Text = ""
        lvlLbl.TextColor3 = Color3.fromRGB(251, 191, 36)
        lvlLbl.TextSize = 10
        lvlLbl.TextXAlignment = Enum.TextXAlignment.Right
        lvlLbl.Parent = card

        local subLbl = Instance.new("TextLabel")
        subLbl.Size = UDim2.new(1, -48, 0, 14)
        subLbl.Position = UDim2.fromOffset(42, 20)
        subLbl.BackgroundTransparency = 1
        subLbl.FontFace = self._fontRegular
        subLbl.Text = "Slot M" .. i
        subLbl.TextColor3 = Color3.fromRGB(130, 145, 175)
        subLbl.TextSize = 10
        subLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLbl.TextTruncate = Enum.TextTruncate.AtEnd
        subLbl.Parent = card

        unitCards[i] = {
            stroke = cs,
            iconImg = iconImg,
            slotBadge = slotBadge,
            nameLbl = nameLbl,
            lvlLbl = lvlLbl,
            subLbl = subLbl,
        }
    end
    self._unitCards = unitCards

    -- =========================================================
    -- Footer (Hardcoded: Made by Terminal Hub)
    -- =========================================================
    local footer = Instance.new("Frame")
    footer.Name = "Footer"
    footer.Size = UDim2.new(1, 0, 0, 30)
    footer.Position = UDim2.new(0, 0, 1, -30)
    footer.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
    footer.BorderSizePixel = 0
    footer.Parent = main

    local footerCorner = Instance.new("UICorner")
    footerCorner.CornerRadius = UDim.new(0, 10)
    footerCorner.Parent = footer

    local footerFix = Instance.new("Frame")
    footerFix.Size = UDim2.new(1, 0, 0, 10)
    footerFix.Position = UDim2.new(0, 0, 0, 0)
    footerFix.BackgroundColor3 = footer.BackgroundColor3
    footerFix.BorderSizePixel = 0
    footerFix.Parent = footer

    local footerDivider = Instance.new("Frame")
    footerDivider.Size = UDim2.new(1, 0, 0, 1)
    footerDivider.Position = UDim2.new(0, 0, 0, 0)
    footerDivider.BackgroundColor3 = Color3.fromRGB(48, 54, 70)
    footerDivider.BorderSizePixel = 0
    footerDivider.Parent = footer

    local footerLabel = Instance.new("TextLabel")
    footerLabel.Size = UDim2.fromScale(1, 1)
    footerLabel.BackgroundTransparency = 1
    footerLabel.FontFace = self._fontRegular
    footerLabel.Text = "Made by Terminal Hub"
    footerLabel.TextColor3 = Color3.fromRGB(130, 145, 175)
    footerLabel.TextSize = 11
    footerLabel.TextXAlignment = Enum.TextXAlignment.Center
    footerLabel.TextYAlignment = Enum.TextYAlignment.Center
    footerLabel.Parent = footer

    -- ลากหน้าต่างจาก TopBar ได้
    local dragging, dragStart, startPos = false, nil, nil
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- อัปเดต Time + Power + Cash + Gems + Units อัตโนมัติ
    local startedAt = os.clock()
    task.spawn(function()
        while gui.Parent do
            if props.autoTime ~= false then
                timeLabel.Text = "Time : " .. formatElapsed(os.clock() - startedAt)
            end
            if props.autoStats ~= false then
                self._powerValue.Text = readPower()
                self._cashValue.Text = readCash()
                self._gemsValue.Text = readGems()
                if GameStateMod then
                    local okD, d = pcall(GameStateMod.GetData, LocalPlayer)
                    if okD and d and d.MineGame then
                        self:SetUnits(d.MineGame.Holders, d.MineGame.MinerSlots)
                    end
                end
            end
            task.wait(0.5)
        end
    end)

    if props.zone then
        self:SetZoneProgress(props.zone)
    end

    local toggleKeys = {
        [Enum.KeyCode.LeftControl] = true,
        [Enum.KeyCode.RightControl] = true,
        [Enum.KeyCode.LeftAlt] = true,
        [Enum.KeyCode.RightAlt] = true,
    }
    self._toggleConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if toggleKeys[input.KeyCode] and gui.Parent then
            local show = not main.Visible
            main.Visible = show
            blackScreen.Visible = show
        end
    end)

    return self
end

function TerminalUI:SetZoneProgress(p)
    if not self._gui or not self._gui.Parent or type(p) ~= "table" then
        return
    end

    local doneZone = math.clamp(tonumber(p.doneZone) or 0, 0, 15)
    local unlockDone = tonumber(p.unlockDone) or 0
    local unlockTotal = tonumber(p.unlockTotal) or 0
    local pct = (unlockTotal > 0) and math.clamp(unlockDone / unlockTotal, 0, 1) or 0

    local greenCol = Color3.fromRGB(34, 197, 94)
    local activeCol = percentToColor(pct)

    for i = 1, 15 do
        local b = self._zoneBoxes[i]
        if b then
            if i <= doneZone then
                b.fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.0, shadeColor(greenCol, 1.25)),
                    ColorSequenceKeypoint.new(0.5, greenCol),
                    ColorSequenceKeypoint.new(1.0, shadeColor(greenCol, 0.58)),
                })
                b.stroke.Color = Color3.fromRGB(74, 222, 128)
                b.label.TextColor3 = Color3.fromRGB(255, 255, 255)
                TweenService:Create(b.fill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.fromScale(1, 1),
                }):Play()
            elseif i == doneZone + 1 then
                b.fillGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.0, shadeColor(activeCol, 1.25)),
                    ColorSequenceKeypoint.new(0.5, activeCol),
                    ColorSequenceKeypoint.new(1.0, shadeColor(activeCol, 0.58)),
                })
                b.stroke.Color = activeCol
                b.label.TextColor3 = Color3.fromRGB(255, 255, 255)
                TweenService:Create(b.fill, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.fromScale(1, pct),
                }):Play()
            else
                b.stroke.Color = Color3.fromRGB(44, 50, 68)
                b.label.TextColor3 = Color3.fromRGB(95, 108, 134)
                TweenService:Create(b.fill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.fromScale(1, 0),
                }):Play()
            end
        end
    end
end

function TerminalUI:SetUnits(holders, maxSlots)
    if not self._gui or not self._gui.Parent or not self._unitCards then
        return
    end
    holders = holders or {}
    maxSlots = tonumber(maxSlots) or 5

    for i = 1, 8 do
        local c = self._unitCards[i]
        local slotKey = "M" .. i
        local h = holders[slotKey]

        if i > maxSlots then
            c.iconImg.Image = ""
            c.slotBadge.Visible = true
            c.nameLbl.Text = "LOCKED"
            c.nameLbl.TextColor3 = Color3.fromRGB(90, 98, 120)
            c.lvlLbl.Text = ""
            c.subLbl.Text = "Slot " .. slotKey
            c.stroke.Color = Color3.fromRGB(34, 38, 52)
        elseif type(h) == "table" and h.CharName and h.CharName ~= "" then
            c.nameLbl.Text = tostring(h.CharName)
            c.nameLbl.TextColor3 = Color3.fromRGB(238, 242, 250)
            c.lvlLbl.Text = "Lv." .. tostring(h.CharLevel or 1)

            local pick = tostring(h.Pickaxe or "None"):gsub(" Pickaxe$", "")
            c.subLbl.Text = string.format("%s | S:%d M:%d", pick, tonumber(h.CharSpeedLevel) or 1, tonumber(h.CharMineSpeedLevel) or 1)
            c.stroke.Color = Color3.fromRGB(56, 70, 98)

            local itemData = ItemsMod and ItemsMod.GetItemData and ItemsMod.GetItemData(h.CharName)
            local imgId = itemData and itemData.ImageId
            if imgId and tostring(imgId) ~= "" and tostring(imgId) ~= "0" then
                c.iconImg.Image = "rbxassetid://" .. tostring(imgId):gsub("^rbxassetid://", "")
                c.slotBadge.Visible = false
            else
                c.iconImg.Image = ""
                c.slotBadge.Visible = true
            end
        else
            c.iconImg.Image = ""
            c.slotBadge.Visible = true
            c.nameLbl.Text = "EMPTY"
            c.nameLbl.TextColor3 = Color3.fromRGB(110, 122, 148)
            c.lvlLbl.Text = ""
            c.subLbl.Text = "Slot " .. slotKey
            c.stroke.Color = Color3.fromRGB(44, 50, 68)
        end
    end
end

function TerminalUI:SetStatus(text, color)
    if self._statusValue then
        self._statusValue.Text = tostring(text)
        if color then
            self._statusValue.TextColor3 = color
        end
    end
end

function TerminalUI:SetPlayerName(name)
    if self._nameValue then self._nameValue.Text = tostring(name) end
end

function TerminalUI:SetPower(powerText)
    if self._powerValue then self._powerValue.Text = tostring(powerText) end
end

function TerminalUI:SetCash(cashText)
    if self._cashValue then self._cashValue.Text = tostring(cashText) end
end

function TerminalUI:SetGems(gemsText)
    if self._gemsValue then self._gemsValue.Text = tostring(gemsText) end
end

function TerminalUI:SetTitle(text)
    if self._titleLabel then self._titleLabel.Text = tostring(text) end
end

function TerminalUI:SetTime(text)
    if self._timeLabel then self._timeLabel.Text = "Time : " .. tostring(text) end
end

function TerminalUI:SetBlackScreen(visible, transparency)
    if self._blackScreen then
        self._blackScreen.Visible = visible
        if transparency ~= nil then
            self._blackScreen.BackgroundTransparency = transparency
        end
    end
end

function TerminalUI:Destroy()
    if self._toggleConn then
        self._toggleConn:Disconnect()
        self._toggleConn = nil
    end
    if self._gui then
        self._gui:Destroy()
    end
end

return TerminalUI
