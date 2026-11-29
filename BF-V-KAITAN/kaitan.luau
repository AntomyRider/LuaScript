if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Rep = game:GetService("ReplicatedStorage")
local Workspace = game:WaitForChild("Workspace")
local Modules = Rep:WaitForChild("Modules")
local Net = Modules:WaitForChild("Net")
local Remotes = Rep:WaitForChild("Remotes")
local World = Workspace:WaitForChild("_WorldOrigin")
local EnemiesWorld = World:WaitForChild("EnemySpawns")
local EnemiesWork = Workspace:WaitForChild("Enemies")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local RgAttack = Net:WaitForChild("RE/RegisterAttack")

local QuestModules = require(Rep:WaitForChild("Quests"))
local ItemReplicationService = require(Rep.ItemReplicationService)
local ItemConfig = require(Rep.ItemConfig)
local Keys = require(Rep.ItemReplicationService.KEYS)


local CommF = Remotes:WaitForChild("CommF_")
local Gacha = Net:WaitForChild("RF/GachaNetworkRF") 
local BonusEvent = Remotes:WaitForChild("BonusMomentsRemoteFunction")
local Redeem = Remotes:WaitForChild("Redeem")


getgenv().BF_Config = {
    ["Sword"] = {
        ["Saber"] = true,
        ["Cursed Dual Katana"] = true,
        ["Hallow Scythe"] = false,
    },
    ["Fruits"] = {
        ["Eat"] = {
            "Light-Light",
            "Ice-Ice",
            "Magma-Magma"
        },
        ["Lock"] = {
            "Kitsune-Kitsune",
            "Tiger-Tiger",
            "Control-Control",
            "Yeti"
        }
    },
    ["Mastery"] = {
        ["Sword"] = {
            "Saber",
            "Cursed Dual Katana"
        },
        ["Devil Fruit"] = true,
    }
}


local CacheTable = {}

local Code = {
	"EASTEREXP", "fudd10", "fudd10_V2", "Chandler", "BIGNEWS", "KITT_RESET",
	"Sub2UncleKizaru", "SUB2GAMERROBOT_RESET1", "Sub2Fer999", "Enyu_is_Pro",
	"JCWK", "StarcodeHEO", "MagicBUS", "KittGaming", "Sub2CaptainMaui",
	"Sub2OfficialNoobie", "TheGreatAce", "Sub2NoobMaster123", "Sub2Daigrock",
	"Axiore", "StrawHatMaine", "TantaiGaming", "Bluxxy", "SUB2GAMERROBOT_EXP1"
}

local Worlds = {
    {
        Name = "Main",
        Position = 1,
        PlaceId = 2753915549,
        Remote = "TravelMain"
    },
    {
        Name = "Dressrosa",
        Position = 2,
        PlaceId = { 79091703265657, 4442272183 },
        Remote = "TravelDressrosa"
    },
    {
        Name = "Zou",
        Position = 3,
        PlaceId = { 7449423635, 100117331123089 },
        Remote = "TravelZou"
    }
}

local ValidRaids = {
    Flame = true, Ice = true, Quake = true, Light = true,
    Dark = true, Spider = true, Rumble = true, Magma = true,
    Buddha = true, Sand = true, Phoenix = true, Dough = true,
}

local RaidConfig = {
    [2] = { Island = "Hot and Cold", RaidFolder = "CircleIsland" },
    [3] = { Island = "Castle on the Sea", RaidFolder = "Boat Castle" },
}

local FightingStyle = {
    {
		Name = "Black Leg",
		Cost = 150000,
		Mastery = 400,
		Remote = "BuyBlackLeg",
		Position = {
			[1] = Vector3.new(-990.72699, 26.0279999, 4025.68701),
			[2] = Vector3.new(-4752.43213, 33.9298477, -4848.03906),
			[3] = Vector3.new(-5045.60205, 370.010986, -3182.30493),
		},
	},
	{
		Name = "Electro",
		Cost = 500000,
		Mastery = 400,
		Remote = "BuyElectro",
		Position = {
			[1] = Vector3.new(-4628.8877, 12.1299286, -355.717773),
			[2] = Vector3.new(-4866.15039, 33.9298477, -4767.10254),
			[3] = Vector3.new(-4996.05176, 313.213959, -3201.82373),
		},
	},
	{
		Name = "Fishman Karate",
		Cost = 750000,
		Mastery = 400,
		Remote = "BuyFishmanKarate",
		Position = {
			[1] = Vector3.new(61715.2344, 52.9986725, 871.929199),
			[2] = Vector3.new(-4957.67041, 35.9498367, -4665.59961),
			[3] = Vector3.new(-5023.90918, 371.029999, -3191.45752),
		},
	},
    {
        Name = "Dragon Claw",
        Cost = 0,
        Fragment = 1500,
        Mastery = 400,
        Remote = "BlackbeardReward",
        args = {"DragonClaw", "2"},
        Position = {
            [2] = Vector3.new(699.028992, 185.660995, 654.89502),
            [3] = Vector3.new(-4981.16211, 370.010986, -3208.33887),
        },
    },
	{
		Name = "Superhuman",
		Cost = 300000,
		Mastery = 400,
		Remote = "BuySuperhuman",
		Position = {
			[2] = Vector3.new(1377.125, 246.542007, -5189.95117),
			[3] = Vector3.new(-4981.16211, 370.010986, -3208.33887),
		},
	},
	{
		Name = "Death Step",
		Cost = 2500000,
		Fragment = 5000,
		Mastery = 400,
		Remote = "BuyDeathStep",
		Position = {
			[2] = Vector3.new(6356.47217, 296.100006, -6762.771),
			[3] = Vector3.new(-4999.23047, 314.014496, -3221.57227),
		},
	},
	{
		Name = "Sharkman Karate",
		Cost = 2500000,
		Fragment = 5000,
		Mastery = 400,
		Remote = "BuySharkmanKarate",
		Position = {
			[2] = Vector3.new(-2599.62183, 238.198334, -10315.998),
			[3] = Vector3.new(-4971.20605, 313.886932, -3223.0791),
		},
	},
	{
		Name = "Dragon Talon",
		Cost = 3000000,
		Fragment = 5000,
		Mastery = 400,
		Remote = "BuyDragonTalon",
		Position = {
			[3] = Vector3.new(5661.89795, 1210.87695, 863.176025),
		},
	},
}

local SaveFile = "BF-" .. Player.Name .. ".json"
local SaveTable = {}
if isfile and readfile and isfile(SaveFile) then
    local Ok, Data = pcall(HttpService.JSONDecode, HttpService, readfile(SaveFile))
    if Ok and type(Data) == "table" then SaveTable = Data end
