local Math = {}

Math.lerp = function(from, to, weight)
	return from + (to - from) * weight
end

Math.clamp = function(value, minVal, maxVal)
	return math.clamp(value, minVal, maxVal)
end

Math.deg_to_rad = function(deg)
	return math.rad(deg)
end

Math.rad_to_deg = function(rad)
	return math.deg(rad)
end

Math.move_toward = function(from, to, delta)
	if math.abs(to - from) <= delta then
		return to
	end
	return from + math.sign(to - from) * delta
end

return Math
