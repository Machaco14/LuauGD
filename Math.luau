local Math = {}

Math.lerp = function(from: number, to: number, weight: number): number
	return math.lerp(from, to, weight)
end

Math.clamp = function(value: number, minVal: number, maxVal: number): number
	return math.clamp(value, minVal, maxVal)
end

Math.deg_to_rad = function(deg: number): number
	return math.rad(deg)
end

Math.rad_to_deg = function(rad: number): number
	return math.deg(rad)
end

Math.move_toward = function(from: number, to: number, delta: number): number
	if math.abs(to - from) <= delta then
		return to
	end
	return from + math.sign(to - from) * delta
end

return Math