end

local function SaveGame(key, value)
    if key == nil then
        table.clear(SaveTable)
    else
        if type(value) ~= "table" and SaveTable[key] == value then return value end
        SaveTable[key] = value
    end
    if writefile then
        pcall(writefile, SaveFile, HttpService:JSONEncode(SaveTable))
    end
    return value
end

local function GetSave(key, default)
    if key == nil then return SaveTable end
    if SaveTable[key] == nil then return default end
    return SaveTable[key]
end

local function IsReady()
    local Plr = Players.LocalPlayer
    if not Plr or Plr.Team == nil then return false end -- รอจนกว่าจะเลือกทีมแล้ว
    local Char = Plr.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
    local Data = Plr:FindFirstChild("Data")
    return Root ~= nil
        and Hum ~= nil and Hum.Health > 0
        and Data ~= nil and Data:FindFirstChild("Level") ~= nil
        and Plr:FindFirstChild("Backpack") ~= nil
        and Plr:FindFirstChild("PlayerGui") ~= nil
end

local function WaitReady(timeout)
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
    local Start = os.clock()
    while not IsReady() do
        if timeout and (os.clock() - Start) >= timeout then
            return false
        end
        task.wait(0.2)
    end
    return true
end

local function RedeemCode()
    if GetSave("RedeemDone") then return false end
    SaveGame("RedeemDone", true)
    task.spawn(function()
        for _, v in ipairs(Code) do
            pcall(Redeem.InvokeServer, Redeem, v)
        end
    end)
    return false
end

local function AddStat()
    local Point = Player.Data:FindFirstChild("Points")
    local Stats = Player.Data:FindFirstChild("Stats")
    if not Point or not Stats or Point.Value <= 0 then return end

    if Stats.Melee.Level.Value < 2800 then
        CommF:InvokeServer("AddPoint", "Melee", Point.Value)
    elseif Stats.Defense.Level.Value < 2800 then
        CommF:InvokeServer("AddPoint", "Defense", Point.Value)
    elseif Stats.Sword.Level.Value < 1405 then
        CommF:InvokeServer("AddPoint", "Sword", Point.Value)
    elseif Stats:FindFirstChild("Demon Fruit").Level.Value < 1405 then
        CommF:InvokeServer("AddPoint", "Demon Fruit", Point.Value)
    end
end

local function Cache(key, value, ttl)
    if key == nil then table.clear(CacheTable) return end
    local Data = CacheTable[key]
    local Valid = Data ~= nil
        and (not Data.Expire or os.clock() < Data.Expire)
        and (not Data.HasParent or Data.Value.Parent ~= nil)
    if type(value) == "function" then
        if Valid then return Data.Value end
        local Result = value()
        if Result ~= nil then
            CacheTable[key] = {
                Value = Result,
                Expire = ttl and os.clock() + ttl or nil,
                HasParent = typeof(Result) == "Instance" and Result.Parent ~= nil
            }
        end
        return Result
    end
    if value ~= nil then
        CacheTable[key] = {
            Value = value,
            Expire = ttl and os.clock() + ttl or nil,
            HasParent = typeof(value) == "Instance" and value.Parent ~= nil
        }
        return value
    end
    if Valid then return Data.Value end
    CacheTable[key] = nil
    return nil
end

local function GetInventory(name)
    local Inv = Cache("Inventory", function()
        local Inventory = {}
        local Items = ItemReplicationService:GetItems(Keys.QUANTITY)
        if not Items then return Inventory end
        for _, item in pairs(Items) do
            if item.Value <= 0 then continue end
            local success, config = pcall(function()
                return ItemConfig.match(item.ItemId):unwrap()
            end)
            if not success then continue end
            local ItemName = config.Index.DebugLabel:match("^(.-)%s*%[")
                or config.Index.DebugLabel
            Inventory[ItemName] = (Inventory[ItemName] or 0) + item.Value
        end
        return Inventory
    end, 0.5)
    if name then return Inv[name] end
    return Inv
end

local function GetMastery(name)
    local Mastery = Cache("Mastery", function()
        local Result = {}
        local Items = ItemReplicationService:GetItems(Keys.MASTERY)
        for _, item in pairs(Items or {}) do
            local success, config = pcall(function()
                return ItemConfig.match(item.ItemId):unwrap()
            end)
            if not success then continue end
            local ItemName = config.Index.DebugLabel:match("^(.-)%s*%[")
                or config.Index.DebugLabel
            Result[ItemName] = item.Value
        end
        return Result
    end, 0.5)
    if name then return Mastery[name] or 0 end
    return Mastery
end

local function GetWorlds()
    for i, v in pairs(Worlds) do
        if type(v.PlaceId) == "number" then
            if v.PlaceId == game.PlaceId then
                return v, v.Position
            end
        elseif type(v.PlaceId) == "table" then
            for _, PlaceId in pairs(v.PlaceId) do
                if PlaceId == game.PlaceId then
                    return v, v.Position
                end
            end
        end
    end
    return nil
end

local function GetFightingStyle(name)
    local World, WorldPosition = GetWorlds()
    if not World then return nil end
    for i, v in pairs(FightingStyle) do
        if v.Name == name then
            return v, v.Position[WorldPosition], World
        end
    end

    return nil
end

local function UseHaki()
    local Char = Player.Character
    if Char and not Char:FindFirstChild("HasBuso") then
        CommF:InvokeServer("Buso")
    end
end

local function LeftClick(times)
	for _ = 1, times or 1 do
		VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
		task.wait(0.05)
		VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
		task.wait(0.1)
	end
end

local function CleanText(text)
    if type(text) ~= "string" then text = tostring(text) end
    return (text:gsub("%s*%[Lv%.%s*%d+%]", ""))
end

local function NoClip(enabled)
    if enabled == false then
        local Conn = Cache("NoClipConn")
        if Conn then
            Conn:Disconnect()
            CacheTable["NoClipConn"] = nil
        end
        local Char = Player.Character
        if Char then
            for i, v in ipairs(Char:GetChildren()) do
                if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
                    v.CanCollide = true
                end
            end
        end
        return false
    end
    local Conn = Cache("NoClipConn")
    if not Conn or not Conn.Connected then
        Conn = RunService.Stepped:Connect(function()
            local Char = Player.Character
            if not Char then return end
            for i, v in ipairs(Char:GetChildren()) do
                if v:IsA("BasePart") and v.CanCollide then
                    v.CanCollide = false
                end
            end
        end)
        Cache("NoClipConn", Conn)
    end
    return true
end

