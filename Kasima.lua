-- ==========================================================
-- DELTA EXECUTOR - AUTOMATIC FOV AIMBOT + QUICK SWITCH BTN
-- ==========================================================

local Players, Workspace, SoundService = game:GetService("Players"), game:GetService("Workspace"), game:GetService("SoundService")
local UserInputService, RunService, Lighting = game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("Lighting")
local LocalPlayer, Camera = Players.LocalPlayer, Workspace.CurrentCamera

-- 1. UTILS & GUI
local sound = Instance.new("Sound", SoundService)
sound.SoundId = "rbxassetid://139262038476728"
sound.Volume = 1

local function playSound() pcall(function() sound:Play() end) end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name, ScreenGui.ResetOnSpawn = "DeltaCustomMenu", false
pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local function createUI(cls, props)
    local obj = Instance.new(cls)
    for k, v in pairs(props) do obj[k] = v end
    return obj
end

local MainFrame = createUI("Frame", {Name = "MainFrame", Size = UDim2.new(0, 360, 0, 440), Position = UDim2.new(0.5, -180, 0.5, -220), BackgroundColor3 = Color3.fromRGB(25, 25, 30), BorderSizePixel = 0, Parent = ScreenGui})
createUI("UICorner", {CornerRadius = UDim.new(0, 10), Parent = MainFrame})
createUI("UIStroke", {Color = Color3.fromRGB(0, 170, 255), Thickness = 1.5, Parent = MainFrame})

local Header = createUI("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(35, 35, 42), BorderSizePixel = 0, Parent = MainFrame})
createUI("UICorner", {CornerRadius = UDim.new(0, 10), Parent = Header})
createUI("TextLabel", {Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, Text = "DELTA MENU - ULTIMATE PRO", TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = Header})

local CloseBtn = createUI("TextButton", {Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -35, 0.5, -15), BackgroundTransparency = 1, Text = "✕", TextColor3 = Color3.fromRGB(200, 200, 200), TextSize = 18, Font = Enum.Font.GothamBold, Parent = Header})

-- NÚT BẬT MENU TRÊN MÀN HÌNH CHÍNH
local ToggleBtn = createUI("TextButton", {Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 20, 0.4, 0), BackgroundColor3 = Color3.fromRGB(0, 170, 255), Text = "MENU", TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 12, Parent = ScreenGui})
createUI("UICorner", {CornerRadius = UDim.new(1, 0), Parent = ToggleBtn})

-- NÚT ĐỔI MỤC TIÊU TRÊN MÀN HÌNH CHÍNH (QUICK SWITCH BUTTON)
local TargetSwitchScreenBtn = createUI("TextButton", {Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 20, 0.4, 60), BackgroundColor3 = Color3.fromRGB(255, 140, 0), Text = "🔄\nĐỔI", TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 11, Parent = ScreenGui})
createUI("UICorner", {CornerRadius = UDim.new(1, 0), Parent = TargetSwitchScreenBtn})
createUI("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1.5, Parent = TargetSwitchScreenBtn})

-- 2. TABS & CONTAINERS
local TabContainer = createUI("Frame", {Size = UDim2.new(1, -20, 0, 30), Position = UDim2.new(0, 10, 0, 45), BackgroundTransparency = 1, Parent = MainFrame})
local ScrollList = createUI("ScrollingFrame", {Size = UDim2.new(1, -20, 1, -90), Position = UDim2.new(0, 10, 0, 80), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, Parent = MainFrame})
local ModsContainer = createUI("ScrollingFrame", {Size = UDim2.new(1, -20, 1, -90), Position = UDim2.new(0, 10, 0, 80), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ScrollBarThickness = 4, Parent = MainFrame})

local UIListLayout = createUI("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5), Parent = ScrollList})
local ModsLayout = createUI("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = ModsContainer})

UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() ScrollList.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y) end)
ModsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() ModsContainer.CanvasSize = UDim2.new(0, 0, 0, ModsLayout.AbsoluteContentSize.Y) end)

