-- VesperUI :: Core/Creator.lua
-- Declarative Roblox UI builder with Liquid Glass specular borders, delicate studio shadows, and auto theme binding.

local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Creator = {}

function Creator.New(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)

	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
		inst.Font = Enum.Font.GothamMedium
		inst.TextColor3 = ThemeManager.Get("Text")
	end
	if inst:IsA("TextButton") or inst:IsA("ImageButton") then
		inst.AutoButtonColor = false
	end

	local parent: Instance? = nil
	local themeMap: { [string]: any }? = nil

	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parent = v
			elseif k == "Theme" then
				themeMap = v
			else
				(inst :: any)[k] = v
			end
		end
	end

	if themeMap then
		for prop, tokenOrSpec in pairs(themeMap) do
			if type(tokenOrSpec) == "string" then
				ThemeManager.Bind(inst, prop, tokenOrSpec)
			elseif type(tokenOrSpec) == "table" then
				ThemeManager.Bind(inst, prop, tokenOrSpec[1], tokenOrSpec[2])
			end
		end
	end

	if children then
		for _, child in ipairs(children) do
			if typeof(child) == "Instance" then
				child.Parent = inst
			end
		end
	end

	if parent then
		inst.Parent = parent
	end

	return inst
end

function Creator.Corner(radius: number): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	return c
end

function Creator.PillCorner(): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	return c
end

function Creator.Stroke(tokenOrColor: (string | Color3)?, thickness: number?, transparency: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0

	if typeof(tokenOrColor) == "Color3" then
		stroke.Color = tokenOrColor
	else
		ThemeManager.Bind(stroke, "Color", (tokenOrColor :: string?) or "Stroke")
	end

	return stroke
end

-- Specular top-lit Liquid Glass border (bright top rim fading gently into soft lower rim)
function Creator.GlassRim(thickness: number?): UIStroke
	local stroke = Creator.Stroke("StrokeStrong", thickness or 1.25, 0.18)
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.0),
		NumberSequenceKeypoint.new(0.45, 0.42),
		NumberSequenceKeypoint.new(1.0, 0.25),
	})
	grad.Parent = stroke
	return stroke
end

function Creator.Padding(top: number, right: number?, bottom: number?, left: number?): UIPadding
	local p = Instance.new("UIPadding")
	local r = right or top
	local b = bottom or top
	local l = left or r
	p.PaddingTop = UDim.new(0, top)
	p.PaddingRight = UDim.new(0, r)
	p.PaddingBottom = UDim.new(0, b)
	p.PaddingLeft = UDim.new(0, l)
	return p
end

function Creator.List(padding: number?, direction: Enum.FillDirection?, hAlign: Enum.HorizontalAlignment?, vAlign: Enum.VerticalAlignment?): UIListLayout
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, padding or 8)
	list.FillDirection = direction or Enum.FillDirection.Vertical
	list.HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left
	list.VerticalAlignment = vAlign or Enum.VerticalAlignment.Top
	list.SortOrder = Enum.SortOrder.LayoutOrder
	return list
end

-- Hollow feathered outer shadow (ONLY draws outside the glass perimeter via UIStroke — zero dark bleed through translucent glass!)
function Creator.AmbientShadow(parent: GuiObject, radius: number?, soft: boolean?): Frame
	local r = radius or 20
	local holder = Creator.New("Frame", {
		Name = "AmbientShadow",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		ZIndex = math.max(0, parent.ZIndex - 1),
		Parent = parent,
	})

	local rings = if soft
		then {
			{ thickness = 3, alpha = 0.90 },
			{ thickness = 7, alpha = 0.95 },
		}
		else {
			{ thickness = 3, alpha = 0.89 },
			{ thickness = 8, alpha = 0.94 },
			{ thickness = 15, alpha = 0.97 },
		}

	for i, spec in ipairs(rings) do
		local ring = Creator.New("Frame", {
			Name = "Halo" .. tostring(i),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = holder.ZIndex,
			Parent = holder,
		}, {
			Creator.Corner(r),
		})
		local s = Creator.Stroke("Shadow", spec.thickness, spec.alpha)
		s.Parent = ring
	end

	return holder
end

return Creator