local function FireRemote(...)
    local Key = "CommF_" .. tostring((...))
    if Cache(Key) then return false end
    Cache(Key, true, 0.3)
    task.spawn(pcall, CommF.InvokeServer, CommF, ...)
    return true
end

local function Locations(name)  
    local location = World:FindFirstChild("Locations")
    for _,v in ipairs(location:GetChildren()) do
        if v.Name == name and v:IsA("BasePart") then
            return v.CFrame
        end
    end 
    return nil
end

local function HitGC()
	for _, tbl in ipairs(getgc(true)) do
		if typeof(tbl) ~= "table" then continue end
		local event = rawget(tbl, "RegisterHitEvent")
		if typeof(event) == "table" and typeof(rawget(event, "FireServer")) == "function" then
			return event
		end
	end
end

local function EquipItem(target)
    local Char = Player.Character
    local Hum = Char and Char:FindFirstChildOfClass("Humanoid")
    local Backpack = Player:FindFirstChild("Backpack")
    if not Char or not Hum or not Backpack then return false end
    target = target or "Melee"
    if typeof(target) == "Instance" then
        if not target:IsA("Tool") or not target.Parent then return false end
        if target.Parent ~= Char then
            Hum:EquipTool(target)
        end
        return target
    end
    for i, v in ipairs(Char:GetChildren()) do
        if v:IsA("Tool") and (v.ToolTip == target or v.Name == target) then
            return v
        end
    end
    for i, v in ipairs(Backpack:GetChildren()) do
        if v:IsA("Tool") and (v.ToolTip == target or v.Name == target) then
            Hum:EquipTool(v)
            return v
        end
    end

    return false
end

local function UltraAtk()
    local Char = Player.Character
    local Hrp = Char and Char:FindFirstChild("HumanoidRootPart")
	if not Hrp then return false end

	local HitRemote = Cache("hitEvent", HitGC)
	if not HitRemote then return false end

	local Hits, First = {}, nil
	for _, v in ipairs(EnemiesWork:GetChildren()) do
		local Hum = v:FindFirstChildOfClass("Humanoid")
		local RootEnemies = v:FindFirstChild("HumanoidRootPart")
		if Hum and RootEnemies and Hum.Health > 0 and (RootEnemies.Position - Hrp.Position).Magnitude <= 60 then
			local Part = v:FindFirstChild("Head") or RootEnemies
			table.insert(Hits, {v, Part})
			First = First or Part
		end
	end
	if not First then return false end

	RgAttack:FireServer(0)
	HitRemote:FireServer(First, Hits)
	return true
end

local function ResolvePath(target, depth)
    if target == nil then return false end
    depth = (depth or 0) + 1
    if depth > 5 then return false end
    local Type = typeof(target)
    if Type == "CFrame" then return target end
    if Type == "Vector3" then return CFrame.new(target) end
    if Type == "RaycastResult" then return CFrame.new(target.Position) end
    if Type == "function" then return ResolvePath(target(), depth) end
    if Type == "Instance" then
        if target:IsA("BasePart") then return target.CFrame end
        if target:IsA("Attachment") then return target.WorldCFrame end
        if target:IsA("CFrameValue") then return target.Value end
        if target:IsA("Vector3Value") then return CFrame.new(target.Value) end
        if target:IsA("ObjectValue") then return ResolvePath(target.Value, depth) end
        if target:IsA("Player") then return ResolvePath(target.Character, depth) end
        if target:IsA("Humanoid") then
            if target.RootPart then return target.RootPart.CFrame end
            return ResolvePath(target.Parent, depth)
        end
        if target:IsA("Model") then
            local Root = target:FindFirstChild("HumanoidRootPart")
            if Root then return Root.CFrame end
            if target.PrimaryPart then return target.PrimaryPart.CFrame end
            return target:GetPivot()
        end
        if target:IsA("Tool") then
            local Handle = target:FindFirstChild("Handle")
            if Handle then return Handle.CFrame end
        end
        if target:IsA("PVInstance") then return target:GetPivot() end
    end
    if Type == "string" then
        local Name = CleanText(target)
        for i, v in ipairs(EnemiesWork:GetChildren()) do
            if CleanText(v.Name) == Name then
                local Hum = v:FindFirstChildOfClass("Humanoid")
                if not Hum or Hum.Health > 0 then
                    local Cf = ResolvePath(v, depth)
                    if Cf then return Cf end
                end
            end
        end
        for i, v in ipairs(EnemiesWorld:GetChildren()) do
            if CleanText(v.Name) == Name then
                local Cf = ResolvePath(v, depth)
                if Cf then return Cf end
            end
        end
        local Plr = Players:FindFirstChild(target)
        if Plr then return ResolvePath(Plr, depth) end
        local Found = Workspace:FindFirstChild(target, true)
        if Found then return ResolvePath(Found, depth) end
    end
    if Type == "table" then
        if target.CFrame then return ResolvePath(target.CFrame, depth) end
        if target.Position then return ResolvePath(target.Position, depth) end
        if target.Target then return ResolvePath(target.Target, depth) end
        local X = target.X or target.x or target[1]
        local Y = target.Y or target.y or target[2]
        local Z = target.Z or target.z or target[3]
        if type(X) == "number" and type(Y) == "number" and type(Z) == "number" then
            return CFrame.new(X, Y, Z)
        end
    end
    return false
end

