local Module = {}
Module.__index = Module

Module.new = function(model)
	local Model = model
	assert(typeof(Model) == "Instance", "[GodotAPI] The model must be a instance")
	local Humanoid = model:WaitForChild("Humanoid", 5)
	local HRP = model:WaitForChild("HumanoidRootPart", 5)
	assert(Humanoid and HRP, "[GodotAPI] The model must have a Humanoid and a HumanoidRootPart")

	local selff = {
		Model = model,
		Humanoid = Humanoid,
		HRP = HRP,
		Velocity = Vector3.zero,
	}
	return setmetatable(selff, Module)
end

Module.is_on_floor = function(self)
	if self.Humanoid.FloorMaterial ~= Enum.Material.Air then return true end

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {self.Model}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local distance = (self.HRP.Size.Y / 2) + self.Humanoid.HipHeight + 0.25
	local hit = workspace:Raycast(self.HRP.Position, Vector3.new(0, -1, 0) * distance, params)
	if hit and hit.Instance.CanCollide then
		return true
	end

	return false
end


Module.is_on_wall = function(self)
	local RaycastParams = RaycastParams.new()
	RaycastParams.FilterDescendantsInstances = {self.Model}
	RaycastParams.FilterType = Enum.RaycastFilterType.Exclude
	
	local distance = (self.HRP.Size.Z / 2) + 0.8
	local Raycast = workspace:Raycast(self.HRP.Position, self.HRP.CFrame.LookVector * distance, RaycastParams)
	if Raycast and Raycast.Instance.CanCollide and math.abs(Raycast.Normal.Y) < 0.7 then return true end
	
	return false
end

Module.move_and_slide = function(self)
	self.HRP.AssemblyLinearVelocity = self.Velocity
	local flatVel = Vector3.new(self.Velocity.X, 0, self.Velocity.Z)

	if flatVel.Magnitude > 0.5 then
		local pos = self.HRP.Position
		local targetCF = CFrame.lookAt(pos, pos + flatVel.Unit)
		self.HRP.CFrame = CFrame.new(pos) * self.HRP.CFrame.Rotation:Lerp(targetCF.Rotation, 0.25)
	end
end

return Module
