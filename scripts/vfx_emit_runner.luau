--!strict
-- Client-side Roblox VFX Burst Runner, Strict Emitter Factory & Quality Linter
-- Matches the EmitCount / EmitDelay / EmitDuration attribute convention
-- found in 200 VFX PACK HIGH QUALITY.rbxl.
-- Place in ReplicatedStorage and invoke on clients only.

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VFXRunner = {}

local EASE_OUT_FRACTIONS = { 0, 0.383, 0.578, 0.708, 0.801, 0.870, 0.921, 0.958, 0.982, 0.996, 1.0 }

--- Builds the signature 11-point ease-out Size curve (fast pop, smooth settle).
function VFXRunner.easeOutSize(maxSize: number, envelope: number?): NumberSequence
	local env = envelope or 0
	local keypoints = table.create(#EASE_OUT_FRACTIONS)
	for i, frac in ipairs(EASE_OUT_FRACTIONS) do
		local t = (i - 1) / (#EASE_OUT_FRACTIONS - 1)
		local val = maxSize * frac
		local ev = (t == 0) and 0 or math.min(env, val)
		keypoints[i] = NumberSequenceKeypoint.new(t, val, ev)
	end
	return NumberSequence.new(keypoints)
end

--- Verified Transparency presets (NEVER assign nil — use makeEmitter() to fail fast).
VFXRunner.Transparency = {
	Pulse = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.5, 0.0),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
	SnapFade = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.21, 0.0),
		NumberSequenceKeypoint.new(0.82, 0.39),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
	SubtleWind = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.5, 0.94),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
	SoftMist = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.32, 0.54),
		NumberSequenceKeypoint.new(0.80, 0.75),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
	DarkBacking = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.25, 0.25),
		NumberSequenceKeypoint.new(0.85, 0.55),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
	FlipbookHold = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.0),
		NumberSequenceKeypoint.new(0.86, 0.0),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
	BeamSoftEdges = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(0.27, 0.04),
		NumberSequenceKeypoint.new(0.53, 0.0),
		NumberSequenceKeypoint.new(1.0, 1.0),
	}),
}

--- Clamps a FacingCamera / vertical-plane burst size so its bottom quad never clips into the floor.
function VFXRunner.floorSafeSize(worldY: number, groundY: number, desiredSize: number, margin: number?): number
	local clearance = math.max(1.0, worldY - (groundY + (margin or 0.30)))
	return math.min(desiredSize, clearance * 1.85)
end

--- Fail-fast ParticleEmitter builder preventing silent nil Transparency or placeholder textures.
function VFXRunner.makeEmitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	assert(parent ~= nil, "VFXRunner.makeEmitter: parent is required")
	assert(typeof(props.tex) == "string" and props.tex ~= "", "VFXRunner.makeEmitter: props.tex is required")
	assert(
		not string.find(props.tex, "sparkles_main.dds", 1, true),
		"VFXRunner.makeEmitter: do not use default sparkles_main.dds for hero VFX"
	)
	assert(
		typeof(props.size) == "NumberSequence",
		"VFXRunner.makeEmitter: props.size must be a NumberSequence (prevents silent default)"
	)
	assert(
		typeof(props.trans) == "NumberSequence",
		"VFXRunner.makeEmitter: props.trans must be a NumberSequence (check VFXRunner.Transparency.* key spelling!)"
	)

	local e = Instance.new("ParticleEmitter")
	e.Name = props.name or "VFXEmitter"
	e.Texture = props.tex

	if typeof(props.color) == "Color3" then
		e.Color = ColorSequence.new(props.color)
	elseif typeof(props.color) == "string" then
		e.Color = ColorSequence.new(Color3.fromHex(props.color))
	elseif typeof(props.color) == "ColorSequence" then
		e.Color = props.color
	else
		error("VFXRunner.makeEmitter: props.color must be Color3, hex string, or ColorSequence")
	end

	e.LightEmission = (props.le ~= nil) and props.le or 1
	e.LightInfluence = (props.li ~= nil) and props.li or 0
	e.Brightness = props.br or 1
	e.ZOffset = props.z or 0
	e.Orientation = props.orient or Enum.ParticleOrientation.FacingCamera
	if props.locked ~= nil then
		e.LockedToPart = props.locked
	else
		e.LockedToPart = true
	end
	e.EmissionDirection = props.dir or Enum.NormalId.Top
	e.Rate = props.rate or 0
	e.Lifetime = props.life or NumberRange.new(0.6, 0.9)
	e.Speed = props.speed or NumberRange.new(0.12, 0.14)
	e.SpreadAngle = props.spread or Vector2.new(0, 0)
	e.Rotation = props.rot or NumberRange.new(0, 360)
	e.RotSpeed = props.rotSpeed or NumberRange.new(0, 0)
	e.Drag = props.drag or 0
	e.Acceleration = props.accel or Vector3.zero
	e.Size = props.size
	e.Transparency = props.trans

	if props.squash then
		e.Squash = props.squash
	end
	if props.flip then
		e.FlipbookLayout = props.flip
		e.FlipbookMode = props.flipMode or Enum.ParticleFlipbookMode.OneShot
		e.FlipbookFramerate = props.fps or NumberRange.new(1, 1)
		e.FlipbookStartRandom = props.flipRand == true
	end
	if props.shape then
		e.Shape = props.shape
		e.ShapeStyle = props.shapeStyle or Enum.ParticleEmitterShapeStyle.Volume
		e.ShapeInOut = props.shapeInOut or Enum.ParticleEmitterShapeInOut.Outward
	end
	if props.emitCount ~= nil then
		e:SetAttribute("EmitCount", props.emitCount)
	end
	if props.emitDelay ~= nil then
		e:SetAttribute("EmitDelay", props.emitDelay)
	end
	if props.emitDuration ~= nil then
		e:SetAttribute("EmitDuration", props.emitDuration)
	end

	e.Enabled = (props.enabled == true)
	e.Parent = parent
	return e
