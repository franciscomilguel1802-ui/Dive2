-- Necessary scripts
local url = "https://raw.githubusercontent.com/franciscomilguel1802-ui/Dive/refs/heads/main/Dive.rbxmx"
local file = "Dive.rbxm"

if isfile(file) then
    print("You already have the file.")
else
    print("Downloading...")
    writefile(file, game:HttpGet(url))
end

local asset = getcustomasset(file)
local model = game:GetObjects(asset)[1]
model.Parent = workspace
task.wait(1)
local Rbxmasset = "Dive"
-- Script (Damm🗣🗣🗣)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Root = Character:WaitForChild("HumanoidRootPart")
local Camera = Workspace.CurrentCamera
local animate = Character:FindFirstChild("Animate")

local currentAnim
local doubleJumped = false
local UsingMove = false
local DriftActive = false

if not getgenv().Animator6DLoadedPro then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/gObl00x/Stuff/refs/heads/main/Animator6D.lua"))()
    repeat task.wait() until getgenv().Animator6DLoadedPro
end

local Rbxmasset = "Dive"
local model = game:GetObjects(getcustomasset(Rbxmasset..".rbxm"))[1]

local Animations = {}
local function scan(obj)
    if obj:IsA("KeyframeSequence") then
        table.insert(Animations,obj)
    end
    for _,v in ipairs(obj:GetChildren()) do
        scan(v)
    end
end
scan(model)

local Idle, Run, Jump, Fall, Dive, Roll, Drift

for _,anim in ipairs(Animations) do
    local n = anim.Name:lower()
    if n == "idle" then Idle = anim
    elseif n == "run" then Run = anim
    elseif n == "jump" then Jump = anim
    elseif n == "fall" then Fall = anim
    elseif n == "dive" then Dive = anim
    elseif n == "roll" then Roll = anim
    elseif n == "drift" then Drift = anim
    end
end

Idle = Idle or Animations[1]
Run = Run or Animations[1]

local function Play(anim, looped)
    if currentAnim == anim then return end
    getgenv().Animator6DStop()
    task.wait(0.03)
    getgenv().Animator6D(anim,1,looped~=false)
    currentAnim = anim
end

local function GetAnimLength(anim)
    local length = 0
    for _,kf in ipairs(anim:GetKeyframes()) do
        if kf.Time > length then length = kf.Time end
    end
    return length
end

Humanoid.WalkSpeed = 55
Humanoid.JumpPower = 60

local runSound = Instance.new("Sound")
runSound.SoundId = "rbxassetid://12221952"
runSound.Looped = true
runSound.Volume = 1
runSound.Parent = Root

local function PlayJumpSound()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://12222140"
    s.Volume = 1
    s.Parent = Root
    s:Play()
end

local function CameraZoomEffect()
    local original = Camera.FieldOfView
    local zoomOut = original + 20

    local t1 = TweenService:Create(Camera, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {FieldOfView = zoomOut})
    local t2 = TweenService:Create(Camera, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {FieldOfView = original})

    t1:Play()
    task.delay(0.25,function()
        t2:Play()
    end)
end

local function StopDrift()
    if not DriftActive then return end
    DriftActive = false

    local startSpeed = Humanoid.WalkSpeed
    local t = 0
    local duration = 0.3

    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        t += dt
        local alpha = t/duration
        if alpha >= 1 then
            Humanoid.WalkSpeed = 55
            conn:Disconnect()
            UsingMove = false
            return
        end
        Humanoid.WalkSpeed = startSpeed - ((startSpeed-55)*alpha)
    end)
end

UserInputService.JumpRequest:Connect(function()
    if DriftActive then
        StopDrift()
        return
    end

    if UsingMove then return end

    if Humanoid:GetState() == Enum.HumanoidStateType.Freefall and not doubleJumped then
        doubleJumped = true
        Root.Velocity = Vector3.new(Root.Velocity.X, 70, Root.Velocity.Z)
        PlayJumpSound()
        if Jump then Play(Jump,false) end
    else
        PlayJumpSound()
    end
end)

Humanoid.StateChanged:Connect(function(_,new)
    if new == Enum.HumanoidStateType.Landed then
        doubleJumped = false
    end
end)