local function MoveTo(target, speed, offset, yield)
    local Char = Player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not target then
        local Conn = Cache("MoveConn")
        if Conn then
            Conn:Disconnect()
            CacheTable["MoveConn"] = nil
        end
        CacheTable["MoveState"] = nil
        local Hold = Root and Root:FindFirstChild("MoveHold")
        if Hold then Hold:Destroy() end
        return false
    end
    if not Root then return false end
    if type(speed) == "boolean" then
        yield = speed
        speed = nil
    end
    if type(offset) == "number" then offset = Vector3.new(0, offset, 0) end
    local InitCf = ResolvePath(target)
    if not InitCf then return false end
    local InitPos = InitCf.Position
    if typeof(offset) == "Vector3" then InitPos = InitPos + offset end
    if typeof(offset) == "CFrame" then InitPos = (CFrame.new(InitPos) * offset).Position end
    local State = {
        Target = target,
        Speed = speed or 150,
        Offset = offset,
        Arrived = (Root.Position - InitPos).Magnitude < 5
    }
    Cache("MoveState", State)
    local Conn = Cache("MoveConn")
    if not Conn or not Conn.Connected then
        Conn = RunService.Heartbeat:Connect(function(dt)
            local MoveState = Cache("MoveState")
            if not MoveState then MoveTo(false) return end
            local CurChar = Player.Character
            local CurRoot = CurChar and CurChar:FindFirstChild("HumanoidRootPart")
            if not CurRoot then return end
            local Hold = CurRoot:FindFirstChild("MoveHold")
            if not Hold then
                Hold = Instance.new("BodyVelocity")
                Hold.Name = "MoveHold"
                Hold.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                Hold.Velocity = Vector3.zero
                Hold.P = 1e4
                Hold.Parent = CurRoot
            end
            CurRoot.AssemblyLinearVelocity = Vector3.zero
            CurRoot.AssemblyAngularVelocity = Vector3.zero
            local TargetCf = ResolvePath(MoveState.Target)
            if not TargetCf then return end
            local GoalCf = CFrame.new(TargetCf.Position)
            if typeof(MoveState.Offset) == "Vector3" then GoalCf = GoalCf + MoveState.Offset end
            if typeof(MoveState.Offset) == "CFrame" then GoalCf = GoalCf * MoveState.Offset end
            local Pos = CurRoot.Position
            local Diff = GoalCf.Position - Pos
            local Dist = Diff.Magnitude
            local Step = MoveState.Speed * dt
            if MoveState.Speed <= 0 or Dist <= Step or Dist < 3 then
                CurRoot.CFrame = GoalCf
                MoveState.Arrived = true
            else
                CurRoot.CFrame = CFrame.new(Pos + Diff.Unit * Step) * GoalCf.Rotation
                MoveState.Arrived = Dist < 5
            end
        end)
        Cache("MoveConn", Conn)
    end
    if yield then
        while Cache("MoveState") == State do
            if State.Arrived then return true end
            local CurChar = Player.Character
            local CurRoot = CurChar and CurChar:FindFirstChild("HumanoidRootPart")
            if not CurRoot or not ResolvePath(State.Target) then return false end
            task.wait()
        end
        return false
    end
    return State.Arrived
end

local function IsAlive(target)
    if typeof(target) ~= "Instance" then return false end
    if target:IsA("Player") then target = target.Character end
    if not target or not target.Parent then return false end
    local Hum = target:FindFirstChildOfClass("Humanoid")
    local Root = target:FindFirstChild("HumanoidRootPart")
    return Hum ~= nil and Root ~= nil and Hum.Health > 0
end

