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

--{[FLOOR FUNCTIONS]}--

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

Module.is_on_floor_only = function(self)
	if self.is_on_floor() and not self.is_on_ceiling() and not self.is_on_wall() then
		return true
	end
	return false
end

Module.get_floor_normal = function(self)
	if self.Humanoid.FloorMaterial ~= Enum.Material.Air then return true end

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {self.Model}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local distance = (self.HRP.Size.Y / 2) + self.Humanoid.HipHeight + 0.25
	local hit = workspace:Raycast(self.HRP.Position, Vector3.new(0, -1, 0) * distance, params)
	if hit and hit.Instance.CanCollide then
		return hit.Normal
	end

	return Vector3.zero
end

--{[CEILING FUNCTIONS]}--

Module.is_on_ceiling = function(self)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {self.Model}
	params.FilterType = Enum.RaycastFilterType.Exclude
	local distance = nil
	
	local Head = self.Model:FindFirstChild("Head")
	if not Head then
		-- No head found, using default formula
		distance = (self.HRP.Size.Y * 1.5)
	else
		distance = (self.HRP.Size.Y / 2) + Head.Size.Y + 0.25
	end
	
	local Raycast = workspace:Raycast(self.HRP.Position, Vector3.new(0, 1, 0) * distance, params)
	if Raycast and Raycast.Instance.CanCollide then return true end
	
	return false
end

Module.is_on_ceiling_only = function(self)
	if self.is_on_ceiling() and not self.is_on_floor() and not self.is_on_wall() then
		return true
	end
	return false
end

--{[WALL FUNCTIONS]}--

Module.is_looking_at_wall = function(self)
	local RaycastParams = RaycastParams.new()
	RaycastParams.FilterDescendantsInstances = {self.Model}
	RaycastParams.FilterType = Enum.RaycastFilterType.Exclude
	
	local distance = (self.HRP.Size.Z / 2) + 0.8
	local Raycast = workspace:Raycast(self.HRP.Position, self.HRP.CFrame.LookVector * distance, RaycastParams)
	if Raycast and Raycast.Instance.CanCollide and math.abs(Raycast.Normal.Y) < 0.7 then return true end
	
	return false
end

Module.is_on_wall = function(self)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {self.Model}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local radius = (self.HRP.Size.X / 2) + 0.35

	for Angles = 0, 315, 45 do
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(Angles)).LookVector
		local Hit = workspace:Raycast(self.HRP.Position, dir * radius, params)
		if Hit and Hit.Instance.CanCollide then
			return true
		end
	end

	return false
end

Module.is_on_wall_only = function(self)
	if self.is_on_wall() and not self.is_on_floor() and not self.is_on_ceiling() then
		return true
	end
	return false
end

Module.get_wall_normal = function(self)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {self.Model}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local radius = (self.HRP.Size.X / 2) + 0.35

	for Angles = 0, 315, 45 do
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(Angles)).LookVector
		local Hit = workspace:Raycast(self.HRP.Position, dir * radius, params)
		if Hit and Hit.Instance.CanCollide then
			return Hit.Normal
		end
	end

	return Vector3.zero
end

--{[MOVEMENT FUNCTIONS]}--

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
