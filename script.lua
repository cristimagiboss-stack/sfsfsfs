-- LocalScript (place in StarterGui)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "FlyGui"

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0,140,0,40)
btn.Position = UDim2.new(0,10,0,10)
btn.Text = "Fly: OFF"

local flying = false
local speed = 50
local fv -- BodyVelocity

local function startFly(char)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	-- create BodyVelocity
	fv = Instance.new("BodyVelocity")
	fv.MaxForce = Vector3.new(1e5,1e5,1e5)
	fv.Velocity = Vector3.new(0,0,0)
	fv.Parent = hrp
end

local function stopFly()
	if fv and fv.Parent then fv:Destroy() end
	fv = nil
end

local moveVector = Vector3.new()
local upDown = 0

UserInputService.InputBegan:Connect(function(inp, gameProcessed)
	if gameProcessed then return end
	if inp.KeyCode == Enum.KeyCode.Space then upDown = 1 end
	if inp.KeyCode == Enum.KeyCode.LeftShift then upDown = -1 end
end)
UserInputService.InputEnded:Connect(function(inp)
	if inp.KeyCode == Enum.KeyCode.Space then upDown = 0 end
	if inp.KeyCode == Enum.KeyCode.LeftShift then upDown = 0 end
end)

-- compute move vector from keyboard each frame
RunService.RenderStepped:Connect(function()
	if not flying or not fv or not player.Character then return end
	local cam = workspace.CurrentCamera
	local look = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector
	local forward = Vector3.new(look.X,0,look.Z).Unit
	if forward ~= forward then forward = Vector3.new(0,0,-1) end
	local rv = Vector3.new(0,0,0)
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then rv = rv + forward end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then rv = rv - forward end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then rv = rv - right end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then rv = rv + right end
	rv = rv.Unit
	if rv ~= rv then rv = Vector3.new(0,0,0) end
	local vertical = upDown * 1
	local target = (rv * speed) + (Vector3.new(0, vertical * speed * 0.75, 0))
	fv.Velocity = target
end)

btn.MouseButton1Click:Connect(function()
	local char = player.Character or player.CharacterAdded:Wait()
	flying = not flying
	if flying then
		btn.Text = "Fly: ON"
		startFly(char)
	else
		btn.Text = "Fly: OFF"
		stopFly()
	end
end)

-- cleanup if character respawns
player.CharacterAdded:Connect(function(c)
	if flying then
		wait(0.2)
		startFly(c)
	end
end)