local function LockMove(target, cf)
    if not IsAlive(target) then return false end
    local Root = target:FindFirstChild("HumanoidRootPart")
    local Hum = target:FindFirstChildOfClass("Humanoid")
    if isnetworkowner and not isnetworkowner(Root) then return false end
    local LockCf = ResolvePath(cf) or Root.CFrame
    Hum.WalkSpeed = 0
    Hum.JumpPower = 0
    Hum.AutoRotate = false
    Root.AssemblyLinearVelocity = Vector3.zero
    Root.AssemblyAngularVelocity = Vector3.zero
    for i, v in ipairs(target:GetChildren()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local Hold = Root:FindFirstChild("LockHold")
    if not Hold then
        Hold = Instance.new("BodyVelocity")
        Hold.Name = "LockHold"
        Hold.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        Hold.Velocity = Vector3.zero
        Hold.P = 1e4
        Hold.Parent = Root
    end
    Root.CFrame = CFrame.new(LockCf.Position)
    return true
end

local function BringMonster(pos, target, range, spacing)
    if not pos then
        local Conn = Cache("BringConn")
        if Conn then
            Conn:Disconnect()
            CacheTable["BringConn"] = nil
        end
        CacheTable["BringState"] = nil
        return false
    end
    local AnchorCf = ResolvePath(pos)
    if not AnchorCf then return false end
    local State = {
        Pos = AnchorCf.Position,
        Target = target,
        Range = range or 300,
        Spacing = spacing or 1.5
    }
    Cache("BringState", State)
    local Conn = Cache("BringConn")
    if not Conn or not Conn.Connected then
        Conn = RunService.Stepped:Connect(function()
            local BringState = Cache("BringState")
            if not BringState then BringMonster(false) return end
            local CenterPos = BringState.Pos
            local Target = BringState.Target
            if typeof(Target) == "Instance" then
                if IsAlive(Target) then
                    LockMove(Target, CFrame.new(CenterPos))
                end
                return
            end
            local Name = type(Target) == "string" and CleanText(Target) or nil
            local List = {}
            for i, v in ipairs(EnemiesWork:GetChildren()) do
                if IsAlive(v) and (not Name or CleanText(v.Name) == Name) then
                    local Root = v.HumanoidRootPart
                    if (Root.Position - CenterPos).Magnitude <= BringState.Range then
                        if not isnetworkowner or isnetworkowner(Root) then
                            table.insert(List, v)
                        end
                    end
                end
            end
            local Count = #List
            for i, v in ipairs(List) do
                local Offset = Vector3.zero
                if i > 1 then
                    local Angle = (i - 2) * (math.pi * 2 / (Count - 1))
                    Offset = Vector3.new(math.cos(Angle) * BringState.Spacing, 0, math.sin(Angle) * BringState.Spacing)
                end
                LockMove(v, CFrame.new(CenterPos + Offset))
            end
        end)
        Cache("BringConn", Conn)
    end
    return true
end

local function GetSpawnPoint(name)
    if not name then return false end
    local CleanName = CleanText(name)
    return Cache("Spawn_" .. CleanName, function()
        for i, v in ipairs(EnemiesWorld:GetChildren()) do
            if CleanText(v.Name) == CleanName then
                return ResolvePath(v)
            end
        end
        return false
    end)
end

local function FindMonster(name, nearOnly, maxDist)
    local Char = Player.Character
    local Hrp = Char and Char:FindFirstChild("HumanoidRootPart")
    local CleanName = type(name) == "string" and CleanText(name) or nil
    local Nearest, MinDist = false, maxDist or math.huge
    for i, v in ipairs(EnemiesWork:GetChildren()) do
        if IsAlive(v) and (not CleanName or CleanText(v.Name) == CleanName) then
            local Dist = Hrp and (v.HumanoidRootPart.Position - Hrp.Position).Magnitude or 0
            if Dist < MinDist then
                MinDist = Dist
                Nearest = v
            end
        end
    end
    if Nearest then return Nearest, "Work" end
    if nearOnly or not CleanName then return false end
    for i, v in ipairs(Rep:GetChildren()) do
        if IsAlive(v) and CleanText(v.Name) == CleanName then
            return ResolvePath(v), "Rep"
        end
    end
    local SpawnCf = GetSpawnPoint(CleanName)
    if SpawnCf then return SpawnCf, "Spawn" end
    return false
end

local function FlipResolver()
    local State = Cache("FlipState")
    if not State then return false end
    local Target = State.Target
    if typeof(Target) == "Instance" and (Target:IsA("Player") or (Target:IsA("Model") and Target:FindFirstChildOfClass("Humanoid"))) then
        if not IsAlive(Target) then return false end
    end
    local TargetCf = ResolvePath(Target)
    if not TargetCf then return false end
    local Angle = os.clock() * State.SpinSpeed
    local Offset = Vector3.new(
        math.cos(Angle) * State.Radius,
        State.Height,
        math.sin(Angle) * State.Radius
    )
    return CFrame.new(TargetCf.Position + Offset)
end

local function FlipFlap(target, height, radius, spinSpeed, speed)
    if not target then
        CacheTable["FlipState"] = nil
        local MoveState = Cache("MoveState")
        if MoveState and MoveState.Target == FlipResolver then
            MoveTo(false)
        end
        return false
    end
    local Radius = radius or 20
    local SpinSpeed = spinSpeed or 5
    local MoveSpeed = math.max(speed or 250, Radius * SpinSpeed * 1.5)
    local State = Cache("FlipState")
    if State then
        State.Target = target
        State.Height = height or 40
        State.Radius = Radius
        State.SpinSpeed = SpinSpeed
        State.Speed = MoveSpeed
    else
        State = {
            Target = target,
            Height = height or 40,
            Radius = Radius,
            SpinSpeed = SpinSpeed,
            Speed = MoveSpeed
        }
        Cache("FlipState", State)
    end
    local MoveState = Cache("MoveState")
    local MoveConn = Cache("MoveConn")
    if MoveState and MoveState.Target == FlipResolver and MoveConn and MoveConn.Connected then
        MoveState.Speed = MoveSpeed
        return true
    end
    return MoveTo(FlipResolver, MoveSpeed)
end

local function HuntMonster(target, bring, flipFlap, near)
    local Offset = Vector3.new(0, 40, 0)
    local SpawnSpeed = 140
    local FarmSpeed = 250
    bring = bring == true
    flipFlap = flipFlap == true
    local NearMode = near == true or type(near) == "number" or target == "near" or target == nil
    local MaxDist = type(near) == "number" and near or nil
    local Name = (type(target) == "string" and target ~= "near") and CleanText(target) or nil
    local Current = false
    if typeof(target) == "Instance" then
        Current = IsAlive(target) and target or false
    else
        local Found, Source = FindMonster(Name, NearMode, MaxDist)
        if Source == "Work" then
            Current = Found
        elseif not NearMode and Source == "Rep" then
            FlipFlap(false)
            BringMonster(false)
            if MoveTo(Found, SpawnSpeed, Offset, true) then
                for i = 1, 10 do
                    local Loaded, NewSource = FindMonster(Name)
                    if NewSource == "Work" then Current = Loaded break end
                    task.wait(0.1)
                end
            end
        elseif not NearMode and Source == "Spawn" then
            FlipFlap(false)
            BringMonster(false)
            MoveTo(Found, SpawnSpeed, Offset)
            return false
        end
    end
    if not Current then
        FlipFlap(false)
        BringMonster(false)
        return false
    end
    local AnchorCf = CFrame.new(Current.HumanoidRootPart.Position)
    local HuntId = {}
    Cache("HuntId", HuntId)
    Cache("HuntTarget", Current)
    local BringTarget = Name
    if not BringTarget and not NearMode then
        BringTarget = Current.Name
    end
    while Cache("HuntId") == HuntId and IsAlive(Current) do
        local Char = Player.Character
        local Hrp = Char and Char:FindFirstChild("HumanoidRootPart")
        local EnemyRoot = Current:FindFirstChild("HumanoidRootPart")
        if not Hrp or not EnemyRoot or not IsAlive(Char) then break end
        if (EnemyRoot.Position - AnchorCf.Position).Magnitude > 25 and isnetworkowner and not isnetworkowner(EnemyRoot) then
            AnchorCf = CFrame.new(EnemyRoot.Position)
        end
        UseHaki()
        EquipItem("Melee")
        local Dist = (EnemyRoot.Position - Hrp.Position).Magnitude
        if Dist > 800 then
            FlipFlap(false)
            MoveTo(AnchorCf, SpawnSpeed, Offset)
        else
            if flipFlap then
                FlipFlap(AnchorCf, 40, 20, 5, FarmSpeed)
            else
                MoveTo(AnchorCf, FarmSpeed, Offset)
            end
            if bring then
                BringMonster(AnchorCf, BringTarget)
            else
                BringMonster(AnchorCf, Current, 0)
            end
            UltraAtk()
        end
        task.wait(0.1)
    end
    FlipFlap(false)
    BringMonster(false)
    CacheTable["HuntTarget"] = nil
    return not IsAlive(Current)
end

local function CheckQuest()
    local PlayerGui = Player:WaitForChild("PlayerGui")
    local QuestGui = PlayerGui:FindFirstChild("QuestWindow")
    if not QuestGui then
        local Tracked = PlayerGui:FindFirstChild("TrackedQuestFrame")
        QuestGui = Tracked and Tracked:FindFirstChild("Frame")
    end
    if not QuestGui or not QuestGui.Visible then
        return false
    end

    return true
end

local function GetQuest()
    return Cache("QuestList", function()
        local Result = {}
        for QuestName, i in pairs(QuestModules) do
            if type(i) == "table" then
                for Method, v in pairs(i) do
                    if type(v) == "table" and v.Task then
                        local MonsterName, Count = next(v.Task)
                        table.insert(Result, {
                            Name = QuestName,
                            Method = Method,
                            LevelReq = v.LevelReq,
                            Mon = v.Task,
                            MonsterName = CleanText(MonsterName),
                            Count = Count,
                            Boss = Count == 1
                        })
                    end
                end
            end
        end
        return Result
    end)
end

local function SmartQuest()
    local Quest = GetQuest()
    local Level = Player.Data.Level.Value
    local Team = Player.Team and Player.Team.Name
    local Best, Fallback = false, false
    for i, v in pairs(Quest) do
        if not (Team == "Pirates" and v.Name == "MarineQuest") and Level >= v.LevelReq then
            if not Best or v.LevelReq > Best.LevelReq then
                Best = v
            end
            if not v.Boss and (not Fallback or v.LevelReq > Fallback.LevelReq) then
                Fallback = v
            end
        end
    end
    if not Best then return false end
    if not Best.Boss then return Best end
    for i, v in ipairs(EnemiesWork:GetChildren()) do
        if CleanText(v.Name) == Best.MonsterName and IsAlive(v) then
            return Best
        end
    end
    local Lower = false
    for i, v in pairs(Quest) do
        if v.Name == Best.Name and v.Method < Best.Method and not v.Boss and Level >= v.LevelReq then
            if not Lower or v.Method > Lower.Method then
                Lower = v
            end
        end
    end
    return Lower or Fallback or Best
end

local function AcceptQuest()
    local Best = SmartQuest()
    if not Best then return false end
    CommF:InvokeServer("StartQuest", Best.Name, Best.Method)
    return Best
end

local function PrisonerQuest()
	BonusEvent:InvokeServer("Escape from Alcatraz", "Provoke", "Raft")
	BonusEvent:InvokeServer("Escape from Alcatraz", "Provoke", "Digger")
	BonusEvent:InvokeServer("Escape from Alcatraz", "Provoke", "Puncher")
end

local function FishmanQuest()
    if Cache("Underwater") then return false end
    MoveTo(Vector3.new(3913.20605, 2.61119699, -1873.93225), true)
    MoveTo(false)
    CommF:InvokeServer("requestEntrance", Vector3.new(61163.8515625, 11.680007934570312, 1819.7840576171875))
    Cache("Underwater", true)
    return false
end

local function ShipQuest()
    if Cache("Ship") then return false end
    MoveTo(Vector3.new(-6507.26465, 83.5011978, -130.90686), true)
    MoveTo(false)
    CommF:InvokeServer("requestEntrance", Vector3.new(923.2130126953125, 126.97599792480469, 32852.83203125))
    task.wait(2)
    Cache("Ship", true)
    return false
end

local function OutFishmanQuest()
    if not Cache("Underwater") then return false end
    MoveTo(Vector3.new(61194.4492, 2.23786116, 1859.00488), true)
    MoveTo(false)
    CommF:InvokeServer("requestEntrance", Vector3.new(3864.68798828125, 6.73699951171875, -1926.2139892578125))
    CacheTable["Underwater"] = nil
    return true
end

local function SaberSword()
    if Player.Data.Level.Value < 200 then return false end
    if GetInventory("Saber") then return false end
    if GetSave("SaberExpert") == "Wait_SaberExpert" then
        local Found, Source = FindMonster("Saber Expert")
        if Source == "Work" or Source == "Rep" then
            return HuntMonster("Saber Expert", false, true)
        end
        return false
    end

    local Jungle = Locations("Jungle")
    if Jungle then MoveTo(Jungle, true) end
    local Map = Workspace:FindFirstChild("Map")
    if not Map then return end
    local JungleWork = Map:FindFirstChild("Jungle")
    if not JungleWork then return false end
    local Plates = JungleWork:FindFirstChild("QuestPlates")
    if not Plates then return false end
    for _, v in ipairs(Plates:GetDescendants()) do
        if v:IsA("BasePart") and v:FindFirstChildOfClass("TouchTransmitter") then
            MoveTo(v.Position, true)
        end
    end
    CommF:InvokeServer("ProQuestProgress", "GetTorch")
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "DestroyTorch")
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "GetCup")
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "GetCup")
    task.wait(0.2)
    EquipItem("Cup") 
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "FillCup", Player.Character.Cup, "ProQuestProgress")
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "SickMan")
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "RichSon")
    HuntMonster("Mob Leader", false, true)
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "RichSon")
    task.wait(0.2)
    EquipItem("Relic")
    task.wait(0.2)
    CommF:InvokeServer("ProQuestProgress", "PlaceRelic")

    SaveGame("SaberExpert", "Wait_SaberExpert")
    HuntMonster("Saber Expert", false, true)
    return false
