local player = game.Players.LocalPlayer
local guiservice = game:GetService("GuiService")
local vim = game:GetService("VirtualInputManager")
local camera = workspace.CurrentCamera
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local humanoidrootpart = character:WaitForChild("HumanoidRootPart")
local matchfolder = workspace:WaitForChild("Match")
local createbutton = player.PlayerGui:WaitForChild("Main"):WaitForChild("Func"):WaitForChild("CreateParty"):WaitForChild("Main"):WaitForChild("Create")
local cantidadboton = player.PlayerGui:WaitForChild("Main"):WaitForChild("Func"):WaitForChild("CreateParty"):WaitForChild("Main"):WaitForChild("Frame"):WaitForChild("PartyButton1")

local function waitforcamerastable()
    local lastcframe = camera.CFrame
    local stable = false
    local starttime = tick()
    
    repeat
        task.wait(0.05)
        local currentcframe = camera.CFrame
        local positiondelta = (currentcframe.Position - lastcframe.Position).Magnitude
        local lookdelta = (currentcframe.LookVector - lastcframe.LookVector).Magnitude
        
        if positiondelta < 0.001 and lookdelta < 0.001 then
            stable = true
        else
            stable = false
            lastcframe = currentcframe
        end
        
        if tick() - starttime > 3 then
            break
        end
    until stable
end

local function clickgui(gui)
    waitforcamerastable()
    
    local absoluteposition = gui.AbsolutePosition
    local absolutesize = gui.AbsoluteSize
    local insetx, insety = guiservice:GetGuiInset().X, guiservice:GetGuiInset().Y
    local clickx = absoluteposition.X + (absolutesize.X / 2)
    local clicky = absoluteposition.Y + (absolutesize.Y / 2) + insety
    
    vim:SendMouseMoveEvent(clickx, clicky, game)
    task.wait(0.1)
    vim:SendMouseButtonEvent(clickx, clicky, 0, true, game, 0)
    task.wait(0.05)
    vim:SendMouseButtonEvent(clickx, clicky, 0, false, game, 0)
    
    print("click ejecutado en:", gui.Name)
end

local function ismatchavailable(matchmodel)
    local left = matchmodel:FindFirstChild("Left")
    if not left then return false end
    
    local screenpart = left:FindFirstChild("ScreenPart")
    if not screenpart then return false end
    
    local surfacegui = screenpart:FindFirstChild("SurfaceGui")
    if not surfacegui then return false end
    
    local awaiting = surfacegui:FindFirstChild("Awaiting")
    if not awaiting then return false end
    
    return awaiting.Visible == true
end

local function findavailablematch()
    for _, matchmodel in pairs(matchfolder:GetChildren()) do
        if matchmodel:IsA("Model") and ismatchavailable(matchmodel) then
            local matchpart = matchmodel:FindFirstChild("Match")
            if matchpart and matchpart:IsA("BasePart") then
                print("match disponible encontrado:", matchmodel.Name)
                return matchpart
            end
        end
    end
    return nil
end

local targetmatch = findavailablematch()

if targetmatch then
    humanoid:MoveTo(targetmatch.Position)
    
    local touched = false
    local connection
    
    connection = targetmatch.Touched:Connect(function(hit)
        if hit:IsDescendantOf(character) then
            touched = true
            connection:Disconnect()
        end
    end)
    
    local timeout = 30
    local starttime = tick()
    
    repeat
        task.wait(0.1)
    until touched or tick() - starttime > timeout
    
    if touched then
        task.wait(2)
        clickgui(cantidadboton)
        task.wait(2)
        clickgui(createbutton)
    else
        connection:Disconnect()
    end
else
    print("no match")
end
