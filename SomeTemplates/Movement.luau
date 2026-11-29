--[[You want to put this script in StarterCharacterScripts]]--
local Movement = require(game.ReplicatedStorage.GodotAPI:WaitForChild("GDscript"))
local InputMap = require(game.ReplicatedStorage.GodotAPI:WaitForChild("InputMap"))
local RunService = game:GetService("RunService")
local InputService = game:GetService("UserInputService")
local Player = game.Players.LocalPlayer

local SPEED = 24
local GRAVITY = 150
local JUMP_HEIGHT = 50

local model = script.Parent
local Humanoid = model:WaitForChild("Humanoid", 5)
local HRP = model:WaitForChild("HumanoidRootPart", 5)
if not Humanoid or not HRP then warn("Humanoid or HRP not found") return end

local Model = Movement.new(model)

RunService.Heartbeat:Connect(function(delta)
	local Vector = InputMap.get_vector("Left", "Right", "Forward", "Backwards")

	local velY = Model.Velocity.Y
	if not Model:is_on_floor() then
		print("Is not on floor") -- You can remove these
		velY -= GRAVITY * delta
	else
		if velY < 0 then
			velY = 0
		end
	end

	if InputMap.is_action_just_pressed("Jump") and Model:is_on_floor() then
		print("Jumped") -- You can remove these
		velY = JUMP_HEIGHT
	end

	local cam = workspace.CurrentCamera
	local camLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	local camRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)

	if camLook.Magnitude > 0 then camLook = camLook.Unit end
	if camRight.Magnitude > 0 then camRight = camRight.Unit end

	local direction = (camRight * Vector.X) - (camLook * Vector.Y)
	if direction.Magnitude > 0 then
		direction = direction.Unit
	end

	Model.Velocity = Vector3.new(direction.X * SPEED, velY, direction.Z * SPEED)
	Model:move_and_slide()
end)
