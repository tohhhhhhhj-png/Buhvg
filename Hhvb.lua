repeat wait() until game:IsLoaded()

-- [[ SETTINGS ]]
_G.AutoFarm = true
_G.SelectWeapon = "Melee" 
_G.TweenSpeed = 250
_G.OrbitRadius = 8
_G.OrbitSpeed = 4
_G.FarmAltitude = 8

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")

local Character, HRP, Humanoid
local function LoadChar()
    Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    HRP = Character:WaitForChild("HumanoidRootPart")
    Humanoid = Character:WaitForChild("Humanoid")
end
LoadChar()
LocalPlayer.CharacterAdded:Connect(LoadChar)

local function HasSaber()
    return LocalPlayer.Backpack:FindFirstChild("Saber") or (Character and Character:FindFirstChild("Saber"))
end

local function HasQuest()
    local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local QuestGui = PlayerGui and PlayerGui:FindFirstChild("Main") and PlayerGui.Main:FindFirstChild("Quest")
    return QuestGui and QuestGui.Visible == true
end

local function TweenFly(cf)
    if not cf or not HRP then return end
    local dist = (HRP.Position - cf.Position).Magnitude
    if dist > 5 then
        local tween = TweenService:Create(HRP, TweenInfo.new(dist/_G.TweenSpeed, Enum.EasingStyle.Linear), {CFrame = cf})
        tween:Play()
        tween.Completed:Wait()
    end
end

local function GetQuestData()
    local level = LocalPlayer.Data.Level.Value
    if level <= 149 then return {"Chief Petty Officer","MarineQuest2",1,CFrame.new(-5035,28,4324),CFrame.new(-4955,23,4009)}
    elseif level <= 189 then return {"Sky Bandit","SkyQuest",1,CFrame.new(-4842,717,-2623),CFrame.new(-4899,278,-2801)}
    else return {"Prisoner","PrisonerQuest",1,CFrame.new(5308,1,474),CFrame.new(5428,28,513)}
    end
end

local function GetEnemy(EnemyName)
    for _, v in pairs(workspace.Enemies:GetChildren()) do
        if v.Name == EnemyName and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then return v end
    end
    return nil
end

local angle = 0
local isSaberRunning = false

