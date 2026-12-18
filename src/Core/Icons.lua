-- VesperUI :: Core/Icons.lua
-- 100% Pure-Roblox Vector Icon Engine (zero Unicode tofu boxes, zero OS emojis, zero broken asset IDs)
-- plus full support for custom rbxassetid:// icons via VesperUI:RegisterIcons().

local Icons = {}

local customAssets: { [string]: string } = {}

function Icons.Register(map: { [string]: string })
	for name, assetId in pairs(map) do
		customAssets[string.lower(name)] = assetId
	end
end

local function makeBar(parent: Instance, size: UDim2, pos: UDim2, rot: number, color: Color3, zIndex: number, radius: UDim?): Frame
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Size = size
	bar.Position = pos
	bar.Rotation = rot
	bar.BackgroundColor3 = color
	bar.BorderSizePixel = 0
	bar.ZIndex = zIndex
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius or UDim.new(1, 0)
	corner.Parent = bar
	bar.Parent = parent
	return bar
end

local function makeRing(parent: Instance, size: UDim2, pos: UDim2, strokeThickness: number, color: Color3, zIndex: number, cornerRadius: UDim?): Frame
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Size = size
	ring.Position = pos
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	ring.ZIndex = zIndex
	local c = Instance.new("UICorner")
	c.CornerRadius = cornerRadius or UDim.new(1, 0)
	c.Parent = ring
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = strokeThickness
	s.Parent = ring
	ring.Parent = parent
	return ring
end