end

--- Quality linter: returns a list of actionable defects in a VFX container.
function VFXRunner.validate(container: Instance): { string }
	local issues = {}
	local zBuckets: { [string]: { string } } = {}
	local peCount = 0
	local facingCardParents: { [Instance]: boolean } = {}
	local has3DLayer = false

	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("BasePart") then
			if d.CanCollide or d.CanQuery or d.CanTouch or d.CastShadow then
				table.insert(issues, `[Carrier] {d:GetFullName()} has physics/shadow enabled`)
			end
			if d.Transparency < 0.99 then
				has3DLayer = true -- visible animated shell/mesh
			end
		elseif d:IsA("Beam") or d:IsA("Trail") or d:IsA("Highlight") then
			has3DLayer = true
		elseif d:IsA("ParticleEmitter") then
			peCount += 1
			if d.Shape ~= Enum.ParticleEmitterShape.Box then
				has3DLayer = true -- volumetric emitter shape
			end
			if d.Orientation == Enum.ParticleOrientation.FacingCamera and d.Parent then
				facingCardParents[d.Parent] = true
			end
			if string.find(d.Texture, "sparkles_main.dds", 1, true) then
				table.insert(issues, `[Placeholder] {d:GetFullName()} uses default sparkles_main.dds`)
			end
			if d.LightEmission > 0.5 and d.LightInfluence > 0.2 then
				table.insert(issues, `[Lighting] {d:GetFullName()} has LE={d.LightEmission} with LI={d.LightInfluence} (set LI=0)`)
			end
			if d.Enabled and d.Rate > 45 then
				table.insert(issues, `[Clutter/Perf] {d:GetFullName()} loops at Rate={d.Rate} (keep ambient <= 25–45)`)
			end
			if d.Orientation == Enum.ParticleOrientation.VelocityPerpendicular and d.Speed.Max < 0.05 then
				table.insert(issues, `[Axis] {d:GetFullName()} VelocityPerpendicular with Speed=0 may tilt randomly`)
			end
			if d.Orientation == Enum.ParticleOrientation.FacingCamera and d.Parent then
				local key = `{d.Parent:GetFullName()}@{string.format("%.1f", d.ZOffset)}`
				local list = zBuckets[key]
				if not list then
					list = {}
					zBuckets[key] = list
				end
				table.insert(list, d.Name)
			end
			local allOpaque = true
			for _, kp in ipairs(d.Transparency.Keypoints) do
				if kp.Value > 0.05 then
					allOpaque = false
					break
				end
			end
			if allOpaque and d.FlipbookLayout == Enum.ParticleFlipbookLayout.None and d.LightEmission == 0 then
				table.insert(issues, `[SlabRisk] {d:GetFullName()} is fully opaque with LE=0 and Flipbook=None`)
			end
		end
	end

	local parentCount = 0
	for _ in pairs(facingCardParents) do
		parentCount += 1
	end
	if peCount >= 4 and parentCount <= 1 and not has3DLayer then
		table.insert(
			issues,
			`[FlatStack] {peCount} emitters on <=1 anchor with no Beam/Trail/3D shell/volumetric Shape (reads like a flat 2D sticker)`
		)
	end

	for key, names in pairs(zBuckets) do
		if #names > 1 then
			table.insert(issues, `[ZFight] Overlapping FacingCamera emitters at {key}: {table.concat(names, ", ")}`)
		end
	end

	return issues