end

local function Darkbeard()
    local Found, Source = FindMonster("Darkbeard")
    if Source == "Work" or Source == "Rep" then
        return HuntMonster("Darkbeard", false, true)
    end
    return false
end


local function BlackLeg()
    local Melee, Position = GetFightingStyle("Black Leg")
    if Player.Data.Beli.Value < Melee.Cost then return false end
    MoveTo(Position, true)
    FireRemote(Melee.Remote)
    return true
end

local function Electro()
    local Melee, Position = GetFightingStyle("Electro")
    if not Melee or not Position then return false end
    if Player.Data.Beli.Value < Melee.Cost then return false end
    local ColorCloud = "Institutional white"
    if not GetInventory("Lightning Bolt") then
        MoveTo(Position, true)
        CommF:InvokeServer("AcceptElectroQuest")
        local Map = Workspace:WaitForChild("Map")
        local Sky = Map:WaitForChild("Sky")
        while not GetInventory("Lightning Bolt") do
            for _, v in ipairs(Sky:GetDescendants()) do
                if v.Name == "cloud" and v:IsA("BasePart") and v.BrickColor.Name ~= ColorCloud then
                    MoveTo(v.Position, true)
                    LeftClick(20)
                    if GetInventory("Lightning Bolt") then break end
                end
            end
            task.wait(0.5)
        end
    end
    if GetInventory("Lightning Bolt") then
        MoveTo(Position, true)
        CommF:InvokeServer("DeliverLightningBolt")
        task.wait(0.5)
        CommF:InvokeServer(Melee.Remote)
        return true
    end
    return false
end

local function FishmanKarate()
    if Player.Data.Level.Value < 1000 then return false end
    local Melee, Position = GetFightingStyle("Fishman Karate")
    if not Melee or not Position then return false end
    if Player.Data.Beli.Value < Melee.Cost then return false end
    MoveTo(Position, true)
    CommF:InvokeServer(Melee.Remote)
    return true
end

local function DeathStep()
    local Melee, Position = GetFightingStyle("Death Step")
    if not Melee or not Position then return false end
    if GetSave("DeathStep") == "Wait_Buy" then
        if GetMastery("Black Leg") >= 400 then
            if Player.Data.Beli.Value < Melee.Cost then return false end
            if Player.Data.Fragments.Value < Melee.Fragment then return false end
            MoveTo(Position, true)
            CommF:InvokeServer(Melee.Remote)
            return true
        end
        return false
    end
    local Key = Player.Backpack:FindFirstChild("Library Key") or (Player.Character and Player.Character:FindFirstChild("Library Key"))
    if Key then
        CommF:InvokeServer("OpenLibrary")
        SaveGame("DeathStep", "Wait_Buy")
        return true
    end
    local Found, Source = FindMonster("Awakened Ice Admiral")
    if Source ~= "Work" and Source ~= "Rep" then return false end
    HuntMonster("Awakened Ice Admiral", false, true)
    return true
end

