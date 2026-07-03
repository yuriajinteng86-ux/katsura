local OrionLib = loadstring(game:HttpGet('https://raw.githubusercontent.com/jadpy/suki/refs/heads/main/orion'))()
local Window = OrionLib:MakeWindow({
    Name = "かつらHUB",
    HidePremium = false,
    SaveConfig = false,
    ConfigFolder = "KatsuraHubConfig"
})

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer

-- ====================================================================
-- ユーティリティタブ
-- ====================================================================
local UtilityTab = Window:MakeTab({
    Name = "ユーティリティ",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

UtilityTab:AddSection({ Name = "かつら便利機能" })

local ToyList = {
    ["Coconut"] = "FoodCoconut",
    ["Banana"] = "FoodBanana",
    ["Fries"] = "FoodFrenchFries",
    ["MeatStick"] = "FoodMeatStick",
    ["Poop"] = "PoopPile",
    ["Donut"] = "FoodDonut",
    ["Cake"] = "FoodCakePink",
    ["Burger"] = "FoodHamburger",
    ["Pizza"] = "FoodPizzaCheese",
    ["Hotdog"] = "FoodHotdog",
    ["Mushroom"] = "FoodMushroomPoison",
}

local DropdownValues = {}
for shortName, _ in pairs(ToyList) do
    table.insert(DropdownValues, shortName)
end
table.sort(DropdownValues)

local SelectedToy = ToyList[DropdownValues[1]]

UtilityTab:AddDropdown({
    Name = "アイテム選択",
    Default = DropdownValues[1],
    Options = DropdownValues,
    Callback = function(Value)
        SelectedToy = ToyList[Value]
    end
})

_G.AntiInputLag = false
UtilityTab:AddToggle({
    Name = "インプットラグ解除",
    Default = false,
    Callback = function(Value)
        _G.AntiInputLag = Value
        if Value then
            task.spawn(function()
                local plr = Players.LocalPlayer
                local char = plr.Character or plr.CharacterAdded:Wait()
                local hrp = char:WaitForChild("HumanoidRootPart")
                local SpawnRemote = ReplicatedStorage:WaitForChild("MenuToys"):WaitForChild("SpawnToyRemoteFunction")
                while _G.AntiInputLag do
                    local toysFolder = Workspace:FindFirstChild(plr.Name .. "SpawnedInToys")
                    if not toysFolder then
                        task.wait(0.1)
                        continue
                    end
                    local toy = toysFolder:FindFirstChild(SelectedToy)
                    if not toy then
                        pcall(function()
                            SpawnRemote:InvokeServer(
                                SelectedToy,
                                hrp.CFrame * CFrame.new(0, 5, 0),
                                Vector3.zero
                            )
                        end)
                        local t0 = tick()
                        repeat
                            RunService.Heartbeat:Wait()
                            toysFolder = Workspace:FindFirstChild(plr.Name .. "SpawnedInToys")
                            toy = toysFolder and toysFolder:FindFirstChild(SelectedToy)
                        until toy or tick() - t0 > 1 or not _G.AntiInputLag
                    end
                    if toy and toy.Parent then
                        local holdPart = toy:FindFirstChild("HoldPart")
                        if holdPart then
                            local holdingPlayer = holdPart:FindFirstChild("HoldingPlayer")
                            holdingPlayer = holdingPlayer and holdingPlayer.Value
                            if holdingPlayer and holdingPlayer ~= plr then
                                pcall(function()
                                    holdPart.DropItemRemoteFunction:InvokeServer(
                                        toy,
                                        hrp.CFrame * CFrame.new(0, 2000, 0),
                                        Vector3.zero
                                    )
                                end)
                                toy:Destroy()
                            else
                                pcall(function()
                                    holdPart.HoldItemRemoteFunction:InvokeServer(toy, char)
                                end)
                                task.wait(0.05)
                                pcall(function()
                                    holdPart.DropItemRemoteFunction:InvokeServer(
                                        toy,
                                        hrp.CFrame * CFrame.new(0, 2000, 0),
                                        Vector3.zero
                                    )
                                end)
                                task.wait(0.01)
                            end
                        end
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
        end
    end
})

UtilityTab:AddToggle({
    Name = "手裏剣をUFOに貼り付け",
    Default = false,
    Callback = function(state)
        if not state then return end
        local StickyEvent = ReplicatedStorage:WaitForChild("PlayerEvents"):WaitForChild("StickyPartEvent")
        local SpawnRemote = ReplicatedStorage.MenuToys:WaitForChild("SpawnToyRemoteFunction")
        local CanSpawn = Player:WaitForChild("CanSpawnToy")
        local ToysFolder = workspace:WaitForChild(Player.Name .. "SpawnedInToys")
        local UFOs = {
            workspace.Map.AlwaysHereTweenedObjects:FindFirstChild("InnerUFO"),
            workspace.Map.AlwaysHereTweenedObjects:FindFirstChild("OuterUFO")
        }
        local function getHRP()
            if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                return Player.Character.HumanoidRootPart
            end
            return Player.CharacterAdded:Wait():WaitForChild("HumanoidRootPart")
        end
        task.spawn(function()
            for i = 1, 12 do
                local t = tick()
                while not CanSpawn.Value do
                    if tick() - t > 5 then break end
                    task.wait(0.1)
                end
                local hrp = getHRP()
                if hrp then
                    pcall(function()
                        SpawnRemote:InvokeServer(
                            "NinjaShuriken",
                            hrp.CFrame * CFrame.new(0, 10, 15),
                            Vector3.new()
                        )
                    end)
                end
                task.wait(0.15)
            end
            task.wait(1)
            for _, Toy in ipairs(ToysFolder:GetChildren()) do
                if Toy.Name == "NinjaShuriken" and Toy:FindFirstChild("StickyPart") then
                    for _, UFO in ipairs(UFOs) do
                        if UFO
                            and UFO:FindFirstChild("Object")
                            and UFO.Object:FindFirstChild("ObjectModel")
                            and UFO.Object.ObjectModel:FindFirstChild("Body") then
                            StickyEvent:FireServer(
                                Toy.StickyPart,
                                UFO.Object.ObjectModel.Body,
                                CFrame.new()
                            )
                            local follow = UFO.Object:FindFirstChild("FollowThisPart")
                            if follow then
                                if follow:FindFirstChild("AlignOrientation") then
                                    follow.AlignOrientation.Enabled = false
                                end
                                if follow:FindFirstChild("AlignPosition") then
                                    follow.AlignPosition.Enabled = false
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
})

-- ====================================================================
-- カメラタブ（3人称視点）
-- ====================================================================
local CameraTab = Window:MakeTab({
    Name = "カメラ",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

CameraTab:AddSection({ Name = "かつらカメラ機能" })

local camera = workspace.CurrentCamera
local camEnabled = false
local camDistance = 10

CameraTab:AddSlider({
    Name = "カメラ距離",
    Min = 3,
    Max = 30,
    Default = 10,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.5,
    ValueName = "m",
    Callback = function(Value)
        camDistance = Value
    end
})

CameraTab:AddToggle({
    Name = "3人称視点",
    Default = false,
    Callback = function(on)
        camEnabled = on
        if on then
            task.spawn(function()
                while camEnabled do
                    local char = Player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp and camera then
                        local lookVector = camera.CFrame.LookVector
                        local newPos = hrp.Position - lookVector * camDistance + Vector3.new(0, 2, 0)
                        camera.CFrame = CFrame.lookAt(newPos, hrp.Position + Vector3.new(0, 1, 0))
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
        else
            camera.CameraType = Enum.CameraType.Custom
        end
    end
})

CameraTab:AddButton({
    Name = "カメラリセット",
    Callback = function()
        camera.CameraType = Enum.CameraType.Custom
        local char = Player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            camera.CFrame = CFrame.lookAt(hrp.Position + Vector3.new(0, 2, 10), hrp.Position + Vector3.new(0, 1, 0))
        end
        OrionLib:MakeNotification({
            Name = "リセット完了",
            Content = "カメラをリセットしました",
            Image = "rbxassetid://4483345998",
            Time = 2
        })
    end
})

-- ====================================================================
-- アンチキックタブ
-- ====================================================================
local AntiKickTab = Window:MakeTab({
    Name = "アンチキック",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

AntiKickTab:AddSection({ Name = "かつらアンチキック機能" })

_G.AntiKickEnabled = false

AntiKickTab:AddToggle({
    Name = "アンチキック（キック回避）",
    Default = false,
    Callback = function(Value)
        _G.AntiKickEnabled = Value
        if Value then
            task.spawn(function()
                local tickCount = 0
                while _G.AntiKickEnabled do
                    tickCount = tickCount + 1
                    local char = Player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChild("Humanoid")
                    
                    if hrp and hum then
                        if tickCount % 10 == 0 then
                            hrp.Velocity = Vector3.new(hrp.Velocity.X, -0.5, hrp.Velocity.Z)
                        end
                        if tickCount % 15 == 0 then
                            hum.PlatformStand = true
                            task.wait(0.05)
                            hum.PlatformStand = false
                        end
                        if tickCount % 20 == 0 then
                            local randomOffset = Vector3.new(
                                math.random(-1, 1) * 0.1,
                                0,
                                math.random(-1, 1) * 0.1
                            )
                            hrp.CFrame = hrp.CFrame + randomOffset
                        end
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
            OrionLib:MakeNotification({
                Name = "アンチキック起動",
                Content = "キックされにくくなりました",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        else
            OrionLib:MakeNotification({
                Name = "アンチキック停止",
                Content = "アンチキックを停止しました",
                Image = "rbxassetid://4483345998",
                Time = 2
            })
        end
    end
})

AntiKickTab:AddButton({
    Name = "緊急テレポート",
    Callback = function()
        local char = Player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local randomX = math.random(-50, 50)
            local randomZ = math.random(-50, 50)
            hrp.CFrame = CFrame.new(randomX, 10, randomZ)
            OrionLib:MakeNotification({
                Name = "テレポート完了",
                Content = "ランダムな場所に移動しました",
                Image = "rbxassetid://4483345998",
                Time = 2
            })
        end
    end
})

-- ====================================================================
-- キックタブ
-- ====================================================================
local KickTab = Window:MakeTab({
    Name = "キック",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

KickTab:AddSection({ Name = "かつらキック機能" })

local selectedKickPlayer = nil

local function getPlayerList()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player then
            table.insert(list, plr.DisplayName .. " (" .. plr.Name .. ")")
        end
    end
    return list
end

local function getPlayerFromSelection(selection)
    if not selection then
        return nil
    end
    local username = selection:match("%((.-)%)")
    if username then
        return Players:FindFirstChild(username)
    end
    return nil
end

local kickLoopEnabled = false

KickTab:AddDropdown({
    Name = "ターゲット選択",
    Default = "",
    Options = getPlayerList(),
    Callback = function(Value)
        selectedKickPlayer = getPlayerFromSelection(Value)
    end
})

KickTab:AddButton({
    Name = "プレイヤー一覧更新",
    Callback = function()
        OrionLib:MakeNotification({
            Name = "更新完了",
            Content = "ドロップダウンを開き直してください",
            Image = "rbxassetid://4483345998",
            Time = 5
        })
    end
})

KickTab:AddToggle({
    Name = "かつらキック（連続）",
    Default = false,
    Callback = function(on)
        kickLoopEnabled = on
        if on and not selectedKickPlayer then
            OrionLib:MakeNotification({
                Name = "エラー",
                Content = "先にターゲットを選択してください",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
            kickLoopEnabled = false
            return
        end
        local char = Player.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local seat = hum and hum.SeatPart
        if on and (not seat or seat.Parent.Name ~= "CreatureBlobman") then
            OrionLib:MakeNotification({
                Name = "エラー",
                Content = "ブロブマンに乗っている必要があります",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
            kickLoopEnabled = false
            return
        end
        if not on then
            kickLoopEnabled = false
            return
        end
        local target = selectedKickPlayer
        task.spawn(function()
            local GE = ReplicatedStorage:WaitForChild("GrabEvents")
            local blob = seat.Parent
            local blobRoot = blob:FindFirstChild("HumanoidRootPart") or blob.PrimaryPart
            local scriptObj = blob:FindFirstChild("BlobmanSeatAndOwnerScript")
            local CG = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
            local CD = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
            local R_Det = blob:FindFirstChild("RightDetector")
            local R_Weld = R_Det and (R_Det:FindFirstChild("RightWeld") or R_Det:FindFirstChildWhichIsA("Weld"))
            local SavedPos = blobRoot.CFrame
            local tChar = target.Character
            local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
            if tRoot and blobRoot then
                local bringStart = tick()
                while tick() - bringStart < 0.35 do
                    if not kickLoopEnabled then break end
                    blobRoot.CFrame = tRoot.CFrame
                    blobRoot.Velocity = Vector3.zero
                    pcall(function()
                        if CG and R_Det then
                            CG:FireServer(R_Det, tRoot, R_Weld)
                        end
                        GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                        GE.SetNetworkOwner:FireServer(tRoot, blobRoot.CFrame)
                    end)
                    RunService.Heartbeat:Wait()
                end
                blobRoot.CFrame = SavedPos
                blobRoot.Velocity = Vector3.zero
                task.wait(0.05)
            end
            local packetTimer = 0
            while kickLoopEnabled do
                if not target or not target.Parent or not target.Character then
                    break
                end
                if not blobRoot or not blobRoot.Parent then
                    break
                end
                tChar = target.Character
                tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                local tHum = tChar and tChar:FindFirstChild("Humanoid")
                if tRoot and tHum and tHum.Health > 0 then
                    blobRoot.CFrame = SavedPos
                    blobRoot.Velocity = Vector3.zero
                    local lockPos = SavedPos * CFrame.new(0, 23, 0)
                    tRoot.CFrame = lockPos
                    tRoot.Velocity = Vector3.zero
                    tRoot.RotVelocity = Vector3.zero
                    if tick() - packetTimer > 0.05 then
                        packetTimer = tick()
                        pcall(function()
                            tHum.PlatformStand = true
                            tHum.Sit = true
                            GE.SetNetworkOwner:FireServer(tRoot, lockPos)
                            if R_Det then
                                local weld = R_Det:FindFirstChild("RightWeld") or R_Det:FindFirstChildWhichIsA("Weld")
                                if weld then
                                    CD:FireServer(weld)
                                end
                            end
                            GE.DestroyGrabLine:FireServer(tRoot)
                            if CG and R_Det then
                                CG:FireServer(R_Det, tRoot, R_Weld)
                            end
                            GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                        end)
                    end
                else
                    if blobRoot and blobRoot.Parent then
                        blobRoot.CFrame = SavedPos
                        blobRoot.Velocity = Vector3.zero
                    end
                end
                RunService.Heartbeat:Wait()
            end
            kickLoopEnabled = false
            if blobRoot and blobRoot.Parent then
                blobRoot.CFrame = SavedPos
                blobRoot.Velocity = Vector3.zero
            end
        end)
    end
})

-- ====================================================================
-- ドリフトキック
-- ====================================================================
local driftKickEnabled = false

KickTab:AddToggle({
    Name = "ドリフトキック",
    Default = false,
    Callback = function(on)
        driftKickEnabled = on
        if on and not selectedKickPlayer then
            OrionLib:MakeNotification({
                Name = "エラー",
                Content = "先にターゲットを選択してください",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
            driftKickEnabled = false
            return
        end
        if not on then
            driftKickEnabled = false
            return
        end
        local target = selectedKickPlayer
        task.spawn(function()
            local char = Player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChild("Humanoid")
            if not hrp or not hum then
                OrionLib:MakeNotification({
                    Name = "エラー",
                    Content = "キャラクターが準備できていません",
                    Image = "rbxassetid://4483345998",
                    Time = 3
                })
                driftKickEnabled = false
                return
            end
            local originalSpeed = hum.WalkSpeed
            hum.WalkSpeed = 50
            while driftKickEnabled do
                if not target or not target.Parent or not target.Character then
                    break
                end
                local tChar = target.Character
                local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                local tHum = tChar and tChar:FindFirstChild("Humanoid")
                if tRoot and tHum and tHum.Health > 0 then
                    local direction = (tRoot.Position - hrp.Position).Unit
                    hrp.CFrame = CFrame.lookAt(hrp.Position, tRoot.Position)
                    hrp.Velocity = direction * 80
                    local distance = (tRoot.Position - hrp.Position).Magnitude
                    if distance < 10 then
                        pcall(function()
                            local GE = ReplicatedStorage:WaitForChild("GrabEvents")
                            if GE then
                                GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                                GE.SetNetworkOwner:FireServer(tRoot, hrp.CFrame)
                                task.wait(0.1)
                                GE.DestroyGrabLine:FireServer(tRoot)
                            end
                        end)
                    end
                else
                    break
                end
                RunService.Heartbeat:Wait()
            end
            if hum then
                hum.WalkSpeed = originalSpeed
            end
            if hrp then
                hrp.Velocity = Vector3.zero
            end
            driftKickEnabled = false
        end)
    end
})

-- ====================================================================
-- バリアタブ
-- ====================================================================
local BarrierTab = Window:MakeTab({
    Name = "バリア",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

BarrierTab:AddSection({ Name = "かつらバリア機能" })

BarrierTab:AddButton({
    Name = "バリア破壊",
    Callback = function()
        local player = game:GetService("Players").LocalPlayer
        if not player then
            OrionLib:MakeNotification({Name="エラー", Content="プレイヤーが見つかりません", Time = 4})
            return
        end
        if not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
            OrionLib:MakeNotification({Name="エラー", Content="キャラクターが準備できていません", Time = 4})
            return
        end
        local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        local originalWalkSpeed, originalJumpPower
        if humanoid then
            originalWalkSpeed = humanoid.WalkSpeed
            originalJumpPower = humanoid.JumpPower
            pcall(function() humanoid.WalkSpeed = 0 humanoid.JumpPower = 0 end)
        end
        local success, err = pcall(function()
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local MenuToys = ReplicatedStorage:WaitForChild("MenuToys")
            local hrp = player.Character.HumanoidRootPart
            local originalCFrame = hrp.CFrame
            hrp.CFrame = CFrame.new(246.052, -7.35, 431.821)
            task.wait(0.05)
            MenuToys.SpawnToyRemoteFunction:InvokeServer(
                "InstrumentWoodwindOcarina",
                CFrame.new(184.148834, -5.54824972, 498.136749,
                    0.829037189, -0.214714944, 0.516328275,
                    0, 0.923344612, 0.383972496,
                    -0.559193552, -0.318327487, 0.765486956),
                Vector3.new(0, 34, 0)
            )
            task.wait(0.2)
            local toyFolder = workspace:FindFirstChild(player.Name .. "SpawnedInToys")
            if not toyFolder then error("SpawnedInToysフォルダが見つかりません") end
            local ocarina = toyFolder:FindFirstChild("InstrumentWoodwindOcarina")
            if not ocarina then error("オカリナが見つかりません") end
            if ocarina:FindFirstChild("HoldPart") and ocarina.HoldPart:FindFirstChild("HoldItemRemoteFunction") then
                pcall(function()
                    ocarina.HoldPart.HoldItemRemoteFunction:InvokeServer(ocarina, player.Character)
                end)
                task.wait(0.2)
            end
            player.Character.HumanoidRootPart.CFrame = CFrame.new(304.06, 25.77, 488.54)
            task.wait(0.05)
            if MenuToys:FindFirstChild("DestroyToy") then
                MenuToys.DestroyToy:FireServer(ocarina)
            else
                local destroyEv = ReplicatedStorage:FindFirstChild("MenuToys") and ReplicatedStorage.MenuToys:FindFirstChild("DestroyToy")
                if destroyEv then
                    destroyEv:FireServer(ocarina)
                else
                    error("DestroyToyイベントが見つかりません")
                end
            end
            task.wait(0.05)
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = originalCFrame
            end
            OrionLib:MakeNotification({Name="成功", Content="バリア破壊を実行しました", Time = 3})
        end)
        local function tryRestore()
            if originalWalkSpeed == nil and originalJumpPower == nil then return end
            local curHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if curHum then
                pcall(function()
                    if originalWalkSpeed ~= nil then curHum.WalkSpeed = originalWalkSpeed end
                    if originalJumpPower ~= nil then curHum.JumpPower = originalJumpPower end
                end)
            end
        end
        tryRestore()
        if not success then
            OrionLib:MakeNotification({Name="エラー", Content=tostring(err), Time = 6})
        end
    end
})

-- ====================================================================
-- グラブタブ
-- ====================================================================
local GrabTab = Window:MakeTab({
    Name = "グラブ",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

GrabTab:AddSection({ Name = "かつらグラブ機能" })

_G.GrabSpamEnabled = false
_G.GrabSpamCount = 100

local ContextActionService = game:GetService("ContextActionService")

local function fireGrabButton(state)
    local actions = ContextActionService:GetAllBoundActionInfo()
    for name, info in pairs(actions) do
        local lower = name:lower()
        if lower:find("grab") or lower:find("pick") or lower:find("hold") or lower:find("carry") then
            pcall(function()
                ContextActionService:CallFunction(name, state, nil)
            end)
        end
    end
end

GrabTab:AddSlider({
    Name = "連打回数",
    Min = 1,
    Max = 10000,
    Default = 100,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 1,
    ValueName = "回",
    Callback = function(Value)
        _G.GrabSpamCount = Value
    end
})

GrabTab:AddToggle({
    Name = "グラブ連打",
    Default = false,
    Callback = function(Value)
        _G.GrabSpamEnabled = Value
        if Value then
            _G.HiddenAntiLag = true
            task.spawn(function()
                local plr = Players.LocalPlayer
                local SpawnRemote = ReplicatedStorage:WaitForChild("MenuToys"):WaitForChild("SpawnToyRemoteFunction")
                while _G.HiddenAntiLag do
                    local char = plr.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if not hrp then RunService.Heartbeat:Wait() continue end
                    local toysFolder = Workspace:FindFirstChild(plr.Name .. "SpawnedInToys")
                    if not toysFolder then task.wait(0.1) continue end
                    local toy = toysFolder:FindFirstChild(SelectedToy)
                    if not toy then
                        pcall(function()
                            SpawnRemote:InvokeServer(SelectedToy, hrp.CFrame * CFrame.new(0, 5, 0), Vector3.zero)
                        end)
                        local t0 = tick()
                        repeat
                            RunService.Heartbeat:Wait()
                            toysFolder = Workspace:FindFirstChild(plr.Name .. "SpawnedInToys")
                            toy = toysFolder and toysFolder:FindFirstChild(SelectedToy)
                        until toy or tick() - t0 > 1 or not _G.HiddenAntiLag
                    end
                    if toy and toy.Parent then
                        local holdPart = toy:FindFirstChild("HoldPart")
                        if holdPart then
                            local holdingPlayer = holdPart:FindFirstChild("HoldingPlayer")
                            holdingPlayer = holdingPlayer and holdingPlayer.Value
                            if holdingPlayer and holdingPlayer ~= plr then
                                pcall(function()
                                    holdPart.DropItemRemoteFunction:InvokeServer(toy, hrp.CFrame * CFrame.new(0, 2000, 0), Vector3.zero)
                                end)
                                toy:Destroy()
                            else
                                pcall(function() holdPart.HoldItemRemoteFunction:InvokeServer(toy, char) end)
                                task.wait(0.05)
                                pcall(function()
                                    holdPart.DropItemRemoteFunction:InvokeServer(toy, hrp.CFrame * CFrame.new(0, 2000, 0), Vector3.zero)
                                end)
                                task.wait(0.01)
                            end
                        end
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
            task.spawn(function()
                while _G.GrabSpamEnabled do
                    for i = 1, _G.GrabSpamCount do
                        if not _G.GrabSpamEnabled then break end
                        fireGrabButton(Enum.UserInputState.Begin)
                        fireGrabButton(Enum.UserInputState.End)
                    end
                    RunService.Heartbeat:Wait()
                end
                fireGrabButton(Enum.UserInputState.End)
            end)
        else
            _G.HiddenAntiLag = false
            fireGrabButton(Enum.UserInputState.End)
        end
    end
})

OrionLib:Init()