end

local function makeAnchorPart(parent: Instance, name: string): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

--- Builds a true 360-degree 3D curved Beam hoop (two opposing semicircles, FaceCamera=false).
--- Rotate the returned carrier Part to tilt/orbit the hoop cleanly in 3D space.
function VFXRunner.makeCurvedHoop(
	parent: Instance,
	radius: number,
	width: number,
	tex: string,
	color: Color3 | string,
	opts: { [string]: any }?
): Part
	assert(typeof(tex) == "string" and tex ~= "", "VFXRunner.makeCurvedHoop: tex is required")
	local o = opts or {}
	local carrier = makeAnchorPart(parent, o.name or "CurvedHoop3D")
	local col = typeof(color) == "string" and Color3.fromHex(color) or color
	local cSize = (4 / 3) * radius
	local trans = o.trans or VFXRunner.Transparency.BeamSoftEdges

	for half = 0, 1 do
		local a0 = Instance.new("Attachment")
		local a1 = Instance.new("Attachment")
		a0.Position = Vector3.new(radius, 0, 0)
		a1.Position = Vector3.new(-radius, 0, 0)
		a0.Axis = Vector3.new(0, 0, 1)
		a1.Axis = Vector3.new(0, 0, 1)
		a0.SecondaryAxis = Vector3.new(0, 1, 0)
		a1.SecondaryAxis = Vector3.new(0, 1, 0)
		a0.Parent = carrier
		a1.Parent = carrier

		local sign = (half == 0) and 1 or -1
		local b = Instance.new("Beam")
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Texture = tex
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureSpeed = o.texSpeed or 0.8
		b.Segments = o.segments or 48
		b.FaceCamera = false
		b.LightEmission = (o.le ~= nil) and o.le or 1
		b.LightInfluence = (o.li ~= nil) and o.li or 0
		b.Brightness = o.brightness or 1.8
		b.ZOffset = o.zOffset or 0
		b.Width0 = width
		b.Width1 = width
		b.Color = ColorSequence.new(col)
		b.Transparency = trans
		b.CurveSize0 = cSize * sign
		b.CurveSize1 = -cSize * sign
		b.Parent = carrier
	end

	return carrier
end

--- Builds N radially spaced 3D spiraling Beam ribbons around a character/impact for volumetric depth.
function VFXRunner.makeHelixBeams(parent: Instance, opts: { [string]: any }): Part
	assert(typeof(opts.tex) == "string" and opts.tex ~= "", "VFXRunner.makeHelixBeams: opts.tex is required")
	local carrier = makeAnchorPart(parent, opts.name or "HelixBeams3D")
	local count = opts.count or 4
	local radius = opts.radius or 2.6
	local height = opts.height or 5.5
	local twist = opts.twistRad or (math.pi * 0.6)
	local col = typeof(opts.color) == "string" and Color3.fromHex(opts.color) or (opts.color or Color3.new(1, 1, 1))
	local trans = opts.trans or VFXRunner.Transparency.BeamSoftEdges

	for i = 1, count do
		local ang0 = ((i - 1) / count) * math.pi * 2
		local ang1 = ang0 + twist
		local p0 = Vector3.new(math.cos(ang0) * radius, -height * 0.4, math.sin(ang0) * radius)
		local p1 = Vector3.new(math.cos(ang1) * radius * 0.85, height * 0.6, math.sin(ang1) * radius * 0.85)
		local a0 = Instance.new("Attachment")
		local a1 = Instance.new("Attachment")
		a0.Position = p0
		a1.Position = p1
		a0.Axis = Vector3.new(-math.sin(ang0), 0.35, math.cos(ang0)).Unit
		a1.Axis = Vector3.new(-math.sin(ang1), 0.35, math.cos(ang1)).Unit
		a0.Parent = carrier
		a1.Parent = carrier

		local b = Instance.new("Beam")
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Texture = opts.tex
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureSpeed = opts.texSpeed or 1.2
		b.Segments = opts.segments or 24
		b.FaceCamera = false
		b.LightEmission = (opts.le ~= nil) and opts.le or 1
		b.LightInfluence = (opts.li ~= nil) and opts.li or 0
		b.Brightness = opts.brightness or 1.8
		b.ZOffset = opts.zOffset or 0
		b.Width0 = opts.width0 or 0.65
		b.Width1 = opts.width1 or 0.1
		b.CurveSize0 = opts.curve or (radius * 0.65)
		b.CurveSize1 = -(opts.curve or (radius * 0.65))
		b.Color = ColorSequence.new(col)
		b.Transparency = trans
		b.Parent = carrier
	end

	return carrier
end