local function SharkmanKarate()
    local Melee, Position = GetFightingStyle("Sharkman Karate")
    if not Melee or not Position then return false end
    if GetSave("SharkmanKarate") == "Wait_Buy" then
        if GetMastery("Fishman Karate") >= 400 then
            if Player.Data.Beli.Value < Melee.Cost then return false end
            if Player.Data.Fragments.Value < Melee.Fragment then return false end
            MoveTo(Position, true)
            CommF:InvokeServer(Melee.Remote)
            return true
        end
        return false
    end
    local Key = Player.Backpack:FindFirstChild("Water Key") or (Player.Character and Player.Character:FindFirstChild("Water Key"))
    if Key then
        CommF:InvokeServer("BuySharkmanKarate", true)
        SaveGame("SharkmanKarate", "Wait_Buy")
        return true
    end
    local Found, Source = FindMonster("Tide Keeper")
    if Source ~= "Work" and Source ~= "Rep" then return false end
    HuntMonster("Tide Keeper", false, true)
    return true
end

local function DoFightingStyle()
    if not GetInventory("Black Leg") then BlackLeg() end
    if not GetInventory("Electro") then Electro() end
    if not GetInventory("Fishman Karate") then FishmanKarate() end
    if not GetInventory("Death Step") then DeathStep() end
    if not GetInventory("Sharkman Karate") then SharkmanKarate() end
    return false
end

local function GetCostFruit()
    local Cost = {}
    for _, mirage in ipairs({ false, true }) do
        local success, result = pcall(function()
            return CommF:InvokeServer("GetFruits", mirage)
        end)
        if not success or type(result) ~= "table" then
            continue
        end
        for _, v in ipairs(result) do
            Cost[v.Name] = v.Price
        end
    end
    return Cost
end

local function GetCost(min, max, filter)
    local Cost = GetCostFruit()
    local Min = min or 0
    local Max = max or math.huge
    for FruitName, Price in pairs(Cost) do
        if Price >= Min and Price < Max and (not filter or filter(FruitName)) then
            return true, FruitName, Price
        end
    end

    return false, nil, nil
end

local function StoreFruit()
    for _, Folder in ipairs({ Player.Character, Player.Backpack }) do
        if not Folder then continue end
        for _, v in ipairs(Folder:GetChildren()) do
            if v:IsA("Tool") and (v.Name:match("Fruit$") or v:GetAttribute("OriginalName")) then
                local FruitName = v:GetAttribute("OriginalName") or v.Name
                EquipItem(v)
                CommF:InvokeServer("StoreFruit", FruitName, v)
                return true
            end
        end
    end
    return false
end

local function FindFruits()
    local Root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if not Root then return false end
    for i, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Tool") and string.find(v.Name, "Fruit") then
            local Ds = (Root.Position - v:GetPivot().Position).Magnitude
            if Ds <= 1500 then
                MoveTo(v:GetPivot(), true)
                task.wait(0.3)
                StoreFruit()
                return true
            end
        end
    end
    return false
end

local function RandomFruit()
    local Check = Gacha:InvokeServer({Context = "Check",BoxName = "ZiolesGacha"})
    if Check.RequirementsMet ~= true then return false end

    Gacha:InvokeServer({Context = "Purchase",BoxName = "ZiolesGacha"})
    for i, v in ipairs(Player.Backpack:GetChildren()) do
        if v:IsA("Tool") and v.Name:match("Fruit$") then
            local FruitName = v:GetAttribute("OriginalName") or v.Name
            EquipItem(v)
            task.wait()
            StoreFruit()
            return true
        end
    end
    return false
end

local function LoadFruit(name)
    if not name then return false end
    if not string.find(name, "-", 1 ,true) then
        name = name .. "-" .. name
    end
    CommF:InvokeServer("LoadFruit", name)
    return true
end

local function HasChip()
    return Player.Backpack:FindFirstChild("Special Microchip") ~= nil
    or (Player.Character and Player.Character:FindFirstChild("Special Microchip") ~= nil)
end

local function SelectRaid()
    local Fruit = Player.Data.DevilFruit.Value
    local RaidName = Fruit:match("^([^%-]+)")
    if RaidName and ValidRaids[RaidName] then
        return RaidName
    end
    return "Dark"
end

local function UseFruitBuyChip(raidType)
    if HasChip() then return true end
    local Has, Fruit = GetCost(0, 999999, function(name)
        local Short = name:match("^([^%-]+)") or name
        return (GetInventory(name) or GetInventory(Short) or 0) > 0
    end)
    if not Has then return false end
    LoadFruit(Fruit)
    task.wait(0.2)
    CommF:InvokeServer("RaidsNpc", "Select", raidType or SelectRaid())
    return HasChip()
end

local function BuyChip()
    if HasChip() then return true end
    local RaidType = SelectRaid()
    if Player.Data.Beli.Value >= 100000 then
        CommF:InvokeServer("RaidsNpc", "Select", RaidType)
        if HasChip() then return true end
    end
    return UseFruitBuyChip(RaidType)
end

local function FindRaidSummon(folderName)
    local Map = Workspace:FindFirstChild("Map")
    if not Map then return nil, nil end
    local TargetFolder = (folderName and Map:FindFirstChild(folderName, true)) or Map
    local Summon = TargetFolder:FindFirstChild("RaidSummon2", true)
    if not Summon then return nil, nil end
    local Detector = Summon:FindFirstChildWhichIsA("ClickDetector", true)
    if not Detector then return nil, nil end
    return Summon, Detector
end

local function StartRaid()
    if not HasChip() or not fireclickdetector then return false end
    local _, WorldPos = GetWorlds()
    local Info = RaidConfig[WorldPos]
    if not Info then return false end
    local Summon, Detector = FindRaidSummon(Info.RaidFolder)
    local TargetPos = Detector and (ResolvePath(Detector.Parent) or ResolvePath(Summon))
    local MovingToButton = TargetPos ~= nil
    if not TargetPos then
        TargetPos = Locations(Info.Island)
        if not TargetPos then return false end
    end
    MoveTo(TargetPos, 140)
    local ArrivedAt = nil
    while true do
        if not HasChip() then
            MoveTo(false)
            return true
        end
        if not IsReady() then
            MoveTo(false)
            return false
        end
        if not Detector or not Detector.Parent then
            Summon, Detector = FindRaidSummon(Info.RaidFolder)
            if Summon and Detector then
                local ButtonPos = ResolvePath(Detector.Parent) or ResolvePath(Summon)
                if ButtonPos then
                    MoveTo(ButtonPos, 140)
                    MovingToButton = true
                    ArrivedAt = nil
                end
            end
        end
        if Detector and Detector.Parent then
            local Ok, Err = pcall(fireclickdetector, Detector)
            if not Ok then
                warn("[RAID] Click Error:", Err)
                MoveTo(false)
                return false
            end
        end
        local MoveState = Cache("MoveState")
        if not MoveState then
            return not HasChip()
        end
        if MoveState.Arrived then
            ArrivedAt = ArrivedAt or os.clock()
            local Limit = MovingToButton and 5 or 10
            if os.clock() - ArrivedAt >= Limit then
                MoveTo(false)
                return not HasChip()
            end
        end
        task.wait(0.2)
    end
