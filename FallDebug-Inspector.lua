--// FALL-DEBUG: Dev Tool & Remote Inspector (Mobile & PC Ready)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Proteksi UI Parent
local GuiParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("FallDebugInspector") then
    GuiParent.FallDebugInspector:Destroy()
end

-- State Variables
local SpyEnabled = true
local InspectMode = false
local MaxLogs = 40
local LogCount = 0

-- Utility: Dapatkan Full Path Instance
local function GetFullPath(inst)
    if not inst then return "nil" end
    local path = inst.Name
    local current = inst.Parent
    while current and current ~= game do
        path = current.Name .. "." .. path
        current = current.Parent
    end
    return "game." .. path
end

-- Utility: Format Arguments ke String
local function FormatArgs(args)
    local parts = {}
    for i, v in ipairs(args) do
        local t = typeof(v)
        if t == "string" then
            table.insert(parts, string.format("%q", v))
        elseif t == "Instance" then
            table.insert(parts, GetFullPath(v))
        elseif t == "Vector3" then
            table.insert(parts, string.format("Vector3.new(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z))
        elseif t == "CFrame" then
            table.insert(parts, string.format("CFrame.new(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z))
        else
            table.insert(parts, tostring(v))
        end
    end
    return table.concat(parts, ", ")
end

--// UI CREATION (Dark Neon Green Theme)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FallDebugInspector"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = GuiParent

-- Floating Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 48, 0, 48)
ToggleBtn.Position = UDim2.new(0.03, 0, 0.25, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(15, 18, 22)
ToggleBtn.Text = "DEV"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 140)
ToggleBtn.Font = Enum.Font.Code
ToggleBtn.TextSize = 14
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner", ToggleBtn)
ToggleCorner.CornerRadius = UDim.new(1, 0)
local ToggleStroke = Instance.new("UIStroke", ToggleBtn)
ToggleStroke.Color = Color3.fromRGB(0, 255, 140)
ToggleStroke.Thickness = 1.5

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 430, 0, 290)
MainFrame.Position = UDim2.new(0.5, -215, 0.5, -145)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(0, 255, 140)
MainStroke.Thickness = 1.5

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 34)
Header.BackgroundColor3 = Color3.fromRGB(18, 22, 28)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.6, 0, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "FALL-DEBUG // INSPECTOR v1.0"
Title.TextColor3 = Color3.fromRGB(0, 255, 140)
Title.Font = Enum.Font.Code
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Live Stats Label (FPS | Ping | Mem)
local StatsLabel = Instance.new("TextLabel")
StatsLabel.Size = UDim2.new(0.38, -10, 1, 0)
StatsLabel.Position = UDim2.new(0.62, 0, 0, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.Text = "FPS: 60 | 0ms"
StatsLabel.TextColor3 = Color3.fromRGB(180, 220, 200)
StatsLabel.Font = Enum.Font.Code
StatsLabel.TextSize = 11
StatsLabel.TextXAlignment = Enum.TextXAlignment.Right
StatsLabel.Parent = Header

-- Toolbar Buttons
local Toolbar = Instance.new("Frame")
Toolbar.Size = UDim2.new(1, -20, 0, 30)
Toolbar.Position = UDim2.new(0, 10, 0, 40)
Toolbar.BackgroundTransparency = 1
Toolbar.Parent = MainFrame

local function CreateBtn(text, posScale, sizeScale, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(sizeScale, -4, 1, 0)
    btn.Position = UDim2.new(posScale, 2, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(22, 27, 34)
    btn.Text = text
    btn.TextColor3 = color or Color3.fromRGB(230, 230, 230)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.Parent = Toolbar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = color or Color3.fromRGB(60, 70, 80)
    stroke.Thickness = 1
    return btn
end

local SpyBtn = CreateBtn("SPY: ON", 0, 0.25, Color3.fromRGB(0, 255, 140))
local InspectBtn = CreateBtn("INSPECT: OFF", 0.25, 0.30, Color3.fromRGB(255, 200, 70))
local ClearBtn = CreateBtn("CLEAR LOG", 0.55, 0.23, Color3.fromRGB(255, 90, 90))
local HideBtn = CreateBtn("HIDE", 0.78, 0.22, Color3.fromRGB(160, 170, 180))

-- Log ScrollingFrame
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Size = UDim2.new(1, -20, 1, -82)
LogScroll.Position = UDim2.new(0, 10, 0, 76)
LogScroll.BackgroundColor3 = Color3.fromRGB(8, 10, 13)
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 4
LogScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 140)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.Parent = MainFrame
Instance.new("UICorner", LogScroll).CornerRadius = UDim.new(0, 6)

local UIList = Instance.new("UIListLayout", LogScroll)
UIList.Padding = UDim.new(0, 5)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

local UIPad = Instance.new("UIPadding", LogScroll)
UIPad.PaddingTop = UDim.new(0, 6)
UIPad.PaddingLeft = UDim.new(0, 6)
UIPad.PaddingRight = UDim.new(0, 6)

-- Fungsi Tambah Log Item
local function AddLogEntry(tag, titleText, detailText, copyCode)
    LogCount += 1
    if LogCount > MaxLogs then
        local first = LogScroll:FindFirstChildOfClass("Frame")
        if first then first:Destroy() end
    end

    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, -4, 0, 46)
    Card.BackgroundColor3 = Color3.fromRGB(18, 22, 28)
    Card.BorderSizePixel = 0
    Card.LayoutOrder = -LogCount
    Card.Parent = LogScroll
    Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

    local TagLabel = Instance.new("TextLabel")
    TagLabel.Size = UDim2.new(1, -65, 0, 20)
    TagLabel.Position = UDim2.new(0, 8, 0, 3)
    TagLabel.BackgroundTransparency = 1
    TagLabel.Text = string.format("[%s] %s", tag, titleText)
    TagLabel.TextColor3 = tag == "PART" and Color3.fromRGB(255, 200, 70) or Color3.fromRGB(0, 255, 140)
    TagLabel.Font = Enum.Font.Code
    TagLabel.TextSize = 11
    TagLabel.TextXAlignment = Enum.TextXAlignment.Left
    TagLabel.TextTruncate = Enum.TextTruncate.AtEnd
    TagLabel.Parent = Card

    local DetailLabel = Instance.new("TextLabel")
    DetailLabel.Size = UDim2.new(1, -65, 0, 20)
    DetailLabel.Position = UDim2.new(0, 8, 0, 22)
    DetailLabel.BackgroundTransparency = 1
    DetailLabel.Text = detailText
    DetailLabel.TextColor3 = Color3.fromRGB(170, 180, 190)
    DetailLabel.Font = Enum.Font.Code
    DetailLabel.TextSize = 10
    DetailLabel.TextXAlignment = Enum.TextXAlignment.Left
    DetailLabel.TextTruncate = Enum.TextTruncate.AtEnd
    DetailLabel.Parent = Card

    local CopyBtn = Instance.new("TextButton")
    CopyBtn.Size = UDim2.new(0, 50, 0, 30)
    CopyBtn.Position = UDim2.new(1, -56, 0.5, -15)
    CopyBtn.BackgroundColor3 = Color3.fromRGB(28, 35, 44)
    CopyBtn.Text = "COPY"
    CopyBtn.TextColor3 = Color3.fromRGB(0, 255, 140)
    CopyBtn.Font = Enum.Font.Code
    CopyBtn.TextSize = 10
    CopyBtn.Parent = Card
    Instance.new("UICorner", CopyBtn).CornerRadius = UDim.new(0, 4)

    CopyBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(copyCode)
            CopyBtn.Text = "OK!"
            task.wait(0.8)
            CopyBtn.Text = "COPY"
        end
    end)
end

--// DRAG SYSTEM (Support Touch Mobile & Mouse PC)
local function MakeDraggable(dragHandle, targetFrame)
    local dragging, dragInput, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

MakeDraggable(Header, MainFrame)
MakeDraggable(ToggleBtn, ToggleBtn)

--// BUTTON EVENTS
ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

HideBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

SpyBtn.MouseButton1Click:Connect(function()
    SpyEnabled = not SpyEnabled
    SpyBtn.Text = SpyEnabled and "SPY: ON" or "SPY: OFF"
    SpyBtn.TextColor3 = SpyEnabled and Color3.fromRGB(0, 255, 140) or Color3.fromRGB(150, 150, 150)
end)

InspectBtn.MouseButton1Click:Connect(function()
    InspectMode = not InspectMode
    InspectBtn.Text = InspectMode and "INSPECT: ON" or "INSPECT: OFF"
    InspectBtn.TextColor3 = InspectMode and Color3.fromRGB(0, 255, 140) or Color3.fromRGB(255, 200, 70)
end)

ClearBtn.MouseButton1Click:Connect(function()
    for _, child in ipairs(LogScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    LogCount = 0
end)

--// PART INSPECTOR (Tap / Click Object di Map)
local HighlightBox = Instance.new("SelectionBox")
HighlightBox.Color3 = Color3.fromRGB(0, 255, 140)
HighlightBox.LineThickness = 0.05
HighlightBox.Parent = GuiParent

Mouse.Button1Down:Connect(function()
    if not InspectMode then return end
    local target = Mouse.Target
    if target then
        HighlightBox.Adornee = target
        local fullPath = GetFullPath(target)
        local posStr = string.format("%.1f, %.1f, %.1f", target.Position.X, target.Position.Y, target.Position.Z)
        local sizeStr = string.format("%.1fx%.1fx%.1f", target.Size.X, target.Size.Y, target.Size.Z)
        AddLogEntry(
            "PART",
            target.Name .. " (" .. target.ClassName .. ")",
            "Pos: " .. posStr .. " | Size: " .. sizeStr,
            fullPath
        )
    else
        HighlightBox.Adornee = nil
    end
end)

--// REMOTE SPY HOOK (__namecall)
if hookmetamethod and getnamecallmethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = {...}

        if SpyEnabled and not checkcaller() and (method == "FireServer" or method == "InvokeServer") then
            local fullPath = GetFullPath(self)
            local formattedArgs = FormatArgs(args)
            local generatedCode = string.format("%s:%s(%s)", fullPath, method, formattedArgs)

            task.spawn(function()
                AddLogEntry(
                    method == "FireServer" and "FIRE" or "INVOKE",
                    self.Name,
                    "Args: (" .. formattedArgs .. ")",
                    generatedCode
                )
            end)
        end

        return oldNamecall(self, ...)
    end)
else
    AddLogEntry("WARN", "Executor Limit", "hookmetamethod tidak didukung executor ini (hanya Part Inspector & Stats aktif)", "")
end

--// LIVE PERFORMANCE MONITOR
local frames = 0
local lastTime = tick()
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick() - lastTime >= 1 then
        local fps = frames
        frames = 0
        lastTime = tick()
        local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        local mem = math.floor(Stats:GetTotalMemoryUsageMb())
        StatsLabel.Text = string.format("FPS:%d | %dms | %dMB", fps, ping, mem)
    end
end)

AddLogEntry("SYS", "Inspector Ready", "Klik INSPECT untuk cek Part, atau tunggu RemoteEvent berjalan.", "")