--- Spawns a clean, non-physical expanding 3D shockwave shell (ForceField/Neon) that auto-cleans up.
function VFXRunner.spawnExpandingShell(parent: Instance, cf: CFrame, opts: { [string]: any }): Part
	local shell = Instance.new("Part")
	shell.Name = opts.name or "ShockwaveShell3D"
	shell.Shape = opts.shape or Enum.PartType.Ball
	shell.Material = opts.material or Enum.Material.ForceField
	local col = typeof(opts.color) == "string" and Color3.fromHex(opts.color) or (opts.color or Color3.new(1, 1, 1))
	shell.Color = col
	shell.Size = opts.startSize or Vector3.new(1, 1, 1)
	shell.Transparency = opts.startTrans or 0.25
	shell.Anchored = true
	shell.CanCollide = false
	shell.CanQuery = false
	shell.CanTouch = false
	shell.CastShadow = false
	shell.CFrame = cf
	shell.Parent = parent

	local dur = opts.duration or 0.42
	local info = TweenInfo.new(dur, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	TweenService:Create(shell, info, {
		Size = opts.endSize or Vector3.new(16, 16, 16),
		Transparency = 1,
	}):Play()
	Debris:AddItem(shell, dur + 0.08)
	return shell
end

--- Emits all ParticleEmitters, Beams, PointLights, and AudioPlayers inside `container`.
function VFXRunner.emit(container: Instance, scale: number?): number
	local s = scale or 1
	local maxEnd = 0

	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			local emitDelay = (desc:GetAttribute("EmitDelay") :: number?) or 0
			local count = (desc:GetAttribute("EmitCount") :: number?) or 0
			local duration = (desc:GetAttribute("EmitDuration") :: number?) or 0
			local endTime = emitDelay + duration + desc.Lifetime.Max
			if endTime > maxEnd then
				maxEnd = endTime
			end

			task.delay(emitDelay, function()
				if not desc.Parent then
					return
				end
				if count > 0 then
					desc:Emit(count)
				end
				if duration > 0 then
					desc.Enabled = true
					task.delay(duration, function()
						if desc.Parent then
							desc.Enabled = false
						end
					end)
				end
			end)
		elseif desc:IsA("Beam") then
			local emitDelay = (desc:GetAttribute("EmitDelay") :: number?) or 0
			local duration = (desc:GetAttribute("Duration") :: number?) or 0
			local targetW0 = ((desc:GetAttribute("Width0") :: number?) or desc.Width0) * s
			local targetW1 = ((desc:GetAttribute("Width1") :: number?) or desc.Width1) * s
			if duration > 0 then
				if emitDelay + duration > maxEnd then
					maxEnd = emitDelay + duration
				end
				desc.Enabled = false
				desc.Width0 = targetW0
				desc.Width1 = targetW1
				task.delay(emitDelay, function()
					if not desc.Parent then
						return
					end
					desc.Enabled = true
					local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					local tween = TweenService:Create(desc, info, { Width0 = 0, Width1 = 0 })
					tween:Play()
					tween.Completed:Once(function()
						if desc.Parent then
							desc.Enabled = false
						end
					end)
				end)
			end
		elseif desc:IsA("PointLight") then
			local emitDelay = (desc:GetAttribute("EmitDelay") :: number?) or 0
			local duration = (desc:GetAttribute("Duration") :: number?) or 0.35
			local peak = desc.Brightness
			if emitDelay + duration > maxEnd then
				maxEnd = emitDelay + duration
			end
			desc.Enabled = false
			task.delay(emitDelay, function()
				if not desc.Parent then
					return
				end
				desc.Brightness = peak
				desc.Enabled = true
				TweenService:Create(
					desc,
					TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)
		elseif desc:IsA("AudioPlayer") then
			local emitDelay = (desc:GetAttribute("EmitDelay") :: number?) or 0
			task.delay(emitDelay, function()
				if desc.Parent then
					desc:Play()
				end
			end)
		end
	end

	return maxEnd
end

--- Clones a VFX template at `cf`, emits it, and cleans it up automatically.
function VFXRunner.spawnOnce(template: Instance, cf: CFrame, parent: Instance, scale: number?): Instance
	local clone = template:Clone()
	if clone:IsA("BasePart") then
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CastShadow = false
		clone.CFrame = cf
	elseif clone:IsA("Model") then
		clone:PivotTo(cf)
	end
	if scale and scale ~= 1 and clone:IsA("Model") then
		clone:ScaleTo(clone:GetScale() * scale)
	end
	clone.Parent = parent

	local ttl = math.max(VFXRunner.emit(clone, scale), 0.25)
	Debris:AddItem(clone, ttl + 0.1)
	return clone
end

return VFXRunner