UserInputService.InputBegan:Connect(function(input,gp)
    if gp then return end

    if input.KeyCode == Enum.KeyCode.Q then
        if UsingMove or DriftActive or not Dive then return end
        UsingMove = true

        CameraZoomEffect()

        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://98747996534080"
        sound.Volume = 1
        sound.Parent = Root
        sound:Play()

        Play(Dive,false)

        local dashTime = GetAnimLength(Dive)
        local start = tick()

        local conn
        conn = RunService.RenderStepped:Connect(function()
            if tick() - start >= dashTime then
                conn:Disconnect()
                return
            end
            local look = Root.CFrame.LookVector
            Root.Velocity = Vector3.new(look.X*110, Root.Velocity.Y, look.Z*110)
        end)

        task.delay(dashTime,function()
            if Roll then Play(Roll,true) end

            local t = 0
            local duration = 0.4

            local conn2
            conn2 = RunService.RenderStepped:Connect(function(dt)
                t += dt
                local alpha = t/duration
                if alpha >= 1 then
                    Humanoid.WalkSpeed = 55
                    conn2:Disconnect()
                    UsingMove = false
                    return
                end
                Humanoid.WalkSpeed = 110 - (55 * alpha)
            end)
        end)
    end

    if input.KeyCode == Enum.KeyCode.E then
        if UsingMove and not DriftActive then return end

        if not DriftActive then
            DriftActive = true
            UsingMove = true

            local speed = 55
            Humanoid.WalkSpeed = speed
            Play(Drift,true)

            spawn(function()
                while DriftActive do
                    task.wait(0.5)
                    if speed < 72 then
                        speed += 1
                        Humanoid.WalkSpeed = speed
                    end
                end
            end)

            spawn(function()
                while DriftActive do
                    RunService.RenderStepped:Wait()
                    local look = Root.CFrame.LookVector
                    Root.Velocity = Vector3.new(look.X*Humanoid.WalkSpeed, Root.Velocity.Y, look.Z*Humanoid.WalkSpeed)
                end
            end)

        else
            StopDrift()
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if UsingMove then return end

    local state = Humanoid:GetState()

    if state == Enum.HumanoidStateType.Freefall then
        if Fall then Play(Fall,true) end
        if runSound.IsPlaying then runSound:Stop() end
        return
    end

    if state == Enum.HumanoidStateType.Jumping then
        if Jump then Play(Jump,false) end
        if runSound.IsPlaying then runSound:Stop() end
        return
    end

    local moving = Humanoid.MoveDirection.Magnitude > 0

    if moving then
        Play(Run,true)
        if not runSound.IsPlaying then runSound:Play() end
    else
        Play(Idle,true)
        if runSound.IsPlaying then runSound:Stop() end
    end
end)

Player.CharacterAdded:Connect(function(c)
    Character = c
    Humanoid = c:WaitForChild("Humanoid")
    Root = c:WaitForChild("HumanoidRootPart")

    Humanoid.WalkSpeed = 55
    Humanoid.JumpPower = 60

    runSound.Parent = Root
    doubleJumped = false
    DriftActive = false
end)
if Humanoid then
    animate:Destroy()
end
task.wait(0.5)
--[[
	WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
]]
-- Script By @AzizAnzofficiall on Youtube
-- ScriptBlox Account @AzScripter

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local camera = workspace.CurrentCamera

local head = character:WaitForChild("Head")
local hrp = character:WaitForChild("HumanoidRootPart")

local shakePower = 0
local targetFOV = 70
local fovSpeed = 10

local baseOffsetY = -1.5
local baseOffsetZ = -1
local bobAmount = 0.2
local bobSpeed = 2

local headAttachments = {"HatAttachment", "HairAttachment", "FaceFrontAttachment", "FaceCenterAttachment"}

player.CameraMode = Enum.CameraMode.Classic

RunService.RenderStepped:Connect(function()
	local isFirstPerson = (head.Position - camera.CFrame.Position).Magnitude < 2

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.Name == "Head" then
				part.LocalTransparencyModifier = isFirstPerson and 1 or 0
			elseif part.Name == "Handle" then
				local attachment = part:FindFirstChildOfClass("Attachment")
				if attachment and table.find(headAttachments, attachment.Name) then
					part.LocalTransparencyModifier = isFirstPerson and 1 or 0
				else
					part.LocalTransparencyModifier = 0
				end
			elseif part.Name ~= "HumanoidRootPart" then
				part.LocalTransparencyModifier = 0
			end
		end
	end
end)

humanoid.HealthChanged:Connect(function(health)
	if health < humanoid.MaxHealth then
		shakePower += 0.6
	end
end)

humanoid.StateChanged:Connect(function(_, state)
	if state == Enum.HumanoidStateType.Landed then
		shakePower += 0.8
	end
end)

workspace.ChildAdded:Connect(function(child)
	if child:IsA("Explosion") and (child.Position - camera.CFrame.Position).Magnitude < 40 then
		shakePower += 1.2
	end
end)

RunService.RenderStepped:Connect(function(dt)
	local time = tick()

	local bob = Vector3.new(
		math.sin(time * bobSpeed) * bobAmount,
		math.abs(math.cos(time * bobSpeed)) * bobAmount * 0.6,
		0
	)

	local shake = Vector3.new(
		math.random(-100, 100) / 100 * shakePower,
		math.random(-100, 100) / 100 * shakePower,
		math.random(-100, 100) / 100 * shakePower
	)

	shakePower = math.max(shakePower - 5 * dt, 0)

	local headRelativePos = hrp.CFrame:ToObjectSpace(head.CFrame).Position
	
	humanoid.CameraOffset = headRelativePos + Vector3.new(0, baseOffsetY, baseOffsetZ) + bob + shake
	
	camera.FieldOfView = camera.FieldOfView + (targetFOV - camera.FieldOfView) * fovSpeed * dt
end)
task.wait(1)
local UserInputService = game:GetService("UserInputService")