local tabs = {}
local function createTabBtn(text, pos, tabName)
    local btn = createUI("TextButton", {Size = UDim2.new(0.32, 0, 1, 0), Position = pos, BackgroundColor3 = (tabName == "Players" and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(45, 45, 55)), Text = text, TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 11, Parent = TabContainer})
    createUI("UICorner", {CornerRadius = UDim.new(0, 6), Parent = btn})
    tabs[tabName] = btn
    return btn
end

local PlayerTabBtn = createTabBtn("Người Chơi", UDim2.new(0, 0, 0, 0), "Players")
local NpcTabBtn = createTabBtn("NPCs", UDim2.new(0.34, 0, 0, 0), "NPCs")
local ModsTabBtn = createTabBtn("Tiện Ích", UDim2.new(0.68, 0, 0, 0), "Mods")

-- 3. TELEPORT SYSTEM
local currentTab = "Players"
local function teleportTo(cf)
    if cf and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        playSound()
        LocalPlayer.Character.HumanoidRootPart.CFrame = cf + Vector3.new(0, 3, 0)
    end
end

local function refreshList()
    for _, c in pairs(ScrollList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    if currentTab == "Players" then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local btn = createUI("TextButton", {Size = UDim2.new(1, -8, 0, 30), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Text = "  " .. p.DisplayName .. " (@" .. p.Name .. ")", TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = ScrollList})
                createUI("UICorner", {CornerRadius = UDim.new(0, 5), Parent = btn})
                btn.MouseButton1Click:Connect(function() if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then teleportTo(p.Character.HumanoidRootPart.CFrame) end end)
            end
        end
    elseif currentTab == "NPCs" then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Humanoid") and obj.Parent ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj.Parent) and obj.Parent:FindFirstChild("HumanoidRootPart") then
                local model = obj.Parent
                local btn = createUI("TextButton", {Size = UDim2.new(1, -8, 0, 30), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Text = "  [NPC] " .. model.Name, TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = ScrollList})
                createUI("UICorner", {CornerRadius = UDim.new(0, 5), Parent = btn})
                btn.MouseButton1Click:Connect(function() if model:FindFirstChild("HumanoidRootPart") then teleportTo(model.HumanoidRootPart.CFrame) end end)
            end
        end
    end
end

Players.PlayerAdded:Connect(function(p) if currentTab == "Players" then refreshList() end p.CharacterAdded:Connect(function() if currentTab == "Players" then refreshList() end end) end)
Players.PlayerRemoving:Connect(function() if currentTab == "Players" then refreshList() end end)
Workspace.DescendantAdded:Connect(function(d) if d:IsA("Humanoid") and currentTab == "NPCs" then task.wait(0.2); refreshList() end end)
Workspace.DescendantRemoving:Connect(function(d) if d:IsA("Humanoid") and currentTab == "NPCs" then task.wait(0.2); refreshList() end end)

-- 4. MODS SYSTEM (AIMBOT, SHADERS, SPEED, FLY, ESP, NOCLIP, FPS)
local function createToggleMod(title, callback)
    local btn = createUI("TextButton", {Size = UDim2.new(1, -8, 0, 35), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Text = "  " .. title .. ": [ TẮT ]", TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = ModsContainer})
    createUI("UICorner", {CornerRadius = UDim.new(0, 6), Parent = btn})
    local enabled = false
    btn.MouseButton1Click:Connect(function()
        playSound()
        enabled = not enabled
        btn.Text = "  " .. title .. (enabled and ": [ BẬT ]" or ": [ TẮT ]")
        btn.BackgroundColor3 = enabled and Color3.fromRGB(0, 120, 180) or Color3.fromRGB(35, 35, 45)
        callback(enabled)
    end)
end

-- FOV CIRCLE DRAWING
local fovRadius = 90
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1.5
fovCircle.Color = Color3.fromRGB(0, 255, 150)
fovCircle.Filled = false
fovCircle.Transparency = 1
fovCircle.Visible = false
fovCircle.Radius = fovRadius

-- AUTOMATIC AIMBOT & TARGET SWITCHING
local aimbotEnabled = false
local aimPartIndex, aimParts = 1, {"Head", "UpperTorso", "HumanoidRootPart"}
local aimPartNames = {Head = "Đầu", UpperTorso = "Ngực", HumanoidRootPart = "Bụng/Thân"}

local targetIndex = 1

createToggleMod("Tự Động Aim Trong Vòng (Auto Aim)", function(state)
    aimbotEnabled = state
    fovCircle.Visible = state
    targetIndex = 1
end)

-- SỰ KIỆN ĐỔI MỤC TIÊU BẰNG NÚT NGOÀI MÀN HÌNH
TargetSwitchScreenBtn.MouseButton1Click:Connect(function()
    playSound()
    targetIndex = targetIndex + 1
end)

local AimPartBtn = createUI("TextButton", {Size = UDim2.new(1, -8, 0, 35), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Text = "  Bộ phận Aim: [ Head (Đầu) ]", TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = ModsContainer})
createUI("UICorner", {CornerRadius = UDim.new(0, 6), Parent = AimPartBtn})

AimPartBtn.MouseButton1Click:Connect(function()
    playSound()
    aimPartIndex = (aimPartIndex % #aimParts) + 1
    local selectedPart = aimParts[aimPartIndex]
    AimPartBtn.Text = "  Bộ phận Aim: [ " .. selectedPart .. " (" .. aimPartNames[selectedPart] .. ") ]"
end)

local function getTargetPart(char, targetName)
    if targetName == "UpperTorso" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    elseif targetName == "Head" then
        return char:FindFirstChild("Head")
    else
        return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    end
end

local function getTargetInFOV()
    local validTargets = {}
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local currentTargetPartName = aimParts[aimPartIndex]

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local part = getTargetPart(player.Character, currentTargetPartName)
            if part then
                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if distance <= fovRadius then
                        table.insert(validTargets, {Part = part, Dist = distance})
                    end
                end
            end
        end
    end

    if #validTargets == 0 then return nil end

    table.sort(validTargets, function(a, b) return a.Dist < b.Dist end)

    local selectedIdx = ((targetIndex - 1) % #validTargets) + 1
    return validTargets[selectedIdx].Part
end

RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    fovCircle.Position = screenCenter

    if aimbotEnabled then
        local targetPart = getTargetInFOV()
        if targetPart then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
        end
    end
end)

-- SHADER SYSTEM
local shaderIndex, shaderModes = 1, {"Mặc định", "Vibrant (Rực Rỡ)", "Cyberpunk (Đêm)", "Realistic Ultra"}
local ShaderBtn = createUI("TextButton", {Size = UDim2.new(1, -8, 0, 35), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Text = "  Shader: [ Mặc định ]", TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = ModsContainer})
createUI("UICorner", {CornerRadius = UDim.new(0, 6), Parent = ShaderBtn})

ShaderBtn.MouseButton1Click:Connect(function()
    playSound()
    shaderIndex = (shaderIndex % #shaderModes) + 1
    local mode = shaderModes[shaderIndex]
    ShaderBtn.Text = "  Shader: [ " .. mode .. " ]"
    for _, child in pairs(Lighting:GetChildren()) do if child.Name == "DeltaShader" then child:Destroy() end end
    
    if mode == "Mặc định" then
        Lighting.GlobalShadows, Lighting.Brightness, Lighting.ClockTime = true, 2, 14
    elseif mode == "Vibrant (Rực Rỡ)" then
        Lighting.Brightness = 2.5
        createUI("ColorCorrectionEffect", {Name = "DeltaShader", Saturation = 0.4, Contrast = 0.15, Brightness = 0.05, Parent = Lighting})
        createUI("BloomEffect", {Name = "DeltaShader", Intensity = 0.4, Size = 24, Threshold = 0.8, Parent = Lighting})
    elseif mode == "Cyberpunk (Đêm)" then
        Lighting.ClockTime, Lighting.Brightness = 0, 1.2
        createUI("ColorCorrectionEffect", {Name = "DeltaShader", Saturation = 0.5, Contrast = 0.3, TintColor = Color3.fromRGB(220, 230, 255), Parent = Lighting})
        createUI("BloomEffect", {Name = "DeltaShader", Intensity = 0.8, Size = 32, Threshold = 0.4, Parent = Lighting})
    elseif mode == "Realistic Ultra" then
        Lighting.Brightness = 3
        pcall(function() Lighting.Technology = Enum.Technology.Future end)
        createUI("ColorCorrectionEffect", {Name = "DeltaShader", Saturation = 0.2, Contrast = 0.1, Parent = Lighting})
        createUI("SunRaysEffect", {Name = "DeltaShader", Intensity = 0.25, Spread = 1, Parent = Lighting})
        local atm = Lighting:FindFirstChildOfClass("Atmosphere") or createUI("Atmosphere", {Parent = Lighting})
        atm.Name, atm.Density, atm.Offset = "DeltaShader", 0.3, 0.25
    end
end)

-- FLY V3
createToggleMod("Tính Năng Bay (Fly V3)", function(state)
    if state then pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/XNEOFF/FlyGuiV3/main/FlyGuiV3.txt"))() end)
    else pcall(function() for _, g in pairs(LocalPlayer.PlayerGui:GetChildren()) do if g.Name == "FlyGuiV3" or (g:FindFirstChild("MainFrame") and g.Name ~= "DeltaCustomMenu") then g:Destroy() end end end) end
end)

-- SPEED CONTROL
local baseSpeed, currentSpeed, speedEnabled = 16, 16, false
local function getSpeed() return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and math.floor(LocalPlayer.Character.Humanoid.WalkSpeed) or 16 end
baseSpeed = getSpeed(); currentSpeed = baseSpeed

local SliderFrame = createUI("Frame", {Size = UDim2.new(1, -8, 0, 50), BackgroundColor3 = Color3.fromRGB(35, 35, 45), Parent = ModsContainer})
createUI("UICorner", {CornerRadius = UDim.new(0, 6), Parent = SliderFrame})
local SliderLabel = createUI("TextLabel", {Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 5), BackgroundTransparency = 1, Text = "Tốc độ: " .. currentSpeed, TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = SliderFrame})
local SliderBack = createUI("Frame", {Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 0, 30), BackgroundColor3 = Color3.fromRGB(20, 20, 25), Parent = SliderFrame})
createUI("UICorner", {CornerRadius = UDim.new(1, 0), Parent = SliderBack})
local SliderFill = createUI("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 170, 255), Parent = SliderBack})
createUI("UICorner", {CornerRadius = UDim.new(1, 0), Parent = SliderFill})

local sliding = false
local function updateSlider(input)
    local pos = math.clamp((input.Position.X - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X, 0, 1)
    SliderFill.Size = UDim2.new(pos, 0, 1, 0)
    currentSpeed = math.floor(baseSpeed + (pos * 184))
    SliderLabel.Text = "Tốc độ: " .. currentSpeed
end

SliderBack.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sliding = true; updateSlider(i) end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then sliding = false end end)
UserInputService.InputChanged:Connect(function(i) if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then updateSlider(i) end end)

createToggleMod("Kích Hoạt Tốc Độ Mới", function(state) speedEnabled = state; if not speedEnabled then baseSpeed = getSpeed() end end)

local function setupSpeedTracker(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        baseSpeed = math.floor(hum.WalkSpeed)
        if not speedEnabled then currentSpeed = baseSpeed; SliderLabel.Text = "Tốc độ: " .. currentSpeed end
        hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if not speedEnabled then baseSpeed = math.floor(hum.WalkSpeed); currentSpeed = baseSpeed; SliderLabel.Text = "Tốc độ: " .. currentSpeed end
        end)
    end
end
if LocalPlayer.Character then setupSpeedTracker(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(setupSpeedTracker)

RunService.RenderStepped:Connect(function()
    if speedEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = currentSpeed
    end
end)

-- NOCLIP & FPS BOOST
local noclipEnabled = false
createToggleMod("Đi Xuyên Tường (Noclip)", function(state) noclipEnabled = state end)
RunService.Stepped:Connect(function()
    if noclipEnabled and LocalPlayer.Character then
        for _, p in pairs(LocalPlayer.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
    end
end)

createToggleMod("Giảm Lag (FPS Boost)", function(state)
    if state then
        Lighting.GlobalShadows, Lighting.FogEnd = false, 9e9
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material, v.Reflectance = Enum.Material.Plastic, 0
            elseif v:IsA("Decal") or v:IsA("Texture") then v:Destroy()
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false end
        end
    end
end)

-- ESP SYSTEM
local pEsp, npcEsp, itemEsp = false, false, false
local function clearESP(flag, name)
    if not flag then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:FindFirstChild(name) then obj[name]:Destroy() end
            if obj:FindFirstChild("DeltaTag") then obj.DeltaTag:Destroy() end
        end
    end
end

createToggleMod("Định Vị Người Chơi (ESP Xanh)", function(s) pEsp = s; clearESP(s, "DeltaESP") end)
createToggleMod("Định Vị NPCs (ESP Đỏ)", function(s) npcEsp = s; clearESP(s, "DeltaNPCESP") end)
createToggleMod("Định Vị Vật Phẩm (ESP Vàng)", function(s) itemEsp = s; clearESP(s, "DeltaItemESP") end)

local function updateTag(part, text)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or not part then return end
    local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - part.Position).Magnitude)
    local tag = part:FindFirstChild("DeltaTag") or createUI("BillboardGui", {Name = "DeltaTag", Size = UDim2.new(0, 150, 0, 30), StudsOffset = Vector3.new(0, 2.5, 0), AlwaysOnTop = true, Adornee = part, Parent = part})
    local lbl = tag:FindFirstChild("TagText") or createUI("TextLabel", {Name = "TagText", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeTransparency = 0, Font = Enum.Font.GothamBold, TextSize = 12, Parent = tag})
    lbl.Text = text .. " [" .. dist .. "m]"
end

RunService.RenderStepped:Connect(function()
    if pEsp then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                if not p.Character:FindFirstChild("DeltaESP") then createUI("Highlight", {Name = "DeltaESP", Adornee = p.Character, FillColor = Color3.fromRGB(0, 170, 255), FillTransparency = 0.5, Parent = p.Character}) end
                local hrp = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Head")
                if hrp then updateTag(hrp, p.DisplayName) end
            end
        end
    end
    if npcEsp then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Humanoid") and obj.Parent ~= LocalPlayer.Character and not Players:GetPlayerFromCharacter(obj.Parent) and obj.Parent:FindFirstChild("HumanoidRootPart") then
                local m = obj.Parent
                if not m:FindFirstChild("DeltaNPCESP") then createUI("Highlight", {Name = "DeltaNPCESP", Adornee = m, FillColor = Color3.fromRGB(255, 50, 50), FillTransparency = 0.5, Parent = m}) end
                local hrp = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
                if hrp then updateTag(hrp, "[NPC] " .. m.Name) end
            end
        end
    end
    if itemEsp then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Tool") and not obj:IsDescendantOf(LocalPlayer.Character) then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildOfClass("BasePart")
                if handle then
                    if not handle:FindFirstChild("DeltaItemESP") then createUI("Highlight", {Name = "DeltaItemESP", Adornee = obj, FillColor = Color3.fromRGB(255, 215, 0), FillTransparency = 0.3, Parent = handle}) end
                    updateTag(handle, "[Item] " .. obj.Name)
                end
            end
        end
    end
end)

-- 5. MENU CONTROLS & DRAGGABLE
local function switchTab(name)
    playSound(); currentTab = name
    for k, btn in pairs(tabs) do btn.BackgroundColor3 = (k == name and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(45, 45, 55)) end
    ScrollList.Visible = (name ~= "Mods")
    ModsContainer.Visible = (name == "Mods")
    if name ~= "Mods" then refreshList() end
end

PlayerTabBtn.MouseButton1Click:Connect(function() switchTab("Players") end)
NpcTabBtn.MouseButton1Click:Connect(function() switchTab("NPCs") end)
ModsTabBtn.MouseButton1Click:Connect(function() switchTab("Mods") end)

local function toggleMenu()
    playSound()
    MainFrame.Visible = not MainFrame.Visible
    if MainFrame.Visible and currentTab ~= "Mods" then refreshList() end
end

ToggleBtn.MouseButton1Click:Connect(toggleMenu)
CloseBtn.MouseButton1Click:Connect(toggleMenu)
UserInputService.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.K then toggleMenu() end end)

local dragging, dragInput, dragStart, startPos
Header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, MainFrame.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
Header.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dragInput = i end end)
UserInputService.InputChanged:Connect(function(i)
    if i == dragInput and dragging then
        local delta = i.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

refreshList()
