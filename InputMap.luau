local InputMap = {}
--[[
This is a default InputMap, anyways you can make your own InputMap
]]

local Actions = {
	Forward = {Enum.KeyCode.W},
	Backwards = {Enum.KeyCode.S},
	Left = {Enum.KeyCode.A},
	Right = {Enum.KeyCode.D},
	Jump = {Enum.KeyCode.Space},
	Sprint = {Enum.KeyCode.LeftShift},
}

--[[
so if you wanna do your own keybinds just do the name of the action like this ["Action"], then put = and Enum. etc
for example :
["Walk_Forward"] = {Enum.KeyCode.W}
If you want to do this with a mouse button You can do this :
["LeftClick"] = {Enum.UserInputType.MouseButton1}

I do NOT recomend using this or move_and_slide() for games for the next platforms :
Mobile
Console
VR
Because it's not optimized for those platforms,
it's only optimized for PC.

More code	 |
         	\/
]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local JustPressed = {}
local WarnedActions = {}

local function warnMissingAction(actionName: string)
	if not WarnedActions[actionName] then
		WarnedActions[actionName] = true
		warn("[InputMap] Action not found: " .. tostring(actionName))
	end
end

local function isInputDown(input: EnumItem): boolean
	if typeof(input) ~= "EnumItem" then
		return false
	end

	if input.EnumType == Enum.KeyCode then
		return UserInputService:IsKeyDown(input)
	elseif input.EnumType == Enum.UserInputType then
		return UserInputService:IsMouseButtonPressed(input)
	end

	return false
end

InputMap.is_action_pressed = function(actionName: string): boolean
	if UserInputService:GetFocusedTextBox() then
		return false
	end

	local actionInputs = Actions[actionName]
	if not actionInputs then
		warnMissingAction(actionName)
		return false
	end

	for _, input in actionInputs do
		if isInputDown(input) then
			return true
		end
	end

	return false
end

InputMap.get_vector = function(negX: string, posX: string, negY: string, posY: string): Vector2
	local x = (if InputMap.is_action_pressed(posX) then 1 else 0) - (if InputMap.is_action_pressed(negX) then 1 else 0)
	local y = (if InputMap.is_action_pressed(posY) then 1 else 0) - (if InputMap.is_action_pressed(negY) then 1 else 0)

	local vec = Vector2.new(x, y)
	return if vec.Magnitude > 1 then vec.Unit else vec
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.UserInputType == Enum.UserInputType.Keyboard then
		JustPressed[input.KeyCode] = true
	else
		JustPressed[input.UserInputType] = true
	end
end)

RunService.Heartbeat:Connect(function()
	table.clear(JustPressed)
end)

InputMap.is_action_just_pressed = function(actionName: string): boolean
	local keys = Actions[actionName]
	if not keys then
		warnMissingAction(actionName)
		return false
	end

	for _, key in keys do
		if JustPressed[key] then
			return true
		end
	end

	return false
end

return InputMap
