--[[
This is required to disable the default controls of roblox, so you can actually use "move_and_slide()"
and this way roblox and the API don't fight for the movement.
]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local inputContexts = player:WaitForChild("InputContexts")
for _, contexto in inputContexts:GetChildren() do
	if contexto:IsA("InputContext") then
		contexto.Enabled = false
	end
end
