-- VesperUI :: Components/Dropdown.lua
-- Midnight Slate Bento Dropdown with crisp select box, soft accent-highlighted active rows,
-- pure-vector cobalt checkmarks, single/multi-select, live search, and Refresh().

local Creator = require(script.Parent.Parent.Core.Creator)
local Animator = require(script.Parent.Parent.Core.Animator)
local Icons = require(script.Parent.Parent.Core.Icons)
local Signal = require(script.Parent.Parent.Core.Signal)
local ThemeManager = require(script.Parent.Parent.Themes.ThemeManager)

local Dropdown = {}

export type DropdownOptions = {
	Title: string?,
	Description: string?,
	Values: { string }?,
	Default: (string | { string })?,
	Multi: boolean?,
	AllowNull: boolean?,
	Searchable: boolean?,
	MaxVisible: number?,
	Opened: boolean?,
	Flag: string?,
	Tooltip: string?,
	FullWidth: boolean?,
	Column: ("Left" | "Right")?,
	Callback: ((any) -> ())?,
}

function Dropdown.Create(ctx: any, options: DropdownOptions)
	local titleText = options.Title or "Dropdown"
	local descText = options.Description or ""
	local items: { string } = table.clone(options.Values or {})
	local multi = options.Multi == true
	local allowNull = options.AllowNull == true
	local searchable = if options.Searchable ~= nil then options.Searchable else (#items >= 6)
	local maxVisible = options.MaxVisible or 4
	local callback = options.Callback
	local changedSignal = Signal.new()
	local parentContainer = if ctx.ResolveParent then ctx.ResolveParent(options) else ctx.Container

	local selectedMap: { [string]: boolean } = {}
	local selectedSingle: string? = nil

	if multi then
		if type(options.Default) == "table" then
			for _, v in ipairs(options.Default :: { string }) do
				selectedMap[v] = true
			end
		elseif type(options.Default) == "string" then
			selectedMap[options.Default :: string] = true
		end
	else
		if type(options.Default) == "string" then
			selectedSingle = options.Default :: string
		elseif not allowNull and #items > 0 then
			selectedSingle = items[1]
		end
	end

	local hasDesc = descText ~= ""
	local baseHeight = if hasDesc then 86 else 72
	local isOpen = options.Opened == true

	local card = Creator.New("Frame", {
		Name = "Dropdown_" .. titleText,
		Size = UDim2.new(1, 0, 0, baseHeight),
		ClipsDescendants = true,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Surface" },
		Parent = parentContainer,
	}, {
		Creator.Corner(8),
		Creator.Padding(10, 14, 10, 14),
	})

	local stroke = Creator.Stroke("Stroke", 1, 0)
	stroke.Parent = card

	local titleLabel = Creator.New("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = titleText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = card,
	})

	local selectTopY = 23
	if hasDesc then
		Creator.New("TextLabel", {
			Name = "Description",
			Position = UDim2.fromOffset(0, 19),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = descText,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
			Theme = { TextColor3 = "TextMuted" },
			Parent = card,
		})
		selectTopY = 36
	end

	local selectBtn = Creator.New("TextButton", {
		Name = "SelectBox",
		Position = UDim2.fromOffset(0, selectTopY),
		Size = UDim2.new(1, 0, 0, 30),
		Text = "",
		ZIndex = 8,
		Theme = { BackgroundColor3 = "Input" },
		Parent = card,
	}, {
		Creator.Corner(6),
		Creator.Padding(0, 10, 0, 10),
	})

	local selectStroke = Creator.Stroke("Stroke", 1, 0)
	selectStroke.Parent = selectBtn

	local selectedLabel = Creator.New("TextLabel", {
		Name = "SelectedText",
		Size = UDim2.new(1, -20, 1, 0),
		BackgroundTransparency = 1,
		Text = "None",
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
		Theme = { TextColor3 = "Text" },
		Parent = selectBtn,
	})

	local chevron = Icons.Create("chevron", 11, ThemeManager.Get("TextSecondary"), 9)
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, 0, 0.5, 0)
	chevron.Parent = selectBtn

	-- Inline popover tray
	local trayTopY = selectTopY + 36
	local tray = Creator.New("Frame", {
		Name = "Tray",
		Position = UDim2.fromOffset(0, trayTopY),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 8,
		Parent = card,
	}, {
		Creator.List(6),
	})

	local searchBox: TextBox? = nil
	if searchable then
		local searchWrap = Creator.New("Frame", {
			Name = "SearchWrap",
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 8,
			Theme = { BackgroundColor3 = "Input" },
			Parent = tray,
		}, {
			Creator.Corner(9),
			Creator.Stroke("Stroke", 1, 0.2),
			Creator.Padding(0, 10, 0, 10),
		})

		local searchIco = Icons.Create("search-vector", 11, ThemeManager.Get("TextMuted"), 9)
		searchIco.AnchorPoint = Vector2.new(0, 0.5)
		searchIco.Position = UDim2.new(0, 0, 0.5, 0)
		searchIco.Parent = searchWrap

		searchBox = Creator.New("TextBox", {
			Name = "SearchInput",
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -18, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Filter options...",
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 9,
			Theme = {
				TextColor3 = "Text",
				PlaceholderColor3 = "TextMuted",
			},
			Parent = searchWrap,
		})
	end

	local listScroll = Creator.New("ScrollingFrame", {
		Name = "OptionsScroll",
		Size = UDim2.new(1, 0, 0, 0),
		CanvasSize = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		BorderSizePixel = 0,
		ZIndex = 8,
		Theme = { ScrollBarImageColor3 = "Stroke" },
		Parent = tray,
	})

	local listLayout = Creator.List(4)
	listLayout.Parent = listScroll

	local optionRows: { { value: string, button: TextButton, check: GuiObject, label: TextLabel } } = {}

	local function getSummaryText(): string
		if multi then
			local picked = {}
			for _, item in ipairs(items) do
				if selectedMap[item] then
					table.insert(picked, item)
				end
			end
			if #picked == 0 then
				return "None"
			elseif #picked <= 2 then
				return table.concat(picked, ", ")
			else
				return picked[1] .. ", +" .. tostring(#picked - 1)
			end
		else
			return selectedSingle or "None"
		end
	end

	local function getCurrentValue(): any
		if multi then
			local list = {}
			for _, item in ipairs(items) do
				if selectedMap[item] then
					table.insert(list, item)
				end
			end
			return list
		else
			return selectedSingle
		end
	end

	local function updateSelectedLabel()
		local text = getSummaryText()
		selectedLabel.Text = text
		selectedLabel.TextColor3 = ThemeManager.Get(if text == "None" then "TextMuted" else "Text")
	end

	local function computeOpenHeight(): number
		local visibleCount = 0
		for _, row in ipairs(optionRows) do
			if row.button.Visible then
				visibleCount += 1
			end
		end
		local capped = math.min(math.max(1, visibleCount), maxVisible)
		local listH = capped * 32 + math.max(0, capped - 1) * 4
		listScroll.Size = UDim2.new(1, 0, 0, listH)
		listScroll.CanvasSize = UDim2.fromOffset(0, visibleCount * 32 + math.max(0, visibleCount - 1) * 4)

		local extra = (if searchable then 36 else 0) + listH + 8
		tray.Size = UDim2.new(1, 0, 0, extra)
		return baseHeight + extra + 4
	end

	local function refreshOptionVisuals()
		for _, row in ipairs(optionRows) do
			local active = if multi then (selectedMap[row.value] == true) else (selectedSingle == row.value)
			if active then
				Animator.Tween(row.button, { BackgroundColor3 = ThemeManager.Get("AccentSoft"), BackgroundTransparency = 0 }, "Snappy")
				Animator.Tween(row.label, { TextColor3 = ThemeManager.Get("Text") }, "Snappy")
				row.check.Visible = true
				Icons.SetColor(row.check, ThemeManager.Get("Accent"))
			else
				Animator.Tween(row.button, { BackgroundColor3 = ThemeManager.Get("Input"), BackgroundTransparency = 1 }, "Snappy")
				Animator.Tween(row.label, { TextColor3 = ThemeManager.Get("TextSecondary") }, "Snappy")
				row.check.Visible = false
			end
		end
		updateSelectedLabel()
	end

	local function setOpen(open: boolean, instant: boolean?)
		isOpen = open
		local preset = if instant then "Instant" else "Smooth"
		if open then
			local targetH = computeOpenHeight()
			Animator.Tween(card, { Size = UDim2.new(1, 0, 0, targetH) }, preset)
			Animator.Tween(chevron, { Rotation = 180 }, preset)
			Animator.Tween(selectStroke, { Color = ThemeManager.Get("Accent") }, "Snappy")
		else
			Animator.Tween(card, { Size = UDim2.new(1, 0, 0, baseHeight) }, preset)
			Animator.Tween(chevron, { Rotation = 0 }, preset)
			Animator.Tween(selectStroke, { Color = ThemeManager.Get("Stroke") }, "Snappy")
		end
	end

	local api = {
		Type = "Dropdown",
		Instance = card,
		Title = titleText,
		Flag = options.Flag,
		Value = getCurrentValue(),
		Changed = changedSignal,
	}

	local function fireChange()
		local val = getCurrentValue()
		api.Value = val
		changedSignal:Fire(val)
		if callback then
			task.spawn(callback, val)
		end
	end

	local function rebuildOptions()
		for _, child in ipairs(listScroll:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		table.clear(optionRows)

		for idx, item in ipairs(items) do
			local optBtn = Creator.New("TextButton", {
				Name = "Opt_" .. tostring(idx),
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 9,
				Theme = { BackgroundColor3 = "Input" },
				Parent = listScroll,
			}, {
				Creator.Corner(9),
				Creator.Padding(0, 12, 0, 12),
			})

			local lbl = Creator.New("TextLabel", {
				Name = "Label",
				Size = UDim2.new(1, -22, 1, 0),
				BackgroundTransparency = 1,
				Text = item,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 10,
				Theme = { TextColor3 = "TextSecondary" },
				Parent = optBtn,
			})

			-- Crisp cobalt vector checkmark on the right (matches Concept 4!)
			local check = Icons.Create("check-vector", 13, ThemeManager.Get("Accent"), 10)
			check.AnchorPoint = Vector2.new(1, 0.5)
			check.Position = UDim2.new(1, 0, 0.5, 0)
			check.Visible = false
			check.Parent = optBtn

			optBtn.MouseEnter:Connect(function()
				local active = if multi then (selectedMap[item] == true) else (selectedSingle == item)
				if not active then
					Animator.Tween(optBtn, { BackgroundTransparency = 0.2 }, "Snappy")
				end
			end)
			optBtn.MouseLeave:Connect(function()
				local active = if multi then (selectedMap[item] == true) else (selectedSingle == item)
				if not active then
					Animator.Tween(optBtn, { BackgroundTransparency = 1 }, "Snappy")
				end
			end)

			optBtn.MouseButton1Click:Connect(function()
				if multi then
					selectedMap[item] = not selectedMap[item]
					refreshOptionVisuals()
					fireChange()
				else
					if selectedSingle == item and allowNull then
						selectedSingle = nil
					else
						selectedSingle = item
					end
					refreshOptionVisuals()
					fireChange()
					setOpen(false)
				end
			end)

			table.insert(optionRows, {
				value = item,
				button = optBtn,
				check = check,
				label = lbl,
			})
		end

		refreshOptionVisuals()
		if isOpen then
			setOpen(true, true)
		end
	end

	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local query = string.lower(searchBox.Text)
			for _, row in ipairs(optionRows) do
				row.button.Visible = (query == "" or string.find(string.lower(row.value), query, 1, true) ~= nil)
			end
			if isOpen then
				Animator.Tween(card, { Size = UDim2.new(1, 0, 0, computeOpenHeight()) }, "Snappy")
			end
		end)
	end

	selectBtn.MouseEnter:Connect(function()
		if not isOpen then
			Animator.Tween(selectStroke, { Color = ThemeManager.Get("Accent"), Transparency = 0.45 }, "Snappy")
		end
	end)
	selectBtn.MouseLeave:Connect(function()
		if not isOpen then
			Animator.Tween(selectStroke, { Color = ThemeManager.Get("Stroke"), Transparency = 0.1 }, "Snappy")
		end
	end)
	selectBtn.MouseButton1Click:Connect(function()
		setOpen(not isOpen)
	end)

	local themeConn = ThemeManager.OnChange(function()
		refreshOptionVisuals()
	end)
	if ctx.Maid then
		ctx.Maid:GiveTask(themeConn)
	end

	rebuildOptions()

	function api:SetValue(val: any, silent: boolean?)
		if multi then
			table.clear(selectedMap)
			if type(val) == "table" then
				for _, v in ipairs(val) do
					selectedMap[tostring(v)] = true
				end
			end
		else
			selectedSingle = if val == nil then nil else tostring(val)
		end
		api.Value = getCurrentValue()
		refreshOptionVisuals()
		if not silent then
			fireChange()
		end
	end

	function api:GetValue(): any
		return getCurrentValue()
	end

	function api:Refresh(newValues: { string }, clearSelection: boolean?)
		items = table.clone(newValues or {})
		if clearSelection then
			table.clear(selectedMap)
			selectedSingle = if not multi and not allowNull and #items > 0 then items[1] else nil
		end
		rebuildOptions()
	end

	function api:OnChanged(fn: (any) -> ())
		return changedSignal:Connect(fn)
	end

	function api:SetTitle(newTitle: string)
		api.Title = newTitle
		titleLabel.Text = newTitle
	end

	function api:SetVisible(vis: boolean)
		card.Visible = vis
	end

	function api:Serialize()
		return getCurrentValue()
	end

	function api:Deserialize(raw: any)
		api:SetValue(raw, false)
	end

	if options.Tooltip and ctx.Tooltip then
		ctx.Tooltip:Attach(card, options.Tooltip)
	end

	if options.Flag and ctx.RegisterFlag then
		ctx.RegisterFlag(options.Flag, api)
	end

	if ctx.RegisterSearchable then
		ctx.RegisterSearchable(card, titleText .. " " .. descText)
	end

	return api
end

return Dropdown
