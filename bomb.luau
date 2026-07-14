local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local BombService = ReplicatedStorage:WaitForChild("src"):WaitForChild("Modules"):WaitForChild("KnitClient"):WaitForChild("Services"):WaitForChild("BombService")
local StartEvent = BombService.RE.Start
local ThrowEvent = BombService.RE.Throw
local SkipEvent = BombService.RE.Skip

local isOn = false

local function fish()
    isOn = not isOn
    if isOn then
        task.spawn(function()
            while isOn do
                StartEvent:FireServer(0)
                ThrowEvent:FireServer(1)
                
                task.wait(7)
                if not isOn then break end
                
                SkipEvent:FireServer()
                task.wait(0.1)
            end
        end)
    end
end

local player = Players.LocalPlayer
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BombGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")


local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 50)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -25)
mainFrame.BackgroundTransparency = 1 
mainFrame.Parent = screenGui

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 150, 0, 50)
button.Position = UDim2.new(0, 0, 0, 0)
button.Text = "Status: OFF"
button.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
button.Font = Enum.Font.SourceSansBold
button.TextSize = 18
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Parent = mainFrame

local deleteButton = Instance.new("TextButton")
deleteButton.Size = UDim2.new(0, 150, 0, 50)
deleteButton.Position = UDim2.new(0, 170, 0, 0)
deleteButton.Text = "Destroy UI"
deleteButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
deleteButton.Font = Enum.Font.SourceSansBold
deleteButton.TextSize = 18
deleteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
deleteButton.Parent = mainFrame


local dragging = false
local dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

local function setupDragInput(element)
    element.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    element.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
end

setupDragInput(button)
setupDragInput(deleteButton)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

button.MouseButton1Click:Connect(function()
    fish()
    if isOn then
        button.Text = "Status: ON"
        button.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
    else
        button.Text = "Status: OFF"
        button.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    end
end)

deleteButton.MouseButton1Click:Connect(function()
    isOn = false
    screenGui:Destroy()
    if script then
        script:Destroy()
    end
end)