task.spawn(function()
    while true do
        task.wait(0.01)
        pcall(function()
            if _G.AutoFarm then
                local level = LocalPlayer.Data.Level.Value

                if level >= 200 and not HasSaber() and not isSaberRunning then
                    isSaberRunning = true
                    _G.AutoFarm = false
                    print("Starting Saber Script...")

                    pcall(function()
                        local player = Players.LocalPlayer
                        local speed = 250

                        local points = {
                            Vector3.new(-1421.90, 48.11, 24.60),
                            Vector3.new(-1647.62, 23.28, 437.56),
                            Vector3.new(-1180.40, 20.99, 188.58),
                            Vector3.new(-1324.29, 31.48, -462.20),
                            Vector3.new(-1152.63, 2.58, -700.35),
                            Vector3.new(-1611, 11, 165),
                            Vector3.new(1112, 4, 4351),
                            Vector3.new(1114, 7, 4365),
                            Vector3.new(1394, 37, -1322),
                            Vector3.new(1461, 88, -1390),
                            Vector3.new(-907, 19, 4077),
                            Vector3.new(-2872, -5, 5418),
                            Vector3.new(-1404, 29, 2)
                        }

                        local function EquipItem(name)
                            local char = player.Character
                            local backpack = player:FindFirstChild("Backpack")
                            if not char or not backpack then return end
                            local tool = backpack:FindFirstChild(name)
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if tool and hum then hum:EquipTool(tool) end
                        end

                        task.spawn(function()
                            while true do
                                EquipItem("Torch")
                                EquipItem("Cup")
                                task.wait(0.5)
                            end
                        end)

                        local noclipConn
                        local function enableNoclip()
                            noclipConn = RunService.Stepped:Connect(function()
                                if player.Character then
                                    for _, v in pairs(player.Character:GetDescendants()) do
                                        if v:IsA("BasePart") then v.CanCollide = false end
                                    end
                                end
                            end)
                        end

                        local function disableNoclip()
                            if noclipConn then noclipConn:Disconnect() end
                        end

                        local function moveTo(targetPos)
                            local char = player.Character
                            if not char then return end
                            local hrp = char:FindFirstChild("HumanoidRootPart")
                            if not hrp then return end
                            local reached = false
                            local conn
                            conn = RunService.Heartbeat:Connect(function(dt)
                                local dist = (targetPos - hrp.Position).Magnitude
                                if dist < 2 then
                                    hrp.CFrame = CFrame.new(targetPos)
                                    reached = true
                                    conn:Disconnect()
                                else
                                    local dir = (targetPos - hrp.Position).Unit
                                    hrp.CFrame = CFrame.new(hrp.Position + dir * speed * dt)
                                    hrp.Velocity = Vector3.zero
                                end
                            end)
                            repeat task.wait() until reached
                        end

                        if not HasSaber() then
                            task.spawn(function()
                                enableNoclip()
                                for _, point in ipairs(points) do
                                    if HasSaber() then break end
                                    moveTo(point)
                                    if (point - Vector3.new(1112,4,4351)).Magnitude < 1 then
                                        print("⏳ รอ 15 วิ...")
                                        task.wait(15)
                                    elseif (point - Vector3.new(1394,37,-1322)).Magnitude < 1 then
                                        print("⏳ รอ 20 วิ...")
                                        task.wait(20)
                                    elseif (point - Vector3.new(-2872,-5,5418)).Magnitude < 1 then
                                        print("⏳ รอ 120 วิ...")
                                        task.wait(120)
                                    elseif (point - Vector3.new(-1404,29,2)).Magnitude < 1 then
                                        print("⏳ กระโดด 40 รอบ...")
                                        local jumpHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                                        for i = 1, 40 do
                                            if HasSaber() then break end
                                            if jumpHum then jumpHum.Jump = true end
                                            task.wait(0.6)
                                        end
                                    else
                                        task.wait(0.2)
                                    end
                                end
                                disableNoclip()
                                print("✅ DONE")
                            end)
                        end

                        getgenv().AutoSickMan = true
                        task.spawn(function()
                            while getgenv().AutoSickMan and not HasSaber() do
                                pcall(function()
                                    ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("ProQuestProgress","SickMan")
                                end)
                                task.wait(1)
                            end
                        end)

                        getgenv().AutoRichSon = true
                        task.spawn(function()
                            while getgenv().AutoRichSon and not HasSaber() do
                                pcall(function()
                                    ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("ProQuestProgress","RichSon")
                                end)
                                task.wait(1)
                            end
                        end)

                        local ATTACK_RANGE = 30
                        local ATTACK_SPEED = 0.1
                        task.spawn(function()
                            while task.wait(ATTACK_SPEED) and not HasSaber() do
                                pcall(function()
                                    local char = LocalPlayer.Character
                                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                                    if not hrp then return end
                                    if not char:FindFirstChildOfClass("Tool") then return end
                                    for _, v in pairs(workspace.Enemies:GetChildren()) do
                                        local vRoot = v:FindFirstChild("HumanoidRootPart")
                                        local vHum = v:FindFirstChild("Humanoid")
                                        if vRoot and vHum and vHum.Health > 0 then
                                            if (hrp.Position - vRoot.Position).Magnitude <= ATTACK_RANGE then
                                                for i = 1, 10 do
                                                    RegisterAttack:FireServer(0)
                                                    RegisterHit:FireServer(vRoot, {{v, vRoot}})
                                                end
                                            end
                                        end
                                    end
                                end)
                            end
                        end)

                        local function equipRelic()
                            local char = player.Character or player.CharacterAdded:Wait()
                            local backpack = player:WaitForChild("Backpack")
                            local tool = backpack:FindFirstChild("Relic")
                            if tool and tool.Parent ~= char then
                                tool.Parent = char
                            end
                        end
                        RunService.Heartbeat:Connect(function() equipRelic() end)
                        player.CharacterAdded:Connect(function() task.wait(1) equipRelic() end)

                        if not HasSaber() then
                            local FARM_ALTITUDE = 12
                            local ORBIT_RADIUS = 8
                            local ORBIT_SPEED = 5
                            local TP_SPEED = 300

                            local function getSaberChar()
                                return player.Character
                            end

                            local function teleportTo(targetCFrame)
                                local char = getSaberChar()
                                if not char then return end
                                local rootPart = char:WaitForChild("HumanoidRootPart")
                                local distance = (rootPart.Position - targetCFrame.Position).Magnitude
                                local tween = TweenService:Create(rootPart, TweenInfo.new(distance/TP_SPEED, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
                                tween:Play()
                                tween.Completed:Wait()
                            end

                            local function getBoss()
                                for _, v in pairs(workspace:GetDescendants()) do
                                    if v.Name == "Saber Expert" and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                                        return v
                                    end
                                end
                                return nil
                            end

                            local function enableFlight()
                                local char = getSaberChar()
                                if not char then return end
                                local rootPart = char:FindFirstChild("HumanoidRootPart")
                                if not rootPart then return end
                                if rootPart:FindFirstChild("FarmFlight") then return end
                                local bv = Instance.new("BodyVelocity")
                                bv.Name = "FarmFlight"
                                bv.Velocity = Vector3.new(0,0,0)
                                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                bv.Parent = rootPart
                            end

                            local function disableFlight()
                                local char = getSaberChar()
                                if not char then return end
                                local rootPart = char:FindFirstChild("HumanoidRootPart")
                                if rootPart and rootPart:FindFirstChild("FarmFlight") then
                                    rootPart.FarmFlight:Destroy()
                                end
                            end

                            local function isAlive()
                                local char = getSaberChar()
                                if not char then return false end
                                local hum = char:FindFirstChild("Humanoid")
                                return hum and hum.Health > 0
                    end

                                 print("--- เริ่มภารกิจล่าแชงค์ ---")
                            local bossAngle = 0

                            while not HasSaber() do
                                task.wait(0.1)

                                if not isAlive() then
                                    print("💀 ตายแล้ว รอเกิดใหม่...")
                                    task.wait(3)
                                    player.CharacterAdded:Wait()
                                    task.wait(1)
                                    print("✅ เกิดใหม่แล้ว บินไปหาแชงค์ใหม่...")
                                end

                                enableFlight()
                                teleportTo(CFrame.new(-1460, 30, -8))
                                task.wait(0.5)

                                while not HasSaber() and isAlive() do
                                    task.wait(0.01)
                                    local boss = getBoss()
                                    if boss then
                                        local bossRoot = boss:FindFirstChild("HumanoidRootPart")
                                        local bossHum = boss:FindFirstChild("Humanoid")
                                        if bossRoot and bossHum and bossHum.Health > 0 then
                                            local char = getSaberChar()
                                            if not char then break end
                                            local hrp = char:FindFirstChild("HumanoidRootPart")
                                            if not hrp then break end

                                            bossAngle = bossAngle + math.rad(ORBIT_SPEED)
                                            local offset = Vector3.new(
                                                math.cos(bossAngle) * ORBIT_RADIUS,
                                                FARM_ALTITUDE,
                                                math.sin(bossAngle) * ORBIT_RADIUS
                                            )
                                            hrp.CFrame = CFrame.new(bossRoot.Position + offset, bossRoot.Position)

                                            for i = 1, 10 do
                                                RegisterAttack:FireServer(0)
                                                RegisterHit:FireServer(bossRoot, {{boss, bossRoot}})
                                            end

                                            VirtualUser:CaptureController()
                                            VirtualUser:Button1Down(Vector2.new(0,0))
                                        end
                                    else
                                        print("⚔️ แชงค์ตายแล้ว รอเกิดใหม่...")
                                        task.wait(3)
                                    end
                                end

                                if HasSaber() then
                                    disableFlight()
                                    break
                                end
                            end
                        else
                            print("✅ มีดาบแชงค์แล้ว ข้ามไปฟาร์มเลย!")
                        end
                    end) -- ปิด pcall saber

                    repeat task.wait(1) until HasSaber()
                    print("✅ Saber Acquired! กลับไปฟาร์ม...")
                    isSaberRunning = false
                    _G.AutoFarm = true
                end -- ปิด if level >= 200

                if _G.AutoFarm then
                    local q = GetQuestData()
                    if not HasQuest() then
                        TweenFly(q[4])
                        task.wait(0.8)
                        CommF_:InvokeServer("StartQuest", q[2], q[3])
                        task.wait(0.5)
                    else
                        local enemy = GetEnemy(q[1])
                        if enemy then
                            local eroot = enemy:FindFirstChild("HumanoidRootPart")
                            if eroot then
                                local tool = LocalPlayer.Backpack:FindFirstChild(_G.SelectWeapon) or Character:FindFirstChild(_G.SelectWeapon)
                                if tool then Humanoid:EquipTool(tool) end
                                if not Character:FindFirstChild("HasBuso") then CommF_:InvokeServer("Buso") end
                                angle = angle + math.rad(_G.OrbitSpeed)
                                local offset = Vector3.new(math.cos(angle)*_G.OrbitRadius, _G.FarmAltitude, math.sin(angle)*_G.OrbitRadius)
                                HRP.CFrame = CFrame.new(eroot.Position + offset, eroot.Position)
                                RegisterAttack:FireServer(0)
                                RegisterHit:FireServer(eroot, {{enemy, eroot}})
                                VirtualUser:CaptureController()
                                VirtualUser:Button1Down(Vector2.new(0,0))
                            end
                        else
           
getgenv().AutoLoadItem = true
local delay = 1 -- ปรับความเร็วได้ (วินาที)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

task.spawn(function()
    while getgenv().AutoLoadItem do
        pcall(function()
            local args = {
	"LoadItem",
	"Saber"
}
game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))

            print("✅ ส่งเควส SickMan")
        end)

        task.wait(delay)
    end
end)

getgenv().AutoLoadItem = true
local delay = 1 -- ปรับความเร็วได้ (วินาที)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

task.spawn(function()
    while getgenv().AutoLoadItem do
        pcall(function()
            local args = {
	"LoadItem",
	"Saber"
}
game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))

            print("✅ ส่งเควส SickMan")
        end)

        task.wait(delay)
    end
end)

local function AutoEquipMelee()
    local char = game.Players.LocalPlayer.Character
    local backpack = game.Players.LocalPlayer:FindFirstChild("Backpack")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not char or not backpack or not hum then return end

    -- ตรวจสอบว่าในมือถืออาวุธอยู่หรือยัง
    if not char:FindFirstChildOfClass("Tool") then
        -- วนหาไอเทมในกระเป๋าที่มี ToolTip เป็น "Melee"
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Melee" then
                hum:EquipTool(tool)
                -- print("✅ Auto Equipped Melee:", tool.Name)
                break -- เมื่อเจอแล้วให้หยุดลูปทันที
            end
        end
    end
end

-- รันระบบตรวจสอบตลอดเวลา
task.spawn(function()
    while true do
        pcall(function()
            AutoEquipMelee()
            task.wait(0.5)
        end)
    end
end)
                  