if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
    --[=[
 d888b  db    db d888888b      .d888b.      db      db    db  .d8b.  
88' Y8b 88    88   `88'        VP  `8D      88      88    88 d8' `8b 
88      88    88    88            odD'      88      88    88 88ooo88 
88  ooo 88    88    88          .88'        88      88    88 88~~~88 
88. ~8~ 88b  d88   .88.        j88.         88booo. 88b  d88 88   88    @uniquadev
 Y888P  ~Y8888P' Y888888P      888888D      Y88888P ~Y8888P' YP   YP  CONVERTER 

designed using localmaze gui creator
]=]

local LMG2L = {};

LMG2L["ScreenGui_1"] = Instance.new("ScreenGui", game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"));
LMG2L["ScreenGui_1"]["ZIndexBehavior"] = Enum.ZIndexBehavior.Sibling;


LMG2L["Frame_2"] = Instance.new("Frame", LMG2L["ScreenGui_1"]);
LMG2L["Frame_2"]["BorderSizePixel"] = 0;
LMG2L["Frame_2"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
LMG2L["Frame_2"]["Size"] = UDim2.new(0, 64, 0, 62);
LMG2L["Frame_2"]["Position"] = UDim2.new(0, 690, 0, 126);
LMG2L["Frame_2"]["BackgroundTransparency"] = 0.5;


LMG2L["UICorner_3"] = Instance.new("UICorner", LMG2L["Frame_2"]);



LMG2L["TextButton_4"] = Instance.new("TextButton", LMG2L["Frame_2"]);
LMG2L["TextButton_4"]["BorderSizePixel"] = 0;
LMG2L["TextButton_4"]["TextSize"] = 24;
LMG2L["TextButton_4"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
LMG2L["TextButton_4"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
LMG2L["TextButton_4"]["Size"] = UDim2.new(0, 56, 0, 52);
LMG2L["TextButton_4"]["Text"] = [[Q]];
LMG2L["TextButton_4"]["Position"] = UDim2.new(0, 4, 0, 4);


LMG2L["UICorner_5"] = Instance.new("UICorner", LMG2L["TextButton_4"]);



LMG2L["LocalScript_6"] = Instance.new("LocalScript", LMG2L["TextButton_4"]);



LMG2L["Frame2_7"] = Instance.new("Frame", LMG2L["ScreenGui_1"]);
LMG2L["Frame2_7"]["BorderSizePixel"] = 0;
LMG2L["Frame2_7"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
LMG2L["Frame2_7"]["Size"] = UDim2.new(0, 64, 0, 62);
LMG2L["Frame2_7"]["Position"] = UDim2.new(0, 576, 0, 174);
LMG2L["Frame2_7"]["Name"] = [[Frame2]];
LMG2L["Frame2_7"]["BackgroundTransparency"] = 0.5;


LMG2L["UICorner_8"] = Instance.new("UICorner", LMG2L["Frame2_7"]);



LMG2L["TextButton_9"] = Instance.new("TextButton", LMG2L["Frame2_7"]);
LMG2L["TextButton_9"]["BorderSizePixel"] = 0;
LMG2L["TextButton_9"]["TextSize"] = 24;
LMG2L["TextButton_9"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
LMG2L["TextButton_9"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
LMG2L["TextButton_9"]["Size"] = UDim2.new(0, 56, 0, 52);
LMG2L["TextButton_9"]["Text"] = [[E]];
LMG2L["TextButton_9"]["Position"] = UDim2.new(0, 4, 0, 6);


LMG2L["UICorner_a"] = Instance.new("UICorner", LMG2L["TextButton_9"]);



LMG2L["LocalScript_b"] = Instance.new("LocalScript", LMG2L["TextButton_9"]);



local function C_6()
	local script = LMG2L["LocalScript_6"];
	local VIM = game:GetService("VirtualInputManager")
	
	local button = script.Parent
	
	
	
	button.Activated:Connect(function()
	
	    VIM:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
	
	    task.wait()
	
	    VIM:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
	
	end)	
end;
task.spawn(C_6);
local function C_b()
	local script = LMG2L["LocalScript_b"];
	local VIM = game:GetService("VirtualInputManager")
	
	local button = script.Parent
	
	
	
	button.Activated:Connect(function()
	
	    VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
	
	    task.wait()
	
	    VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
	
	end)	
end;
task.spawn(C_b);

return LMG2L["ScreenGui_1"], require;
end
