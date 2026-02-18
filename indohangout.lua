--[[
    Indo Camp - Teleport Player with ESP + Fluent UI
    by xKilluaBOT
    Version: 3.0 - Fluent UI with Custom Background
]]

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

local Window = Fluent:CreateWindow({
    Title = "xKilluaBOT - Indo Camp v3.0",
    SubTitle = "ESP | Teleport | Cam Player | Save Position",
    TabWidth = 160,
    Size = UDim2.new(0, 800, 0, 600),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

-- Add background image
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BackgroundGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local backgroundImage = Instance.new("ImageLabel")
backgroundImage.Name = "Background"
backgroundImage.Size = UDim2.new(1, 0, 1, 0)
backgroundImage.Image = "https://i.imgur.com/uv8LPWA.png"
backgroundImage.BackgroundTransparency = 1
backgroundImage.ZIndex = -1
backgroundImage.Parent = screenGui

-- Variables
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local player = Players.LocalPlayer
local playerList = {}
local isRefreshing = false

getgenv().SelectedPlayer = nil
getgenv().SortAlphabetically = true
getgenv().SearchQuery = ""

-- ESP Variables
getgenv().ESPEnabled = false
getgenv().ESPBoxes = true
getgenv().ESPNames = true
getgenv().ESPDistance = true
getgenv().ESPHealth = true
getgenv().ESPTracers = true
getgenv().ESPColor = Color3.fromRGB(255, 0, 0)
getgenv().TracerColor = Color3.fromRGB(255, 255, 255)

-- Cam Player Variables
getgenv().CamPlayerEnabled = false
getgenv().CamPlayerTarget = nil
local camPlayerConnection = nil
local originalCameraType = nil

-- Save Position Variables
getgenv().SavedPosition = nil
local savedPositionCFrame = nil

local espObjects = {}
local tracerObjects = {}

-- Function to update player list
local function updatePlayerList(searchFilter)
   local fullPlayerList = {}
   playerList = {"None"}
   
   for _, plr in pairs(Players:GetPlayers()) do
      if plr ~= player then
         table.insert(fullPlayerList, plr.Name)
      end
   end
   
   if getgenv().SortAlphabetically then
      table.sort(fullPlayerList, function(a, b)
         return a:lower() < b:lower()
      end)
   end
   
   if searchFilter and searchFilter ~= "" then
      local filtered = {}
      for _, name in pairs(fullPlayerList) do
         if name:lower():find(searchFilter:lower()) then
            table.insert(filtered, name)
         end
      end
      fullPlayerList = filtered
   end
   
   for _, name in pairs(fullPlayerList) do
      table.insert(playerList, name)
   end
   
   return playerList
end

-- Save Position Functions
local function saveCurrentPosition()
   if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
      Fluent:Notify({
         Title = "Error",
         Content = "Character not loaded!",
         Duration = 2,
      })
      return
   end
   
   savedPositionCFrame = player.Character.HumanoidRootPart.CFrame
   getgenv().SavedPosition = savedPositionCFrame
   
   Fluent:Notify({
      Title = "Position Saved!",
      Content = "Position saved successfully",
      Duration = 2,
   })
   
   print("[xKilluaBOT] Position saved!")
end

local function backToSavedPosition()
   if not getgenv().SavedPosition then
      Fluent:Notify({
         Title = "Error",
         Content = "No position saved!",
         Duration = 2,
      })
      return
   end
   
   if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
      Fluent:Notify({
         Title = "Error",
         Content = "Character not loaded!",
         Duration = 2,
      })
      return
   end
   
   player.Character.HumanoidRootPart.CFrame = getgenv().SavedPosition
   
   Fluent:Notify({
      Title = "Teleported!",
      Content = "Returned to saved position",
      Duration = 2,
   })
   
   print("[xKilluaBOT] Teleported to saved position!")
end

-- Cam Player Functions
local function enableCamPlayer(targetPlayerName)
   if getgenv().CamPlayerEnabled then return end
   
   local targetPlayer = Players:FindFirstChild(targetPlayerName)
   if not targetPlayer or not targetPlayer.Character then
      Fluent:Notify({
         Title = "Error",
         Content = "Player not found!",
         Duration = 2,
      })
      return
   end
   
   getgenv().CamPlayerEnabled = true
   getgenv().CamPlayerTarget = targetPlayerName
   originalCameraType = Camera.CameraType
   
   camPlayerConnection = RunService.RenderStepped:Connect(function()
      if not getgenv().CamPlayerEnabled then return end
      
      local target = Players:FindFirstChild(getgenv().CamPlayerTarget)
      if not target or not target.Character or not target.Character:FindFirstChild("Head") then
         disableCamPlayer()
         return
      end
      
      local targetHead = target.Character.Head
      Camera.CFrame = CFrame.new(
         targetHead.Position + targetHead.CFrame.LookVector * 5 + Vector3.new(0, 2, 0),
         targetHead.Position
      )
      Camera.CameraType = Enum.CameraType.Fixed
   end)
   
   Fluent:Notify({
      Title = "Cam Player ON",
      Content = "Viewing: " .. targetPlayerName,
      Duration = 2,
   })
end

local function disableCamPlayer()
   if not getgenv().CamPlayerEnabled then return end
   
   getgenv().CamPlayerEnabled = false
   getgenv().CamPlayerTarget = nil
   
   if camPlayerConnection then
      camPlayerConnection:Disconnect()
      camPlayerConnection = nil
   end
   
   if originalCameraType then
      Camera.CameraType = originalCameraType
   end
   
   Fluent:Notify({
      Title = "Cam Player OFF",
      Content = "Camera reset to normal",
      Duration = 2,
   })
end

-- ESP Functions
local function createESP(targetPlayer)
   if espObjects[targetPlayer] then return end
   
   -- Highlight
   local highlight = Instance.new("Highlight")
   highlight.Name = "ESP_Highlight"
   highlight.FillColor = getgenv().ESPColor
   highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
   highlight.FillTransparency = 0.5
   highlight.OutlineTransparency = 0
   highlight.Enabled = true
   
   -- Billboard
   local billboardGui = Instance.new("BillboardGui")
   billboardGui.Name = "ESP_Billboard"
   billboardGui.AlwaysOnTop = true
   billboardGui.Size = UDim2.new(0, 200, 0, 50)
   billboardGui.StudsOffset = Vector3.new(0, 3, 0)
   
   local textLabel = Instance.new("TextLabel")
   textLabel.Name = "ESP_Label"
   textLabel.Size = UDim2.new(1, 0, 1, 0)
   textLabel.BackgroundTransparency = 1
   textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
   textLabel.TextStrokeTransparency = 0
   textLabel.TextSize = 16
   textLabel.Font = Enum.Font.SourceSansBold
   textLabel.Parent = billboardGui
   
   espObjects[targetPlayer] = {
      highlight = highlight,
      billboard = billboardGui,
      label = textLabel
   }
end

local function createTracer(targetPlayer)
   if tracerObjects[targetPlayer] then return end
   
   local line = Drawing.new("Line")
   line.Thickness = 2
   line.Transparency = 1
   line.Color = getgenv().TracerColor
   line.Visible = false
   
   tracerObjects[targetPlayer] = line
end

local function updateESP()
   for _, targetPlayer in pairs(Players:GetPlayers()) do
      if targetPlayer ~= player and targetPlayer.Character then
         local char = targetPlayer.Character
         local humanoid = char:FindFirstChild("Humanoid")
         local rootPart = char:FindFirstChild("HumanoidRootPart")
         
         if getgenv().ESPEnabled then
            -- Create ESP if doesn't exist
            if not espObjects[targetPlayer] then
               createESP(targetPlayer)
            end
            
            if not tracerObjects[targetPlayer] then
               createTracer(targetPlayer)
            end
            
            local esp = espObjects[targetPlayer]
            local tracer = tracerObjects[targetPlayer]
            
            -- Update Highlight
            if esp.highlight and char then
               esp.highlight.Parent = char
               esp.highlight.Enabled = getgenv().ESPBoxes
               esp.highlight.FillColor = getgenv().ESPColor
            end
            
            -- Update Billboard
            if esp.billboard and rootPart then
               esp.billboard.Parent = rootPart
               esp.billboard.Enabled = getgenv().ESPNames or getgenv().ESPDistance or getgenv().ESPHealth
               
               local text = ""
               if getgenv().ESPNames then
                  text = text .. targetPlayer.Name .. "\n"
               end
               if getgenv().ESPDistance and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                  local distance = (player.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude
                  text = text .. math.floor(distance) .. "m\n"
               end
               if getgenv().ESPHealth and humanoid then
                  text = text .. math.floor(humanoid.Health) .. "HP"
               end
               
               esp.label.Text = text
            end
            
            -- Update Tracer
            if tracer and rootPart and getgenv().ESPTracers then
               local screenPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
               
               if onScreen then
                  local screenSize = Camera.ViewportSize
                  tracer.From = Vector2.new(screenSize.X / 2, screenSize.Y)
                  tracer.To = Vector2.new(screenPos.X, screenPos.Y)
                  tracer.Color = getgenv().TracerColor
                  tracer.Visible = true
               else
                  tracer.Visible = false
               end
            elseif tracer then
               tracer.Visible = false
            end
         else
            -- Disable ESP
            if esp then
               if esp.highlight then esp.highlight.Enabled = false end
               if esp.billboard then esp.billboard.Enabled = false end
            end
            if tracer then
               tracer.Visible = false
            end
         end
      end
   end
end

local function removeESP(targetPlayer)
   if espObjects[targetPlayer] then
      if espObjects[targetPlayer].highlight then
         espObjects[targetPlayer].highlight:Destroy()
      end
      if espObjects[targetPlayer].billboard then
         espObjects[targetPlayer].billboard:Destroy()
      end
      espObjects[targetPlayer] = nil
   end
   
   if tracerObjects[targetPlayer] then
      tracerObjects[targetPlayer]:Remove()
      tracerObjects[targetPlayer] = nil
   end
end

-- ===== TABS =====

-- Tab 1: ESP
local ESPTab = Window:AddTab({
    Title = "ESP",
    Icon = "rbxasset://textures/Cursors/MouseLockedCursor.png"
})

ESPTab:AddParagraph({Title = "xKilluaBOT", Paragraph = "Version 3.0 - Fluent UI"})

ESPTab:AddToggle("ESPEnabled", {
    Title = "Enable ESP",
    Default = false,
    Callback = function(Value)
        getgenv().ESPEnabled = Value
        if Value then
            Fluent:Notify({Title = "ESP", Content = "ESP Enabled!", Duration = 2})
        else
            Fluent:Notify({Title = "ESP", Content = "ESP Disabled!", Duration = 2})
        end
    end
})

ESPTab:AddToggle("ESPBoxes", {
    Title = "Show Boxes",
    Default = true,
    Callback = function(Value)
        getgenv().ESPBoxes = Value
    end
})

ESPTab:AddToggle("ESPNames", {
    Title = "Show Names",
    Default = true,
    Callback = function(Value)
        getgenv().ESPNames = Value
    end
})

ESPTab:AddToggle("ESPDistance", {
    Title = "Show Distance",
    Default = true,
    Callback = function(Value)
        getgenv().ESPDistance = Value
    end
})

ESPTab:AddToggle("ESPHealth", {
    Title = "Show Health",
    Default = true,
    Callback = function(Value)
        getgenv().ESPHealth = Value
    end
})

ESPTab:AddToggle("ESPTracers", {
    Title = "Show Tracers",
    Default = true,
    Callback = function(Value)
        getgenv().ESPTracers = Value
    end
})

-- Tab 2: Teleport
local TPTab = Window:AddTab({
    Title = "Teleport",
    Icon = "rbxasset://textures/Cursors/MouseLockedCursor.png"
})

TPTab:AddInput("SearchPlayer", {
    Title = "Search Player",
    Default = "",
    Placeholder = "Type to search...",
    Numeric = false,
    Finished = false,
    Callback = function(Value)
        getgenv().SearchQuery = Value or ""
        updatePlayerList(getgenv().SearchQuery)
    end
})

TPTab:AddToggle("SortAlpha", {
    Title = "Sort Alphabetically",
    Default = true,
    Callback = function(Value)
        getgenv().SortAlphabetically = Value
        updatePlayerList(getgenv().SearchQuery)
    end
})

updatePlayerList()

local PlayerDropdown = TPTab:AddDropdown("SelectedPlayer", {
    Title = "Select Player",
    Values = playerList,
    Multi = false,
    Default = 1,
    Callback = function(Value)
        getgenv().SelectedPlayer = Value
    end
})

TPTab:AddButton({
    Title = "Refresh Player List",
    Callback = function()
        updatePlayerList(getgenv().SearchQuery)
        PlayerDropdown:SetValues(playerList)
        Fluent:Notify({Title = "Refreshed", Content = "Player list updated", Duration = 2})
    end
})

TPTab:AddButton({
    Title = "Teleport to Selected",
    Callback = function()
        if getgenv().SelectedPlayer and getgenv().SelectedPlayer ~= "None" then
            local targetPlayer = Players:FindFirstChild(getgenv().SelectedPlayer)
            if targetPlayer and targetPlayer.Character then
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                    Fluent:Notify({Title = "Teleported!", Content = "Teleported to " .. getgenv().SelectedPlayer, Duration = 2})
                end
            end
        end
    end
})

TPTab:AddInput("QuickTP", {
    Title = "Quick TP by Name",
    Default = "",
    Placeholder = "Enter exact player name",
    Numeric = false,
    Finished = false,
    Callback = function(Value)
        if Value and Value ~= "" then
            local targetPlayer = Players:FindFirstChild(Value)
            if targetPlayer and targetPlayer.Character then
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                    Fluent:Notify({Title = "Teleported!", Content = "Teleported to " .. Value, Duration = 2})
                end
            end
        end
    end
})

-- Tab 3: Cam Player
local CamTab = Window:AddTab({
    Title = "Cam Player",
    Icon = "rbxasset://textures/Cursors/MouseLockedCursor.png"
})

CamTab:AddParagraph({Title = "Camera", Paragraph = "View player camera perspective"})

local function getCamPlayerList()
   local list = {"None"}
   local players = {}
   
   for _, plr in pairs(Players:GetPlayers()) do
      if plr ~= player then
         table.insert(players, plr.Name)
      end
   end
   
   table.sort(players, function(a, b)
      return a:lower() < b:lower()
   end)
   
   for _, name in pairs(players) do
      table.insert(list, name)
   end
   
   return list
end

local CamPlayerDropdown = CamTab:AddDropdown("CamPlayerSelected", {
    Title = "Select Player to View",
    Values = getCamPlayerList(),
    Multi = false,
    Default = 1,
    Callback = function(Value)
        if Value and Value ~= "None" then
            enableCamPlayer(Value)
        end
    end
})

CamTab:AddButton({
    Title = "Refresh Player List",
    Callback = function()
        local newList = getCamPlayerList()
        CamPlayerDropdown:SetValues(newList)
        Fluent:Notify({Title = "Refreshed", Content = "Player list updated", Duration = 2})
    end
})

CamTab:AddButton({
    Title = "Stop Viewing",
    Callback = function()
        disableCamPlayer()
        CamPlayerDropdown:SetValue("None")
    end
})

-- Tab 4: Save Position
local SaveTab = Window:AddTab({
    Title = "Save Position",
    Icon = "rbxasset://textures/Cursors/MouseLockedCursor.png"
})

SaveTab:AddParagraph({Title = "Position", Paragraph = "Save and return to locations"})

SaveTab:AddButton({
    Title = "Save Current Position",
    Callback = function()
        saveCurrentPosition()
    end
})

SaveTab:AddButton({
    Title = "Back to Saved Position",
    Callback = function()
        backToSavedPosition()
    end
})

-- Tab 5: Settings
local SettingsTab = Window:AddTab({
    Title = "Settings",
    Icon = "rbxasset://textures/Cursors/MouseLockedCursor.png"
})

SettingsTab:AddButton({
    Title = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, player)
    end
})

SettingsTab:AddButton({
    Title = "Server Hop",
    Callback = function()
        local ts = game:GetService("TeleportService")
        ts:Teleport(game.PlaceId, player)
    end
})

SettingsTab:AddButton({
    Title = "Destroy GUI",
    Callback = function()
        getgenv().ESPEnabled = false
        for plr, _ in pairs(espObjects) do
            removeESP(plr)
        end
        for plr, tracer in pairs(tracerObjects) do
            tracer:Remove()
        end
        disableCamPlayer()
        screenGui:Destroy()
        Window:Destroy()
    end
})

-- ESP Update Loop
RunService.RenderStepped:Connect(function()
    if getgenv().ESPEnabled then
        updateESP()
    end
end)

-- Player Events
Players.PlayerAdded:Connect(function(plr)
    task.wait(1)
    updatePlayerList(getgenv().SearchQuery)
    PlayerDropdown:SetValues(playerList)
    CamPlayerDropdown:SetValues(getCamPlayerList())
end)

Players.PlayerRemoving:Connect(function(plr)
    removeESP(plr)
    updatePlayerList(getgenv().SearchQuery)
    
    if getgenv().CamPlayerEnabled and getgenv().CamPlayerTarget == plr.Name then
        disableCamPlayer()
    end
end)

-- Auto refresh player list
task.spawn(function()
    while task.wait(30) do
        updatePlayerList(getgenv().SearchQuery)
        PlayerDropdown:SetValues(playerList)
        CamPlayerDropdown:SetValues(getCamPlayerList())
    end
end)

Fluent:Notify({
    Title = "Script Loaded!",
    Content = "xKilluaBOT v3.0 - Fluent UI",
    Duration = 3
})

print("========================================")
print("xKilluaBOT - Indo Camp v3.0")
print("Fluent UI with Custom Background")
print("Status: Loaded!")
print("========================================")
