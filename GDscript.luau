local Module = {}
Module.__index = Module

local WALL_DIRECTIONS = table.create(8)
for angle = 0, 315, 45 do
	table.insert(WALL_DIRECTIONS, CFrame.fromAxisAngle(Vector3.yAxis, math.rad(angle)).LookVector)
end

local DOWN_VECTOR = Vector3.new(0, -1, 0)
local UP_VECTOR = Vector3.new(0, 1, 0)

Module.new = function(object)
	assert(typeof(object) == "Instance", "[GodotAPI] The object must be an Instance (Model or BasePart)")

	local Humanoid = nil
	local HRP = nil
	local Head = nil

	if object:IsA("BasePart") then
		HRP = object
	elseif object:IsA("Model") then
		Humanoid = object:WaitForChild("Humanoid", 0.5)
		HRP = object:WaitForChild("HumanoidRootPart", 0.5) or object.PrimaryPart
		Head = object:FindFirstChild("Head")
		assert(HRP, "[GodotAPI] The Model must have a HumanoidRootPart or a PrimaryPart")
	else
		error("[GodotAPI] Unsupported Instance type. Use a Model or BasePart.")
	end

	local raycastparams = RaycastParams.new()
	raycastparams.FilterDescendantsInstances = {object}
	raycastparams.FilterType = Enum.RaycastFilterType.Exclude
	raycastparams.RespectCanCollide = true

	local selff = {
		Model = object,
		Humanoid = Humanoid,
		HRP = HRP,
		Head = Head,
		Velocity = Vector3.zero,
		rcparams = raycastparams
	}
	return setmetatable(selff, Module)
end

--{[INTERNAL HELPERS]}--

local function castFloor(self): RaycastResult?
	local hipHeight = if self.Humanoid then self.Humanoid.HipHeight else 0
	local distance = (self.HRP.Size.Y * 0.5) + hipHeight + 0.25
	return workspace:Raycast(self.HRP.Position, DOWN_VECTOR * distance, self.rcparams)
end

local function castWall(self): RaycastResult?
	local radius = (self.HRP.Size.X * 0.5) + 1.5
	local origin = self.HRP.Position

	for _, dir in WALL_DIRECTIONS do
		local hit = workspace:Raycast(origin, dir * radius, self.rcparams)
		if hit and math.abs(hit.Normal.Y) < 0.7 then
			return hit
		end
	end

	return nil
end

--{[FLOOR FUNCTIONS]}--

Module.is_on_floor = function(self): boolean
	if self.Humanoid and self.Humanoid.FloorMaterial ~= Enum.Material.Air then
		return true
	end

	return castFloor(self) ~= nil
end

Module.is_on_floor_only = function(self): boolean
	return self:is_on_floor() and not self:is_on_ceiling() and not self:is_on_wall()
end

Module.get_floor_normal = function(self): Vector3
	local hit = castFloor(self)
	if hit then
		return hit.Normal
	end

	return Vector3.zero
end

--{[CEILING FUNCTIONS]}--

Module.is_on_ceiling = function(self): boolean
	local headHeight = if self.Head and self.Head.Parent then self.Head.Size.Y else 0
	local distance = (self.HRP.Size.Y * 0.5) + headHeight + 0.25

	local hit = workspace:Raycast(self.HRP.Position, UP_VECTOR * distance, self.rcparams)
	return hit ~= nil
end

Module.is_on_ceiling_only = function(self): boolean
	return self:is_on_ceiling() and not self:is_on_floor() and not self:is_on_wall()
end

--{[WALL FUNCTIONS]}--

Module.is_looking_at_wall = function(self): boolean
	local distance = (self.HRP.Size.Z * 0.5) + 1.5
	local hit = workspace:Raycast(self.HRP.Position, self.HRP.CFrame.LookVector * distance, self.rcparams)
	return hit ~= nil and math.abs(hit.Normal.Y) < 0.7
end

Module.is_on_wall = function(self): boolean
	return castWall(self) ~= nil
end

Module.is_on_wall_only = function(self): boolean
	return self:is_on_wall() and not self:is_on_floor() and not self:is_on_ceiling()
end

Module.get_wall_normal = function(self): Vector3
	local hit = castWall(self)
	if hit then
		return hit.Normal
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
	if motion.Magnitude == 0 then
		return nil
	end

	local hit = workspace:Raycast(self.HRP.Position, motion, self.rcparams)
	if hit then
		self.HRP.Position = hit.Position - (motion.Unit * (self.HRP.Size.Z * 0.5))
		self.Velocity = Vector3.zero
		self.HRP.AssemblyLinearVelocity = Vector3.zero
		return hit
	end

	self.HRP.Position += motion
	return nil
end

return Module

return Module
