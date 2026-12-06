local Module = {}
Module.__index = Module

Module.new = function(object)
	assert(typeof(object) == "Instance", "[GodotAPI] The object must be an Instance (Model or BasePart)")

	local Humanoid = nil
	local HRP = nil

	if object:IsA("BasePart") then
		HRP = object
	elseif object:IsA("Model") then
		Humanoid = object:WaitForChild("Humanoid", .5)
		HRP = object:WaitForChild("HumanoidRootPart", .5) or object.PrimaryPart
		assert(HRP, "[GodotAPI] The Model must have a HumanoidRootPart or a PrimaryPart")
	else
		error("[GodotAPI] Unsupported Instance type. Use a Model or BasePart.")
	end
	
	local raycastparams = RaycastParams.new()
	raycastparams.FilterDescendantsInstances = {object}
	raycastparams.FilterType = Enum.RaycastFilterType.Exclude

	local selff = {
		Model = object,
		Humanoid = Humanoid,
		HRP = HRP,
		Velocity = Vector3.zero,
		rcparams = raycastparams
	}
	return setmetatable(selff, Module)
end

--{[FLOOR FUNCTIONS]}--

Module.is_on_floor = function(self)
	if self.Humanoid and self.Humanoid.FloorMaterial ~= Enum.Material.Air then
		return true
	end

	local hipHeight = if self.Humanoid then self.Humanoid.HipHeight else 0
	local distance = (self.HRP.Size.Y / 2) + hipHeight + 0.25
	local hit = workspace:Raycast(self.HRP.Position, Vector3.new(0, -1, 0) * distance, self.rcparams)
	if hit and hit.Instance.CanCollide then
		return true
	end

	return false
end

Module.is_on_floor_only = function(self)
	return self:is_on_floor() and not self:is_on_ceiling() and not self:is_on_wall()
end

Module.get_floor_normal = function(self)
	local hipHeight = if self.Humanoid then self.Humanoid.HipHeight else 0
	local distance = (self.HRP.Size.Y / 2) + hipHeight + 0.25
	local hit = workspace:Raycast(self.HRP.Position, Vector3.new(0, -1, 0) * distance, self.rcparams)
	if hit and hit.Instance.CanCollide then
		return hit.Normal
	end

	return Vector3.zero
end

--{[CEILING FUNCTIONS]}--

Module.is_on_ceiling = function(self)
	local distance = nil

	local Head = self.Model:FindFirstChild("Head")
	if not Head then
		-- No head found (or BasePart), using default height formula
		distance = (self.HRP.Size.Y / 2) + 0.25
	else
		distance = (self.HRP.Size.Y / 2) + Head.Size.Y + 0.25
	end

	local Raycast = workspace:Raycast(self.HRP.Position, Vector3.new(0, 1, 0) * distance, self.rcparams)
	if Raycast and Raycast.Instance.CanCollide then
		return true
	end

	return false
end

Module.is_on_ceiling_only = function(self)
	return self:is_on_ceiling() and not self:is_on_floor() and not self:is_on_wall()
end

--{[WALL FUNCTIONS]}--

Module.is_looking_at_wall = function(self)
	local distance = (self.HRP.Size.Z / 2) + 1.5
	local Raycast = workspace:Raycast(self.HRP.Position, self.HRP.CFrame.LookVector * distance, self.rcparams)
	if Raycast and Raycast.Instance.CanCollide and math.abs(Raycast.Normal.Y) < 0.7 then
		return true
	end

	return false
end

Module.is_on_wall = function(self)
	local radius = (self.HRP.Size.X / 2) + 1.5

	for Angles = 0, 315, 45 do
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(Angles)).LookVector
		local Hit = workspace:Raycast(self.HRP.Position, dir * radius, self.rcparams)
		if Hit and Hit.Instance.CanCollide then
			return true
		end
	end

	return false
end

Module.is_on_wall_only = function(self)
	return self:is_on_wall() and not self:is_on_floor() and not self:is_on_ceiling()
end

Module.get_wall_normal = function(self)
	local radius = (self.HRP.Size.X / 2) + 1.5

	for Angles = 0, 315, 45 do
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(Angles)).LookVector
		local Hit = workspace:Raycast(self.HRP.Position, dir * radius, self.rcparams)
		if Hit and Hit.Instance.CanCollide then
			return Hit.Normal
		end
	end

	return Vector3.zero
end

--{[MOVEMENT FUNCTIONS]}--

Module.move_and_slide = function(self, autoRotate: boolean?)
	self.HRP.AssemblyLinearVelocity = self.Velocity

	if autoRotate == false then return end

	local flatVel = Vector3.new(self.Velocity.X, 0, self.Velocity.Z)
	if flatVel.Magnitude > 0.5 then
		local pos = self.HRP.Position
		local targetCF = CFrame.lookAt(pos, pos + flatVel.Unit)
		self.HRP.CFrame = CFrame.new(pos) * self.HRP.CFrame.Rotation:Lerp(targetCF.Rotation, 0.25)
	end
end

Module.move_and_collide = function(self, motion: Vector3)
	local hit = workspace:Raycast(self.HRP.Position, motion, self.rcparams)
	if hit and hit.Instance.CanCollide then
		self.HRP.Position = hit.Position - (motion.Unit * (self.HRP.Size.Z / 2))
		self.Velocity = Vector3.zero
		self.HRP.AssemblyLinearVelocity = Vector3.zero
		return hit
	end

	self.HRP.Position += motion
	return nil
end

return Module

return Module