end

local function FarmRaid()
    local IslandOffset = Vector3.new(0, 50, 0)
    local DidFarm = false
    for i = 1, 5 do
        local IslandCf = nil
        for _ = 1, 30 do
            if not IsReady() then break end
            IslandCf = Locations("Island " .. i)
            if IslandCf then break end
            task.wait(0.5)
        end
        if not IslandCf then break end
        if i < 5 and Locations("Island " .. (i + 1)) then continue end
        DidFarm = true
        if not MoveTo(IslandCf, 140, IslandOffset, true) then break end
        while IsReady() do
            if i < 5 and Locations("Island " .. (i + 1)) then break end
            if not Locations("Island " .. i) then break end
            if not HuntMonster("near", true, false, 1000) then
                task.wait(0.1)
            end
        end
    end
    MoveTo(false)
    return DidFarm
end

local function AutoRaid()
    if Player.Data.Level.Value < 1400 then return false end
    if Locations("Island 1") then
        return FarmRaid()
    end
    if not BuyChip() then return false end
    if not StartRaid() then return false end
    return FarmRaid()
end

local function SwitchMelee()
    local Level = Player.Data.Level.Value
    if Level >= 1250 and Level <= 1350 then return false end
    local World, WorldPos = GetWorlds()
    if not World then return false end
    local Char = Player.Character
    local Backpack = Player:FindFirstChild("Backpack")
    if not Char or not Backpack then return false end
    local CurTool = nil
    for i, v in ipairs(Char:GetChildren()) do
        if v:IsA("Tool") and v.ToolTip == "Melee" then CurTool = v break end
    end
    if not CurTool then
        for i, v in ipairs(Backpack:GetChildren()) do
            if v:IsA("Tool") and v.ToolTip == "Melee" then CurTool = v break end
        end
    end
    if not CurTool then return false end
    local CurStyle = nil
    for i, v in ipairs(FightingStyle) do
        if v.Name == CurTool.Name then CurStyle = v break end
    end
    if CurStyle and GetMastery(CurStyle.Name) < CurStyle.Mastery then
        return false
    end
    for i, v in ipairs(FightingStyle) do
        local Pos = v.Position[WorldPos]
        if v.Name ~= CurTool.Name and Pos and GetInventory(v.Name) and GetMastery(v.Name) < v.Mastery then
            if not MoveTo(Pos, true) then return true end
            if v.args then
                CommF:InvokeServer(v.Remote, table.unpack(v.args))
            else
                CommF:InvokeServer(v.Remote)
            end
            return true
        end
    end
    return false
end

local function QuestMainWorld()
    if GetSave("QuestWorld1") == "Success" then return false end
    if Player.Data.Level.Value < 700 then return false end
    MoveTo(Vector3.new(4875.62891, 9.22443199, 715.181641), true)
    CommF:InvokeServer("DressrosaQuestProgress", "Detective")
    CommF:InvokeServer("DressrosaQuestProgress")
    CommF:InvokeServer("DressrosaQuestProgress","UseKey")
    MoveTo(Vector3.new(1271.53491, 21.5617142, -1376.82361), true)
    task.wait(3)
    HuntMonster("Ice Admiral", false, true)
    MoveTo(Vector3.new(4875.62891, 9.22443199, 715.181641), true)
    CommF:InvokeServer("DressrosaQuestProgress","Detective")
    CommF:InvokeServer("TravelDressrosa")
    SaveGame("QuestWorld1", "Success")
    return false
end

local function QuestDressrozaWorld()
    if Player.Data.Level.Value < 850 then return false end
    if GetSave("DeathStep") ~= "Wait_Buy" then return false end
    if GetSave("SharkmanKarate") ~= "Wait_Buy" then return false end
    MoveTo(Vector3.new(-461.53299, 72.3480072, 300.311005), true)
    CommF:InvokeServer("StartQuest","BartiloQuest",1)
    if CheckQuest() then MoveTo(Vector3.new(956.282654, 121.659805, 1076.26843), true) end
    while CheckQuest() do
        HuntMonster("Swan Pirate", true, false)
        if not CheckQuest() then break end 
        task.wait(0.1)
    end
    MoveTo(Vector3.new(-461.53299, 72.3480072, 300.311005), true)
    CommF:InvokeServer("BartiloQuestProgress","Bartilo")
    SaveGame("SwanPirate", "Success")
    local Found, Source = FindMonster("Jeremy")
    if Source == "Work" or Source == "Rep" then
        HuntMonster("Jeremy", false, true)
    end
    SaveGame("Jeremy", "Success")

    local PlateFolder = Workspace.Map.Dressrosa.BartiloPlates
end

Player.CharacterAdded:Connect(function()
    CacheTable["Underwater"] = nil
end)

local function FarmQuest()
    local Best = SmartQuest()
    if not Best then return false end
    if not CheckQuest() then AcceptQuest() end
    if Best.Name == "PrisonerQuest" then
        PrisonerQuest()
    elseif Best.Name == "FishmanQuest" then
        FishmanQuest()
    elseif Best.Name == "ShipQuest1" or Best.Name == "ShipQuest2" then
        ShipQuest()
    end
    if Best.Name ~= "FishmanQuest" then OutFishmanQuest() end
    HuntMonster(Best.MonsterName, not Best.Boss, Best.Boss)
end

local Doing = {
    ["Main"] = {
        QuestMainWorld,
        SaberSword,
    },
    ["Dressrosa"] = {
        AutoRaid,
        Darkbeard
    },
    ["Zou"] = {
        AutoRaid,
    },
    ["Always"] = {
        function() NoClip(true) end,
        AddStat,
        RedeemCode,
        RandomFruit,
        FindFruits,
        DoFightingStyle,
        SwitchMelee,
        FarmQuest,
    }
}

local function RunDoing()
    local CurWorld = GetWorlds()
    local Queues = {
        CurWorld and Doing[CurWorld.Name] or nil,
        Doing["Always"]
    }
    for i = 1, 2 do
        local List = Queues[i]
        if List then
            for _, Task in ipairs(List) do
                if type(Task) == "function" then
                    if Task() then return true end
                elseif type(Task) == "table" and Task.Enabled ~= false and Task.Run then
                    if Task.Run() then return true end
                end
            end
        end
    end
    return false
end


task.spawn(function()
    while task.wait(0.1) do
        WaitReady()
        RunDoing()
    end
end)

print("Running Script BloxFruit")