function Icons.Create(nameOrAsset: string?, size: number, color: Color3, zIndex: number?): GuiObject
	local z = zIndex or 5
	local container = Instance.new("Frame")
	container.Name = "Icon"
	container.Size = UDim2.fromOffset(size, size)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.ZIndex = z

	if not nameOrAsset or nameOrAsset == "" then
		return container
	end

	-- 1. Direct Roblox asset URL / ID
	if string.find(nameOrAsset, "rbxassetid://", 1, true)
		or string.find(nameOrAsset, "rbxasset://", 1, true)
		or string.find(nameOrAsset, "http", 1, true)
	then
		local img = Instance.new("ImageLabel")
		img.Name = "Image"
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = nameOrAsset
		img.ImageColor3 = color
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = z
		img.Parent = container
		return container
	end

	local key = string.lower(nameOrAsset)

	-- 2. User-registered custom asset
	if customAssets[key] then
		local img = Instance.new("ImageLabel")
		img.Name = "Image"
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = customAssets[key]
		img.ImageColor3 = color
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = z
		img.Parent = container
		return container
	end

	-- 3. Crisp 100% pure-Roblox geometric vector primitives (guaranteed sharp on Windows/Mac/iOS/Android)
	local stroke = math.max(1.5, math.floor(size * 0.11 + 0.5))

	if key == "vesper" or key == "vesper-logo" then
		-- Official Vesper Concept B Logo: Two sleek intersecting V blades (left crisp white, right Accent sky-blue)
		-- cradling a sharp 4-point Evening Star spark!
		local accentColor = Color3.fromRGB(56, 189, 248)
		local whiteColor = Color3.fromRGB(248, 250, 252)
		-- If caller passed a custom accent color, use it on the right blade; if neutral/white, keep signature Arctic Sky Blue
		if color ~= whiteColor and color ~= Color3.fromRGB(241, 245, 249) and color ~= Color3.fromRGB(255, 255, 255) then
			accentColor = color
		end

		local bladeW = math.max(2.5, math.floor(size * 0.17 + 0.5))
		local bladeH = math.max(10, math.floor(size * 0.78 + 0.5))

		-- Left crisp white blade (angled down-right)
		local leftBlade = makeBar(
			container,
			UDim2.fromOffset(bladeW, bladeH),
			UDim2.fromScale(0.34, 0.50),
			-26,
			whiteColor,
			z + 1,
			UDim.new(0, math.max(1, math.floor(bladeW * 0.35)))
		)
		leftBlade.Name = "VesperLeftBlade"

		-- Right luminous Accent sky-blue blade (angled down-left, overlapping cleanly at bottom apex)
		local rightBlade = makeBar(
			container,
			UDim2.fromOffset(bladeW, bladeH),
			UDim2.fromScale(0.64, 0.52),
			26,
			accentColor,
			z + 2,
			UDim.new(0, math.max(1, math.floor(bladeW * 0.35)))
		)
		rightBlade.Name = "VesperAccentBlade"

		-- Crisp 4-point Evening Star spark hovering cleanly in the V's upper cradle
		local sparkMajor = math.max(5, math.floor(size * 0.32 + 0.5))
		local sparkMinor = math.max(1.5, math.floor(size * 0.09 + 0.5))
		local sparkCore = math.max(3, math.floor(size * 0.14 + 0.5))
		local s1 = makeBar(container, UDim2.fromOffset(sparkMinor, sparkMajor), UDim2.fromScale(0.50, 0.25), 0, whiteColor, z + 3)
		s1.Name = "VesperSparkV"
		local s2 = makeBar(container, UDim2.fromOffset(sparkMajor, sparkMinor), UDim2.fromScale(0.50, 0.25), 0, whiteColor, z + 3)
		s2.Name = "VesperSparkH"
		local s3 = makeBar(container, UDim2.fromOffset(sparkCore, sparkCore), UDim2.fromScale(0.50, 0.25), 45, whiteColor, z + 3, UDim.new(0, 1))
		s3.Name = "VesperSparkCore"
		return container

	elseif key == "spark" or key == "star" or key == "combat" then
		-- Razor-sharp 4-point starburst diamond (vertical + horizontal tapered needles + center diamond)
		local major = math.max(8, math.floor(size * 0.88))
		local minor = math.max(3, math.floor(size * 0.24))
		local core = math.max(5, math.floor(size * 0.36))
		makeBar(container, UDim2.fromOffset(minor, major), UDim2.fromScale(0.5, 0.5), 0, color, z)
		makeBar(container, UDim2.fromOffset(major, minor), UDim2.fromScale(0.5, 0.5), 0, color, z)
		makeBar(container, UDim2.fromOffset(core, core), UDim2.fromScale(0.5, 0.5), 45, color, z, UDim.new(0, 2))
		return container

	elseif key == "home" then
		-- Clean minimalist house (pitched roof + walls + doorway)
		local roofArm = math.max(5, math.floor(size * 0.52))
		makeBar(container, UDim2.fromOffset(roofArm, stroke), UDim2.fromScale(0.32, 0.32), -42, color, z)
		makeBar(container, UDim2.fromOffset(roofArm, stroke), UDim2.fromScale(0.68, 0.32), 42, color, z)
		local wallH = math.max(5, math.floor(size * 0.44))
		makeBar(container, UDim2.fromOffset(stroke, wallH), UDim2.fromScale(0.24, 0.64), 0, color, z)
		makeBar(container, UDim2.fromOffset(stroke, wallH), UDim2.fromScale(0.76, 0.64), 0, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.58), stroke), UDim2.fromScale(0.5, 0.84), 0, color, z)
		return container

	elseif key == "sliders" then
		-- Crisp 3-track equalizer with knobs
		local w = math.max(8, math.floor(size * 0.80))
		local s = math.max(1.3, math.floor(size * 0.09 + 0.5))
		local knob = math.max(3.5, math.floor(size * 0.22 + 0.5))
		makeBar(container, UDim2.fromOffset(w, s), UDim2.fromScale(0.5, 0.22), 0, color, z)
		makeBar(container, UDim2.fromOffset(knob, knob), UDim2.fromScale(0.34, 0.22), 0, color, z + 1)
		makeBar(container, UDim2.fromOffset(w, s), UDim2.fromScale(0.5, 0.50), 0, color, z)
		makeBar(container, UDim2.fromOffset(knob, knob), UDim2.fromScale(0.68, 0.50), 0, color, z + 1)
		makeBar(container, UDim2.fromOffset(w, s), UDim2.fromScale(0.5, 0.78), 0, color, z)
		makeBar(container, UDim2.fromOffset(knob, knob), UDim2.fromScale(0.42, 0.78), 0, color, z + 1)
		return container

	elseif key == "eye" or key == "visuals" then
		-- Clean eye contour + pupil
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.86), math.floor(size * 0.52)), UDim2.fromScale(0.5, 0.5), stroke, color, z)
		local pupil = math.max(4, math.floor(size * 0.28))
		makeBar(container, UDim2.fromOffset(pupil, pupil), UDim2.fromScale(0.5, 0.5), 0, color, z + 1)
		return container

	elseif key == "settings" or key == "gear" or key == "wrench" then
		-- Crisp mechanical gear (ring + 4 crossing spokes -> 8 teeth + center ring)
		local toothLen = math.max(9, math.floor(size * 0.84))
		local toothW = math.max(2, math.floor(size * 0.16))
		for _, angle in ipairs({ 0, 45, 90, 135 }) do
			makeBar(container, UDim2.fromOffset(toothW, toothLen), UDim2.fromScale(0.5, 0.5), angle, color, z, UDim.new(0, 1))
		end
		local bodySize = math.max(7, math.floor(size * 0.56))
		makeBar(container, UDim2.fromOffset(bodySize, bodySize), UDim2.fromScale(0.5, 0.5), 0, color, z + 1)
		local innerRing = math.max(4, math.floor(size * 0.30))
		makeRing(container, UDim2.fromOffset(innerRing, innerRing), UDim2.fromScale(0.5, 0.5), math.max(1.5, stroke), Color3.fromRGB(255, 255, 255), z + 2)
		-- Mark inner dot with special tag so Icons.SetColor preserves center contrast or uses ring cutout cleanly
		-- Even cleaner: build settings as pure hollow ring + 6 outer radial pips!
		for _, child in ipairs(container:GetChildren()) do
			child:Destroy()
		end
		local outer = math.max(7, math.floor(size * 0.54))
		makeRing(container, UDim2.fromOffset(outer, outer), UDim2.fromScale(0.5, 0.5), stroke, color, z + 1)
		local pip = math.max(2, math.floor(size * 0.16))
		local rad = 0.39
		for i = 0, 5 do
			local a = math.rad(i * 60)
			makeBar(
				container,
				UDim2.fromOffset(pip, pip),
				UDim2.fromScale(0.5 + math.cos(a) * rad, 0.5 + math.sin(a) * rad),
				0,
				color,
				z
			)
		end
		return container

	elseif key == "bolt" or key == "zap" or key == "flame" then
		-- Crisp geometric lightning bolt (zero OS emoji!)
		local barW = math.max(2, math.floor(size * 0.15))
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.44), barW), UDim2.fromScale(0.42, 0.30), -52, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.42), barW), UDim2.fromScale(0.50, 0.50), 0, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.44), barW), UDim2.fromScale(0.58, 0.70), -52, color, z)
		return container

	elseif key == "palette" or key == "theme" then
		-- Clean palette ring + 3 accent dots
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.80), math.floor(size * 0.80)), UDim2.fromScale(0.5, 0.5), stroke, color, z)
		local d = math.max(2.5, math.floor(size * 0.16))
		makeBar(container, UDim2.fromOffset(d, d), UDim2.fromScale(0.36, 0.40), 0, color, z + 1)
		makeBar(container, UDim2.fromOffset(d, d), UDim2.fromScale(0.62, 0.38), 0, color, z + 1)
		makeBar(container, UDim2.fromOffset(d, d), UDim2.fromScale(0.46, 0.64), 0, color, z + 1)
		return container

	elseif key == "key" then
		-- Clean key (circular bow + shaft + 2 teeth)
		local bow = math.max(5, math.floor(size * 0.40))
		makeRing(container, UDim2.fromOffset(bow, bow), UDim2.fromScale(0.30, 0.50), stroke, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.44), stroke), UDim2.fromScale(0.68, 0.50), 0, color, z)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.22)), UDim2.fromScale(0.84, 0.60), 0, color, z)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.18)), UDim2.fromScale(0.68, 0.58), 0, color, z)
		return container

	elseif key == "globe" or key == "target" or key == "compass" then
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.82), math.floor(size * 0.82)), UDim2.fromScale(0.5, 0.5), stroke, color, z)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.40), math.floor(size * 0.82)), UDim2.fromScale(0.5, 0.5), math.max(1.2, stroke * 0.85), color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.78), math.max(1.2, stroke * 0.85)), UDim2.fromScale(0.5, 0.5), 0, color, z)
		return container

	elseif key == "config" or key == "layers" or key == "folder" or key == "box" then
		local w = math.floor(size * 0.58)
		local h = math.floor(size * 0.58)
		local r = UDim.new(0, 3)
		makeRing(container, UDim2.fromOffset(w, h), UDim2.fromScale(0.40, 0.42), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(w, h), UDim2.fromScale(0.62, 0.60), stroke, color, z + 1, r)
		return container

	elseif key == "save" then
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.48)), UDim2.fromScale(0.5, 0.36), 0, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.30), stroke), UDim2.fromScale(0.40, 0.54), 45, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.30), stroke), UDim2.fromScale(0.60, 0.54), -45, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.72), stroke), UDim2.fromScale(0.5, 0.82), 0, color, z)
		return container

	elseif key == "lock" or key == "shield" then
		local r = UDim.new(0, 3)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.44), math.floor(size * 0.42)), UDim2.fromScale(0.5, 0.32), stroke, color, z)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.68), math.floor(size * 0.48)), UDim2.fromScale(0.5, 0.66), stroke, color, z + 1, r)
		return container

	elseif key == "user" or key == "player" then
		local head = math.max(4, math.floor(size * 0.34))
		makeRing(container, UDim2.fromOffset(head, head), UDim2.fromScale(0.5, 0.32), stroke, color, z)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.66), math.floor(size * 0.34)), UDim2.fromScale(0.5, 0.74), stroke, color, z)
		return container

	elseif key == "info" then
		local dot = math.max(2, math.floor(size * 0.17))
		makeBar(container, UDim2.fromOffset(dot, dot), UDim2.fromScale(0.5, 0.25), 0, color, z)
		makeBar(container, UDim2.fromOffset(dot, math.floor(size * 0.44)), UDim2.fromScale(0.5, 0.63), 0, color, z)
		return container

	elseif key == "warning" then
		local dot = math.max(2, math.floor(size * 0.17))
		makeBar(container, UDim2.fromOffset(dot, math.floor(size * 0.44)), UDim2.fromScale(0.5, 0.38), 0, color, z)
		makeBar(container, UDim2.fromOffset(dot, dot), UDim2.fromScale(0.5, 0.76), 0, color, z)
		return container

	elseif key == "close" or key == "x" or key == "error" then
		local len = math.floor(size * 0.66)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), 45, color, z)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), -45, color, z)
		return container

	elseif key == "minimize" or key == "minus" then
		local len = math.floor(size * 0.60)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.52), 0, color, z)
		return container

	elseif key == "plus" or key == "add" then
		local len = math.floor(size * 0.62)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), 0, color, z)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.5), 90, color, z)
		return container

	elseif key == "chevron" or key == "chevron-down" then
		local arm = math.max(4, math.floor(size * 0.44))
		makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.37, 0.52), 45, color, z)
		makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.63, 0.52), -45, color, z)
		return container

	elseif key == "chevron-right" then
		local arm = math.max(4, math.floor(size * 0.44))
		makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.52, 0.37), 45, color, z)
		makeBar(container, UDim2.fromOffset(arm, stroke), UDim2.fromScale(0.52, 0.63), -45, color, z)
		return container

	elseif key == "check-vector" or key == "check" or key == "success" then
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.34), stroke), UDim2.fromScale(0.32, 0.58), 45, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.58), stroke), UDim2.fromScale(0.58, 0.48), -45, color, z)
		return container

	elseif key == "search-vector" or key == "search" then
		local ringSize = math.floor(size * 0.56)
		makeRing(container, UDim2.fromOffset(ringSize, ringSize), UDim2.fromScale(0.42, 0.42), stroke, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.34), stroke), UDim2.fromScale(0.74, 0.74), 45, color, z)
		return container

	elseif key == "grid" then
		local cell = math.floor(size * 0.34)
		local r = UDim.new(0, 2)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.28, 0.28), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.72, 0.28), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.28, 0.72), stroke, color, z, r)
		makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.72, 0.72), stroke, color, z, r)
		return container

	elseif key == "menu" then
		local len = math.floor(size * 0.68)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.28), 0, color, z)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.50), 0, color, z)
		makeBar(container, UDim2.fromOffset(len, stroke), UDim2.fromScale(0.5, 0.72), 0, color, z)
		return container

	elseif key == "calendar" or key == "events" then
		-- Clean calendar box with header bar & two top rings
		local r = UDim.new(0, 2)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.78), math.floor(size * 0.72)), UDim2.fromScale(0.5, 0.56), stroke, color, z, r)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.74), stroke), UDim2.fromScale(0.5, 0.40), 0, color, z)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.22)), UDim2.fromScale(0.32, 0.20), 0, color, z)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.22)), UDim2.fromScale(0.68, 0.20), 0, color, z)
		return container

	elseif key == "gift" then
		-- Clean gift box with vertical ribbon & bow loops
		local r = UDim.new(0, 2)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.76), math.floor(size * 0.62)), UDim2.fromScale(0.5, 0.60), stroke, color, z, r)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.62)), UDim2.fromScale(0.5, 0.60), 0, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.80), stroke), UDim2.fromScale(0.5, 0.46), 0, color, z)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.26), math.floor(size * 0.22)), UDim2.fromScale(0.38, 0.22), stroke, color, z)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.26), math.floor(size * 0.22)), UDim2.fromScale(0.62, 0.22), stroke, color, z)
		return container

	elseif key == "snowflake" or key == "snow" then
		-- Crisp 6-spoke snowflake star
		local len = math.max(9, math.floor(size * 0.84))
		local s = math.max(1.3, stroke * 0.9)
		makeBar(container, UDim2.fromOffset(len, s), UDim2.fromScale(0.5, 0.5), 0, color, z)
		makeBar(container, UDim2.fromOffset(len, s), UDim2.fromScale(0.5, 0.5), 60, color, z)
		makeBar(container, UDim2.fromOffset(len, s), UDim2.fromScale(0.5, 0.5), -60, color, z)
		return container

	elseif key == "collapse" then
		-- 4 inward corner chevrons (exact match to topbar collapse button in reference!)
		local arm = math.max(3.5, math.floor(size * 0.28))
		local s = math.max(1.3, stroke * 0.9)
		makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.30, 0.36), 0, color, z)
		makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.36, 0.30), 0, color, z)
		makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.70, 0.36), 0, color, z)
		makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.64, 0.30), 0, color, z)
		makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.30, 0.64), 0, color, z)
		makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.36, 0.70), 0, color, z)
		makeBar(container, UDim2.fromOffset(arm, s), UDim2.fromScale(0.70, 0.64), 0, color, z)
		makeBar(container, UDim2.fromOffset(s, arm), UDim2.fromScale(0.64, 0.70), 0, color, z)
		return container

	elseif key == "moon" or key == "crescent" then
		-- Clean crescent moon ring + inner accent
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.80), math.floor(size * 0.80)), UDim2.fromScale(0.5, 0.5), math.max(2, stroke * 1.2), color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.26), math.floor(size * 0.26)), UDim2.fromScale(0.68, 0.34), 45, color, z + 1)
		return container

	elseif key == "changelog" or key == "file" or key == "doc" then
		local r = UDim.new(0, 2)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.68), math.floor(size * 0.82)), UDim2.fromScale(0.5, 0.5), stroke, color, z, r)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.38), math.max(1.2, stroke * 0.8)), UDim2.fromScale(0.5, 0.36), 0, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.38), math.max(1.2, stroke * 0.8)), UDim2.fromScale(0.5, 0.52), 0, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.26), math.max(1.2, stroke * 0.8)), UDim2.fromScale(0.44, 0.68), 0, color, z)
		return container

	elseif key == "webhook" or key == "chat" or key == "message" then
		local r = UDim.new(0, 3)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.78), math.floor(size * 0.62)), UDim2.fromScale(0.5, 0.44), stroke, color, z, r)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.24), stroke), UDim2.fromScale(0.32, 0.80), -35, color, z)
		return container

	elseif key == "map" or key == "teleport" then
		local r = UDim.new(0, 2)
		makeRing(container, UDim2.fromOffset(math.floor(size * 0.80), math.floor(size * 0.66)), UDim2.fromScale(0.5, 0.5), stroke, color, z, r)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.62)), UDim2.fromScale(0.38, 0.5), 0, color, z)
		makeBar(container, UDim2.fromOffset(stroke, math.floor(size * 0.62)), UDim2.fromScale(0.62, 0.5), 0, color, z)
		return container

	elseif key == "resize" then
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.68), 1.5), UDim2.fromScale(0.52, 0.52), -45, color, z)
		makeBar(container, UDim2.fromOffset(math.floor(size * 0.38), 1.5), UDim2.fromScale(0.68, 0.68), -45, color, z)
		return container
	end

	-- Fallback for unknown icon name: clean 4-square grid vector (never renders a tofu box!)
	local cell = math.floor(size * 0.32)
	local r = UDim.new(0, 2)
	makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.29, 0.29), stroke, color, z, r)
	makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.71, 0.29), stroke, color, z, r)
	makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.29, 0.71), stroke, color, z, r)
	makeRing(container, UDim2.fromOffset(cell, cell), UDim2.fromScale(0.71, 0.71), stroke, color, z, r)
	return container
end

function Icons.SetColor(iconContainer: Instance, color: Color3)
	for _, child in ipairs(iconContainer:GetDescendants()) do
		if child.Name == "VesperAccentBlade" and child:IsA("Frame") then
			child.BackgroundColor3 = color
		elseif child.Name == "VesperLeftBlade" or child.Name == "VesperSparkV" or child.Name == "VesperSparkH" or child.Name == "VesperSparkCore" then
			-- Keep Logo B's crisp white left blade & evening star spark bright
		elseif child:IsA("ImageLabel") then
			child.ImageColor3 = color
		elseif child:IsA("TextLabel") then
			child.TextColor3 = color
		elseif child:IsA("UIStroke") then
			child.Color = color
		elseif child:IsA("Frame") and child.BackgroundTransparency < 1 then
			child.BackgroundColor3 = color
		end
	end
end

return Icons
