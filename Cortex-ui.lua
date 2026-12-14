local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Library = {}
Library.__index = Library

local LOGO_ASSET_ID = "rbxassetid://82536375002892"
local KEY_FOLDER = "CortexUI/Keys"
local CONFIG_FOLDER = "CortexUI/Configs"

local DefaultTheme = {
	SidebarBg = Color3.fromRGB(27, 30, 44),
	TopBarBg = Color3.fromRGB(22, 24, 36),
	CanvasBg = Color3.fromRGB(16, 18, 27),
	CardBg = Color3.fromRGB(22, 25, 37),
	CardHeader = Color3.fromRGB(28, 32, 47),
	ControlBg = Color3.fromRGB(35, 40, 58),
	TabActive = Color3.fromRGB(45, 51, 76),
	Accent = Color3.fromRGB(99, 102, 241),
	AccentSoft = Color3.fromRGB(139, 92, 246),
	Text = Color3.fromRGB(241, 244, 252),
	Muted = Color3.fromRGB(142, 150, 174),
	Border = Color3.fromRGB(47, 53, 76),
	ToggleOn = Color3.fromRGB(115, 118, 255),
	ToggleOff = Color3.fromRGB(56, 62, 84),
}

local ThemePresets = {
	Cortex = DefaultTheme,
	Ocean = {
		SidebarBg = Color3.fromRGB(22, 29, 52),
		TopBarBg = Color3.fromRGB(18, 24, 43),
		CanvasBg = Color3.fromRGB(13, 18, 34),
		CardBg = Color3.fromRGB(20, 27, 48),
		CardHeader = Color3.fromRGB(26, 35, 60),
		ControlBg = Color3.fromRGB(33, 44, 74),
		TabActive = Color3.fromRGB(42, 56, 92),
		Accent = Color3.fromRGB(56, 189, 248),
		AccentSoft = Color3.fromRGB(99, 102, 241),
		Text = Color3.fromRGB(238, 244, 255),
		Muted = Color3.fromRGB(136, 154, 186),
		Border = Color3.fromRGB(44, 59, 94),
		ToggleOn = Color3.fromRGB(56, 189, 248),
		ToggleOff = Color3.fromRGB(49, 61, 89),
	},
	Grape = {
		SidebarBg = Color3.fromRGB(34, 25, 48),
		TopBarBg = Color3.fromRGB(27, 20, 39),
		CanvasBg = Color3.fromRGB(20, 15, 29),
		CardBg = Color3.fromRGB(29, 22, 42),
		CardHeader = Color3.fromRGB(38, 29, 54),
		ControlBg = Color3.fromRGB(49, 38, 69),
		TabActive = Color3.fromRGB(63, 48, 88),
		Accent = Color3.fromRGB(168, 85, 247),
		AccentSoft = Color3.fromRGB(217, 70, 239),
		Text = Color3.fromRGB(248, 244, 255),
		Muted = Color3.fromRGB(166, 152, 188),
		Border = Color3.fromRGB(66, 51, 90),
		ToggleOn = Color3.fromRGB(168, 85, 247),
		ToggleOff = Color3.fromRGB(69, 57, 87),
	},
	Midnight = {
		SidebarBg = Color3.fromRGB(23, 35, 44),
		TopBarBg = Color3.fromRGB(18, 28, 36),
		CanvasBg = Color3.fromRGB(13, 21, 28),
		CardBg = Color3.fromRGB(20, 31, 40),
		CardHeader = Color3.fromRGB(26, 40, 51),
		ControlBg = Color3.fromRGB(34, 51, 65),
		TabActive = Color3.fromRGB(43, 64, 80),
		Accent = Color3.fromRGB(45, 212, 191),
		AccentSoft = Color3.fromRGB(56, 189, 248),
		Text = Color3.fromRGB(240, 249, 255),
		Muted = Color3.fromRGB(138, 163, 178),
		Border = Color3.fromRGB(45, 65, 80),
		ToggleOn = Color3.fromRGB(45, 212, 191),
		ToggleOff = Color3.fromRGB(52, 70, 84),
	},
	Blood = {
		SidebarBg = Color3.fromRGB(38, 22, 26),
		TopBarBg = Color3.fromRGB(30, 17, 20),
		CanvasBg = Color3.fromRGB(22, 13, 15),
		CardBg = Color3.fromRGB(33, 20, 23),
		CardHeader = Color3.fromRGB(43, 26, 30),
		ControlBg = Color3.fromRGB(56, 34, 39),
		TabActive = Color3.fromRGB(72, 43, 50),
		Accent = Color3.fromRGB(239, 68, 68),
		AccentSoft = Color3.fromRGB(244, 63, 94),
		Text = Color3.fromRGB(255, 244, 245),
		Muted = Color3.fromRGB(178, 146, 152),
		Border = Color3.fromRGB(74, 45, 52),
		ToggleOn = Color3.fromRGB(239, 68, 68),
		ToggleOff = Color3.fromRGB(74, 50, 55),
	},
}

local function resolveTheme(rawTheme)
	local base = DefaultTheme
	if type(rawTheme) == "string" and ThemePresets[rawTheme] then
		base = ThemePresets[rawTheme]
	elseif type(rawTheme) == "table" then
		base = rawTheme
	end

	local out = {}
	for k, v in pairs(DefaultTheme) do
		out[k] = (type(base) == "table" and base[k] ~= nil) and base[k] or v
	end
	return out
end

local function getParentGui()
	local testFolder = Instance.new("Folder")
	local canUseCore = pcall(function()
		testFolder.Parent = CoreGui
	end)
	testFolder:Destroy()
	if canUseCore then
		return CoreGui
	end
	return PlayerGui
end

local function getViewportSize()
	local cam = workspace.CurrentCamera
	if cam then
		return cam.ViewportSize
	end
	return Vector2.new(800, 600)
end

local function tween(obj, dur, props)
	local info = TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local anim = TweenService:Create(obj, info, props)
	anim:Play()
	return anim
end

local function addCorner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function clampPosition(posUDim, boxW, boxH, margin)
	local view = getViewportSize()
	local pad = margin or 6
	local x = posUDim.X.Scale * view.X + posUDim.X.Offset
	local y = posUDim.Y.Scale * view.Y + posUDim.Y.Offset
	local minX = pad
	local maxX = math.max(minX, view.X - boxW - pad)
	local minY = pad
	local maxY = math.max(minY, view.Y - boxH - pad)
	return UDim2.fromOffset(math.clamp(x, minX, maxX), math.clamp(y, minY, maxY))
end

local function canUseFileSystem()
	return (type(writefile) == "function") and (type(readfile) == "function") and (type(isfile) == "function")
end

local function ensureDir(folderPath)
	if not canUseFileSystem() then
		return
	end
	if type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder("CortexUI") then
				makefolder("CortexUI")
			end
			if not isfolder(folderPath) then
				makefolder(folderPath)
			end
		end)
	end
end

local function sanitizeName(name)
	local clean = string.gsub(tostring(name or "Default"), "[^%w_%-]", "_")
	if clean == "" then
		clean = "Default"
	end
	return clean
end

local function sanitizeKeyFile(name)
	return KEY_FOLDER .. "/" .. sanitizeName(name) .. ".txt"
end

local function sanitizeConfigFile(name)
	return CONFIG_FOLDER .. "/" .. sanitizeName(name) .. ".json"
end

local function saveSavedKey(fileName, keyStr)
	if not canUseFileSystem() then
		return
	end
	ensureDir(KEY_FOLDER)
	pcall(writefile, sanitizeKeyFile(fileName), tostring(keyStr or ""))
end

local function loadSavedKey(fileName)
	if not canUseFileSystem() then
		return nil
	end
	local path = sanitizeKeyFile(fileName)
	local ok, exists = pcall(isfile, path)
	if ok and exists then
		local rOk, content = pcall(readfile, path)
		if rOk and type(content) == "string" and content ~= "" then
			return content
		end
	end
	return nil
end

local function clearSavedKey(fileName)
	if not canUseFileSystem() then
		return
	end
	local path = sanitizeKeyFile(fileName)
	local ok, exists = pcall(isfile, path)
	if ok and exists then
		if type(delfile) == "function" then
			pcall(delfile, path)
		else
			pcall(writefile, path, "")
		end
	end
end

local function createInputHub()
	local activeDrag = nil
	local activeDropdownClose = nil

	UserInputService.InputChanged:Connect(function(input)
		if not activeDrag then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			activeDrag.OnMove(input.Position)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if activeDrag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			activeDrag = nil
		end
	end)

	return {
		BindDrag = function(handle, onStart, onMove)
			handle.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					local startData = onStart and onStart(input.Position) or nil
					activeDrag = {
						OnMove = function(pos)
							onMove(pos, startData)
						end,
					}
				end
			end)
		end,
		SetOpenDropdown = function(closeFn)
			if activeDropdownClose and activeDropdownClose ~= closeFn then
				pcall(activeDropdownClose)
			end
			activeDropdownClose = closeFn
		end,
		ClearDropdown = function(closeFn)
			if activeDropdownClose == closeFn then
				activeDropdownClose = nil
			end
		end,
	}
end

local function pushNotify(holder, Theme, titleStr, msgStr, duration)
	local dur = tonumber(duration) or 2.8
	local msgText = tostring(msgStr or "")
	local extraHeight = math.clamp(math.floor(#msgText / 30) * 12, 0, 28)

	local toast = Instance.new("Frame")
	toast.Size = UDim2.new(1, 0, 0, 44 + extraHeight)
	toast.BackgroundColor3 = Theme.CardBg
	toast.ZIndex = 30
	toast.Parent = holder
	addCorner(toast, 6)
	addStroke(toast, Theme.Accent, 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -14, 0, 16)
	tLbl.Position = UDim2.new(0, 7, 0, 4)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = tostring(titleStr or "Notice")
	tLbl.TextColor3 = Theme.Text
	tLbl.TextSize = 11
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tLbl.ZIndex = 31
	tLbl.Parent = toast

	local mLbl = Instance.new("TextLabel")
	mLbl.Size = UDim2.new(1, -14, 1, -22)
	mLbl.Position = UDim2.new(0, 7, 0, 20)
	mLbl.BackgroundTransparency = 1
	mLbl.Text = msgText
	mLbl.TextColor3 = Theme.Muted
	mLbl.TextSize = 10
	mLbl.Font = Enum.Font.Gotham
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.TextYAlignment = Enum.TextYAlignment.Top
	mLbl.TextWrapped = true
	mLbl.ZIndex = 31
	mLbl.Parent = toast

	task.delay(dur, function()
		if toast and toast.Parent then
			toast:Destroy()
		end
	end)
end

local function serializeColor(c)
	return {
		r = math.floor((c.R * 255) + 0.5),
		g = math.floor((c.G * 255) + 0.5),
		b = math.floor((c.B * 255) + 0.5),
	}
end

local function deserializeColor(t)
	if type(t) ~= "table" then
		return nil
	end
	local r = tonumber(t.r) or 255
	local g = tonumber(t.g) or 255
	local b = tonumber(t.b) or 255
	return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local Theme = resolveTheme(opts.Theme)
	local brandTitle = opts.Title or "CORTEX"
	local subRank = opts.SubTitle or "LUAU UI"
	local desiredSize = opts.Size or UDim2.fromOffset(540, 340)
	local miniSize = UDim2.fromOffset(184, 34)
	local floatingEnabled = (opts.Floating == true)

	local old = getParentGui():FindFirstChild("CortexTwoColUI")
	if old then
		old:Destroy()
	end

	local hub = createInputHub()
	local flags = {}

	local gui = Instance.new("ScreenGui")
	gui.Name = "CortexTwoColUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = getParentGui()

	local reopenBtn = Instance.new("TextButton")
	reopenBtn.Name = "ReopenBtn"
	reopenBtn.Size = UDim2.fromOffset(96, 30)
	reopenBtn.Position = UDim2.new(0, 14, 0, 14)
	reopenBtn.BackgroundColor3 = Theme.TopBarBg
	reopenBtn.Text = brandTitle
	reopenBtn.TextColor3 = Theme.Text
	reopenBtn.TextSize = 12
	reopenBtn.Font = Enum.Font.GothamBlack
	reopenBtn.Visible = false
	reopenBtn.ZIndex = 20
	reopenBtn.Parent = gui
	addCorner(reopenBtn, 6)
	addStroke(reopenBtn, Theme.Accent, 1)

	local floatBtn = Instance.new("TextButton")
	floatBtn.Name = "FloatingToggleBtn"
	floatBtn.Size = UDim2.fromOffset(44, 44)
	floatBtn.Position = UDim2.new(0, 16, 0.5, -22)
	floatBtn.BackgroundColor3 = Theme.CardHeader
	floatBtn.Text = ""
	floatBtn.Visible = floatingEnabled
	floatBtn.ZIndex = 22
	floatBtn.Parent = gui
	addCorner(floatBtn, 9)
	addStroke(floatBtn, Theme.AccentSoft, 1.2)

	local floatIcon = Instance.new("ImageLabel")
	floatIcon.Size = UDim2.new(1, -10, 1, -10)
	floatIcon.Position = UDim2.new(0, 5, 0, 5)
	floatIcon.BackgroundTransparency = 1
	floatIcon.ScaleType = Enum.ScaleType.Fit
	floatIcon.Image = LOGO_ASSET_ID
	floatIcon.ZIndex = 23
	floatIcon.Parent = floatBtn

	local notifyHolder = Instance.new("Frame")
	notifyHolder.Name = "NotifyHolder"
	notifyHolder.Size = UDim2.new(0, 220, 1, -24)
	notifyHolder.Position = UDim2.new(1, -232, 0, 12)
	notifyHolder.BackgroundTransparency = 1
	notifyHolder.ZIndex = 28
	notifyHolder.Parent = gui

	local notifyLayout = Instance.new("UIListLayout")
	notifyLayout.Padding = UDim.new(0, 6)
	notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	notifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifyLayout.Parent = notifyHolder

	local vp = getViewportSize()
	local startW = math.min(desiredSize.X.Offset, math.max(vp.X - 24, 300))
	local startH = math.min(desiredSize.Y.Offset, math.max(vp.Y - 24, 220))
	local currentFullSize = UDim2.fromOffset(startW, startH)
	local isMinimized = false

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.Size = currentFullSize
	main.Position = UDim2.new(0.5, -startW / 2, 0.5, -startH / 2)
	main.BackgroundColor3 = Theme.CanvasBg
	main.ClipsDescendants = true
	main.ZIndex = 2
	main.Parent = gui
	addCorner(main, 8)
	addStroke(main, Theme.Border, 1)

	local function clampMainPosition(posUDim)
		local activeSize = isMinimized and miniSize or currentFullSize
		return clampPosition(posUDim, activeSize.X.Offset, activeSize.Y.Offset, 6)
	end

	local topBarHeight = 34
	local sidebarWidth = (startW < 450) and 126 or 156

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, topBarHeight)
	topBar.BackgroundColor3 = Theme.TopBarBg
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 4
	topBar.Parent = main

	local function bindFrameDrag(handle)
		hub.BindDrag(handle, function(pos)
			return { startPos = pos, framePos = main.Position }
		end, function(pos, data)
			local delta = pos - data.startPos
			main.Position = clampMainPosition(UDim2.new(
				data.framePos.X.Scale,
				data.framePos.X.Offset + delta.X,
				data.framePos.Y.Scale,
				data.framePos.Y.Offset + delta.Y
			))
		end)
	end

	bindFrameDrag(topBar)

	local leftBrandBox = Instance.new("Frame")
	leftBrandBox.Size = UDim2.new(0, sidebarWidth, 1, 0)
	leftBrandBox.Position = UDim2.new(0, 0, 0, 0)
	leftBrandBox.BackgroundColor3 = Theme.SidebarBg
	leftBrandBox.BorderSizePixel = 0
	leftBrandBox.ZIndex = 5
	leftBrandBox.Parent = topBar

	bindFrameDrag(leftBrandBox)

	local leftTitle = Instance.new("TextLabel")
	leftTitle.Size = UDim2.new(1, -16, 1, 0)
	leftTitle.Position = UDim2.new(0, 12, 0, 0)
	leftTitle.BackgroundTransparency = 1
	leftTitle.Text = brandTitle
	leftTitle.TextColor3 = Theme.Text
	leftTitle.TextSize = 13
	leftTitle.Font = Enum.Font.GothamBlack
	leftTitle.TextXAlignment = Enum.TextXAlignment.Left
	leftTitle.TextTruncate = Enum.TextTruncate.AtEnd
	leftTitle.ZIndex = 6
	leftTitle.Parent = leftBrandBox

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseBtn"
	closeBtn.Size = UDim2.fromOffset(22, 22)
	closeBtn.Position = UDim2.new(1, -28, 0.5, -11)
	closeBtn.BackgroundColor3 = Theme.ControlBg
	closeBtn.Text = "×"
	closeBtn.TextColor3 = Theme.Text
	closeBtn.TextSize = 15
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.ZIndex = 7
	closeBtn.Parent = topBar
	addCorner(closeBtn, 5)

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeBtn"
	minBtn.Size = UDim2.fromOffset(22, 22)
	minBtn.Position = UDim2.new(1, -54, 0.5, -11)
	minBtn.BackgroundColor3 = Theme.ControlBg
	minBtn.Text = "-"
	minBtn.TextColor3 = Theme.Text
	minBtn.TextSize = 15
	minBtn.Font = Enum.Font.GothamBold
	minBtn.ZIndex = 7
	minBtn.Parent = topBar
	addCorner(minBtn, 5)

	local expandBtn = Instance.new("TextButton")
	expandBtn.Name = "ExpandBtn"
	expandBtn.Size = UDim2.fromOffset(22, 22)
	expandBtn.Position = UDim2.new(1, -54, 0.5, -11)
	expandBtn.BackgroundColor3 = Theme.Accent
	expandBtn.Text = "+"
	expandBtn.TextColor3 = Theme.Text
	expandBtn.TextSize = 14
	expandBtn.Font = Enum.Font.GothamBold
	expandBtn.Visible = false
	expandBtn.ZIndex = 7
	expandBtn.Parent = topBar
	addCorner(expandBtn, 5)

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, sidebarWidth, 1, -topBarHeight)
	sidebar.Position = UDim2.new(0, 0, 0, topBarHeight)
	sidebar.BackgroundColor3 = Theme.SidebarBg
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 2
	sidebar.Parent = main

	bindFrameDrag(sidebar)

	local topLogoBox = Instance.new("Frame")
	topLogoBox.Size = UDim2.new(1, 0, 0, 62)
	topLogoBox.BackgroundTransparency = 1
	topLogoBox.Parent = sidebar

	local logoImg = Instance.new("ImageLabel")
	logoImg.Size = UDim2.new(1, -14, 0, 52)
	logoImg.Position = UDim2.new(0, 7, 0.5, -26)
	logoImg.BackgroundTransparency = 1
	logoImg.ScaleType = Enum.ScaleType.Fit
	logoImg.Image = LOGO_ASSET_ID
	logoImg.Parent = topLogoBox

	local tabScroll = Instance.new("ScrollingFrame")
	tabScroll.Size = UDim2.new(1, 0, 1, -108)
	tabScroll.Position = UDim2.new(0, 0, 0, 62)
	tabScroll.BackgroundTransparency = 1
	tabScroll.ScrollBarThickness = 2
	tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabScroll.Parent = sidebar

	local tabListLayout = Instance.new("UIListLayout")
	tabListLayout.Padding = UDim.new(0, 4)
	tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabListLayout.Parent = tabScroll

	local tabPad = Instance.new("UIPadding")
	tabPad.PaddingLeft = UDim.new(0, 8)
	tabPad.PaddingRight = UDim.new(0, 8)
	tabPad.PaddingTop = UDim.new(0, 4)
	tabPad.Parent = tabScroll

	local userFooter = Instance.new("Frame")
	userFooter.Size = UDim2.new(1, 0, 0, 46)
	userFooter.Position = UDim2.new(0, 0, 1, -46)
	userFooter.BackgroundTransparency = 1
	userFooter.Parent = sidebar

	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Size = UDim2.fromOffset(30, 30)
	avatarImg.Position = UDim2.new(0, 10, 0.5, -15)
	avatarImg.BackgroundColor3 = Theme.ControlBg
	avatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
	avatarImg.Parent = userFooter
	addCorner(avatarImg, 15)

	local userNameLbl = Instance.new("TextLabel")
	userNameLbl.Size = UDim2.new(1, -48, 0, 16)
	userNameLbl.Position = UDim2.new(0, 46, 0, 7)
	userNameLbl.BackgroundTransparency = 1
	userNameLbl.Text = LocalPlayer.Name
	userNameLbl.TextColor3 = Theme.Text
	userNameLbl.TextSize = 11
	userNameLbl.Font = Enum.Font.GothamBold
	userNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	userNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userNameLbl.Parent = userFooter

	local userSubLbl = Instance.new("TextLabel")
	userSubLbl.Size = UDim2.new(1, -48, 0, 14)
	userSubLbl.Position = UDim2.new(0, 46, 0, 23)
	userSubLbl.BackgroundTransparency = 1
	userSubLbl.Text = subRank
	userSubLbl.TextColor3 = Theme.Muted
	userSubLbl.TextSize = 10
	userSubLbl.Font = Enum.Font.GothamBold
	userSubLbl.TextXAlignment = Enum.TextXAlignment.Left
	userSubLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userSubLbl.Parent = userFooter

	local contentArea = Instance.new("Frame")
	contentArea.Name = "ContentArea"
	contentArea.Size = UDim2.new(1, -sidebarWidth, 1, -topBarHeight)
	contentArea.Position = UDim2.new(0, sidebarWidth, 0, topBarHeight)
	contentArea.BackgroundColor3 = Theme.CanvasBg
	contentArea.ZIndex = 2
	contentArea.Parent = main

	local popupLayer = Instance.new("Frame")
	popupLayer.Name = "PopupLayer"
	popupLayer.Size = UDim2.fromScale(1, 1)
	popupLayer.BackgroundTransparency = 1
	popupLayer.ZIndex = 15
	popupLayer.Parent = gui

	local function syncCloseButtons()
		if floatingEnabled then
			reopenBtn.Visible = false
			floatBtn.Visible = true
		else
			floatBtn.Visible = false
			reopenBtn.Visible = not main.Visible
		end
	end

	local function toggleMainVisibility()
		hub.SetOpenDropdown(nil)
		main.Visible = not main.Visible
		if main.Visible then
			main.Position = clampMainPosition(main.Position)
		end
		syncCloseButtons()
	end

	local floatMoved = false
	hub.BindDrag(floatBtn, function(pos)
		floatMoved = false
		return { startPos = pos, btnPos = floatBtn.Position }
	end, function(pos, data)
		local delta = pos - data.startPos
		if delta.Magnitude > 5 then
			floatMoved = true
		end
		floatBtn.Position = clampPosition(UDim2.new(
			data.btnPos.X.Scale,
			data.btnPos.X.Offset + delta.X,
			data.btnPos.Y.Scale,
			data.btnPos.Y.Offset + delta.Y
		), 44, 44, 6)
	end)

	floatBtn.MouseButton1Click:Connect(function()
		if not floatMoved then
			toggleMainVisibility()
		end
	end)

	local function setMinimized(state)
		isMinimized = state
		hub.SetOpenDropdown(nil)
		sidebar.Visible = not state
		contentArea.Visible = not state
		leftBrandBox.Size = state and UDim2.new(1, -60, 1, 0) or UDim2.new(0, sidebarWidth, 1, 0)
		minBtn.Visible = not state
		expandBtn.Visible = state
		tween(main, 0.16, {
			Size = state and miniSize or currentFullSize,
			Position = clampMainPosition(main.Position),
		})
	end

	minBtn.MouseButton1Click:Connect(function()
		setMinimized(true)
	end)

	expandBtn.MouseButton1Click:Connect(function()
		setMinimized(false)
	end)

	closeBtn.MouseButton1Click:Connect(function()
		hub.SetOpenDropdown(nil)
		main.Visible = false
		syncCloseButtons()
	end)

	reopenBtn.MouseButton1Click:Connect(function()
		main.Visible = true
		main.Position = clampMainPosition(main.Position)
		syncCloseButtons()
	end)

	local window = {
		Tabs = {},
	}

	function window:SetFloating(enabled)
		floatingEnabled = (enabled == true)
		syncCloseButtons()
	end

	function window:ClearSavedKey(customFileName)
		clearSavedKey(customFileName or "CortexKey")
	end

	function window:Notify(titleStr, msgStr, duration)
		pushNotify(notifyHolder, Theme, titleStr, msgStr, duration)
	end

	function window:Destroy()
		gui:Destroy()
	end

	function window:SaveConfig(cfgName)
		if not canUseFileSystem() then
			pushNotify(notifyHolder, Theme, "Config", "Executor không hỗ trợ ghi file.", 2.5)
			return false
		end
		ensureDir(CONFIG_FOLDER)
		local payload = {}
		for flagKey, entry in pairs(flags) do
			if type(entry.Get) == "function" then
				local val = entry.Get()
				if typeof(val) == "Color3" then
					payload[flagKey] = { __type = "Color3", value = serializeColor(val) }
				else
					payload[flagKey] = val
				end
			end
		end
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
		if not ok then
			pushNotify(notifyHolder, Theme, "Config", "Lỗi mã hóa JSON cấu hình.", 2.5)
			return false
		end
		local wOk = pcall(writefile, sanitizeConfigFile(cfgName or brandTitle), encoded)
		if wOk then
			pushNotify(notifyHolder, Theme, "Config", "Đã lưu cấu hình: " .. sanitizeName(cfgName or brandTitle), 2.5)
			return true
		end
		return false
	end

	function window:LoadConfig(cfgName)
		if not canUseFileSystem() then
			pushNotify(notifyHolder, Theme, "Config", "Executor không hỗ trợ đọc file.", 2.5)
			return false
		end
		local path = sanitizeConfigFile(cfgName or brandTitle)
		local ok, exists = pcall(isfile, path)
		if not (ok and exists) then
			pushNotify(notifyHolder, Theme, "Config", "Chưa có file cấu hình nào để tải.", 2.5)
			return false
		end
		local rOk, raw = pcall(readfile, path)
		if not (rOk and type(raw) == "string" and raw ~= "") then
			return false
		end
		local dOk, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		if not (dOk and type(decoded) == "table") then
			return false
		end
		for flagKey, savedVal in pairs(decoded) do
			local entry = flags[flagKey]
			if entry and type(entry.Set) == "function" then
				if type(savedVal) == "table" and savedVal.__type == "Color3" then
					local col = deserializeColor(savedVal.value)
					if col then
						entry:Set(col)
					end
				else
					entry:Set(savedVal)
				end
			end
		end
		pushNotify(notifyHolder, Theme, "Config", "Đã áp dụng cấu hình: " .. sanitizeName(cfgName or brandTitle), 2.5)
		return true
	end

	function window:ClearConfig(cfgName)
		if not canUseFileSystem() then
			return false
		end
		local path = sanitizeConfigFile(cfgName or brandTitle)
		local ok, exists = pcall(isfile, path)
		if ok and exists then
			if type(delfile) == "function" then
				pcall(delfile, path)
			else
				pcall(writefile, path, "{}")
			end
			pushNotify(notifyHolder, Theme, "Config", "Đã xóa file cấu hình.", 2.5)
			return true
		end
		return false
	end

	function window:AddGroupLabel(text)
		local grp = Instance.new("TextLabel")
		grp.Size = UDim2.new(1, 0, 0, 20)
		grp.BackgroundTransparency = 1
		grp.Text = text
		grp.TextColor3 = Theme.Muted
		grp.TextSize = 11
		grp.Font = Enum.Font.GothamSemibold
		grp.TextXAlignment = Enum.TextXAlignment.Left
		grp.Parent = tabScroll
	end

	function window:CreateTab(tabName)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = Theme.SidebarBg
		btn.BackgroundTransparency = 1
		btn.Text = "   " .. tabName
		btn.TextColor3 = Theme.Muted
		btn.TextSize = 12
		btn.Font = Enum.Font.GothamSemibold
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.Parent = tabScroll
		addCorner(btn, 6)

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(0, 3, 0.55, 0)
		bar.Position = UDim2.new(0, 2, 0.225, 0)
		bar.BackgroundColor3 = Theme.AccentSoft
		bar.BorderSizePixel = 0
		bar.Visible = false
		bar.Parent = btn
		addCorner(bar, 2)

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.ScrollBarThickness = 3
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.None
		page.Visible = false
		page.Parent = contentArea

		page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			hub.SetOpenDropdown(nil)
		end)

		local singleColumn = (startW - sidebarWidth) < 330

		local colGrid = Instance.new("Frame")
		colGrid.Size = UDim2.new(1, -16, 0, 0)
		colGrid.Position = UDim2.new(0, 8, 0, 8)
		colGrid.BackgroundTransparency = 1
		colGrid.AutomaticSize = Enum.AutomaticSize.Y
		colGrid.Parent = page

		local leftCol = Instance.new("Frame")
		leftCol.Size = singleColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -5, 0, 0)
		leftCol.Position = UDim2.new(0, 0, 0, 0)
		leftCol.BackgroundTransparency = 1
		leftCol.AutomaticSize = Enum.AutomaticSize.Y
		leftCol.Parent = colGrid

		local leftLayout = Instance.new("UIListLayout")
		leftLayout.Padding = UDim.new(0, 8)
		leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
		leftLayout.Parent = leftCol

		local rightCol = Instance.new("Frame")
		rightCol.Size = singleColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -5, 0, 0)
		rightCol.Position = singleColumn and UDim2.new(0, 0, 0, 0) or UDim2.new(0.5, 5, 0, 0)
		rightCol.BackgroundTransparency = 1
		rightCol.AutomaticSize = Enum.AutomaticSize.Y
		rightCol.Parent = colGrid

		local rightLayout = Instance.new("UIListLayout")
		rightLayout.Padding = UDim.new(0, 8)
		rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rightLayout.Parent = rightCol

		if singleColumn then
			rightCol.Position = UDim2.new(0, 0, 0, leftLayout.AbsoluteContentSize.Y + 8)
			leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				rightCol.Position = UDim2.new(0, 0, 0, leftLayout.AbsoluteContentSize.Y + 8)
			end)
		end

		local function refreshCanvasSize()
			local maxColY = math.max(leftLayout.AbsoluteContentSize.Y, rightLayout.AbsoluteContentSize.Y)
			if singleColumn then
				maxColY = leftLayout.AbsoluteContentSize.Y + 8 + rightLayout.AbsoluteContentSize.Y
			end
			page.CanvasSize = UDim2.new(0, 0, 0, maxColY + 20)
		end

		leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshCanvasSize)
		rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshCanvasSize)

		local function selectTab()
			hub.SetOpenDropdown(nil)
			for _, t in ipairs(window.Tabs) do
				t.Page.Visible = false
				t.Btn.BackgroundTransparency = 1
				t.Btn.TextColor3 = Theme.Muted
				t.Bar.Visible = false
			end
			page.Visible = true
			btn.BackgroundColor3 = Theme.TabActive
			btn.BackgroundTransparency = 0
			btn.TextColor3 = Theme.Text
			bar.Visible = true
			task.defer(refreshCanvasSize)
		end

		btn.MouseButton1Click:Connect(selectTab)

		local tabObj = { Btn = btn, Page = page, Bar = bar }
		table.insert(window.Tabs, tabObj)
		if #window.Tabs == 1 then
			selectTab()
		end

		local tabApi = {}

		function tabApi:CreateSection(secName, side)
			local targetCol = (string.lower(tostring(side or "Left")) == "right") and rightCol or leftCol

			local secBox = Instance.new("Frame")
			secBox.Size = UDim2.new(1, 0, 0, 0)
			secBox.BackgroundColor3 = Theme.CardBg
			secBox.AutomaticSize = Enum.AutomaticSize.Y
			secBox.ClipsDescendants = true
			secBox.Parent = targetCol
			addCorner(secBox, 7)
			addStroke(secBox, Theme.Border, 1)

			local headBtn = Instance.new("TextButton")
			headBtn.Size = UDim2.new(1, 0, 0, 28)
			headBtn.BackgroundColor3 = Theme.CardHeader
			headBtn.Text = ""
			headBtn.Parent = secBox

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -34, 1, 0)
			titleLbl.Position = UDim2.new(0, 10, 0, 0)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Text = secName or "Section"
			titleLbl.TextColor3 = Theme.Muted
			titleLbl.TextSize = 11
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.Parent = headBtn

			local arrowLbl = Instance.new("TextLabel")
			arrowLbl.Size = UDim2.fromOffset(22, 28)
			arrowLbl.Position = UDim2.new(1, -24, 0, 0)
			arrowLbl.BackgroundTransparency = 1
			arrowLbl.Text = "v"
			arrowLbl.TextColor3 = Theme.Muted
			arrowLbl.TextSize = 11
			arrowLbl.Font = Enum.Font.GothamBold
			arrowLbl.Parent = headBtn

			local body = Instance.new("Frame")
			body.Size = UDim2.new(1, 0, 0, 0)
			body.Position = UDim2.new(0, 0, 0, 28)
			body.BackgroundTransparency = 1
			body.AutomaticSize = Enum.AutomaticSize.Y
			body.Parent = secBox

			local bodyLayout = Instance.new("UIListLayout")
			bodyLayout.Padding = UDim.new(0, 6)
			bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
			bodyLayout.Parent = body

			local bodyPad = Instance.new("UIPadding")
			bodyPad.PaddingTop = UDim.new(0, 6)
			bodyPad.PaddingBottom = UDim.new(0, 8)
			bodyPad.PaddingLeft = UDim.new(0, 8)
			bodyPad.PaddingRight = UDim.new(0, 8)
			bodyPad.Parent = body

			bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				task.defer(refreshCanvasSize)
			end)

			local expanded = true
			headBtn.MouseButton1Click:Connect(function()
				hub.SetOpenDropdown(nil)
				expanded = not expanded
				body.Visible = expanded
				arrowLbl.Text = expanded and "v" or ">"
				task.defer(refreshCanvasSize)
			end)

			local secApi = {}

			local function registerFlag(flagName, apiObj)
				if type(flagName) == "string" and flagName ~= "" then
					flags[flagName] = apiObj
				end
			end

			function secApi:AddToggle(opt)
				opt = opt or {}
				local labelText = opt.Name or "Toggle"
				local state = opt.Default == true
				local cb = opt.Callback or function(_) end

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 24)
				row.BackgroundTransparency = 1
				row.Parent = body

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -44, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = labelText
				lbl.TextColor3 = Theme.Text
				lbl.TextSize = 11
				lbl.Font = Enum.Font.GothamSemibold
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Parent = row

				local pill = Instance.new("TextButton")
				pill.Size = UDim2.fromOffset(34, 16)
				pill.Position = UDim2.new(1, -34, 0.5, -8)
				pill.BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff
				pill.Text = ""
				pill.Parent = row
				addCorner(pill, 8)

				local knob = Instance.new("Frame")
				knob.Size = UDim2.fromOffset(12, 12)
				knob.Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
				knob.BackgroundColor3 = Theme.Text
				knob.Parent = pill
				addCorner(knob, 6)

				local function applyState(v, fire)
					state = (v == true)
					tween(pill, 0.14, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff })
					tween(knob, 0.14, {
						Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
					})
					if fire then
						pcall(cb, state)
					end
				end

				pill.MouseButton1Click:Connect(function()
					applyState(not state, true)
				end)

				local api = {
					Set = function(_, v) applyState(v, true) end,
					Get = function() return state end,
				}
				registerFlag(opt.Flag, api)
				return api
			end

			function secApi:AddSlider(opt)
				opt = opt or {}
				local labelText = opt.Name or "Slider"
				local minV = opt.Min or 0
				local maxV = opt.Max or 100
				local val = math.clamp(opt.Default or minV, minV, maxV)
				local cb = opt.Callback or function(_) end

				local box = Instance.new("Frame")
				box.Size = UDim2.new(1, 0, 0, 34)
				box.BackgroundTransparency = 1
				box.Parent = body

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(0.7, 0, 0, 16)
				lbl.BackgroundTransparency = 1
				lbl.Text = labelText
				lbl.TextColor3 = Theme.Text
				lbl.TextSize = 11
				lbl.Font = Enum.Font.GothamSemibold
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Parent = box

				local numLbl = Instance.new("TextLabel")
				numLbl.Size = UDim2.new(0.3, 0, 0, 16)
				numLbl.Position = UDim2.new(0.7, 0, 0, 0)
				numLbl.BackgroundTransparency = 1
				numLbl.Text = tostring(val)
				numLbl.TextColor3 = Theme.Muted
				numLbl.TextSize = 11
				numLbl.Font = Enum.Font.GothamBold
				numLbl.TextXAlignment = Enum.TextXAlignment.Right
				numLbl.Parent = box

				local track = Instance.new("Frame")
				track.Size = UDim2.new(1, 0, 0, 6)
				track.Position = UDim2.new(0, 0, 0, 22)
				track.BackgroundColor3 = Theme.ControlBg
				track.Parent = box
				addCorner(track, 3)

				local initRatio = (maxV == minV) and 0 or ((val - minV) / (maxV - minV))
				local fill = Instance.new("Frame")
				fill.Size = UDim2.new(initRatio, 0, 1, 0)
				fill.BackgroundColor3 = Theme.Accent
				fill.Parent = track
				addCorner(fill, 3)

				local thumb = Instance.new("Frame")
				thumb.Size = UDim2.fromOffset(10, 10)
				thumb.Position = UDim2.new(initRatio, -5, 0.5, -5)
				thumb.BackgroundColor3 = Theme.Text
				thumb.Parent = track
				addCorner(thumb, 5)

				local function setValue(newVal, fire)
					val = math.clamp(math.floor((tonumber(newVal) or minV) + 0.5), minV, maxV)
					local norm = (maxV == minV) and 0 or ((val - minV) / (maxV - minV))
					fill.Size = UDim2.new(norm, 0, 1, 0)
					thumb.Position = UDim2.new(norm, -5, 0.5, -5)
					numLbl.Text = tostring(val)
					if fire then
						pcall(cb, val)
					end
				end

				local function setFromX(x)
					local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
					setValue(minV + (maxV - minV) * rel, true)
				end

				hub.BindDrag(track, function(pos)
					setFromX(pos.X)
				end, function(pos)
					setFromX(pos.X)
				end)

				local api = {
					Set = function(_, v) setValue(v, true) end,
					Get = function() return val end,
				}
				registerFlag(opt.Flag, api)
				return api
			end

			function secApi:AddDropdown(opt)
				opt = opt or {}
				local labelText = opt.Name or "Dropdown"
				local items = opt.Options or {}
				local chosen = opt.Default or items[1] or "None"
				local cb = opt.Callback or function(_) end

				local wrap = Instance.new("Frame")
				wrap.Size = UDim2.new(1, 0, 0, 42)
				wrap.BackgroundTransparency = 1
				wrap.Parent = body

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, 0, 0, 15)
				lbl.BackgroundTransparency = 1
				lbl.Text = labelText
				lbl.TextColor3 = Theme.Text
				lbl.TextSize = 11
				lbl.Font = Enum.Font.GothamSemibold
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Parent = wrap

				local selBtn = Instance.new("TextButton")
				selBtn.Size = UDim2.new(1, 0, 0, 24)
				selBtn.Position = UDim2.new(0, 0, 0, 17)
				selBtn.BackgroundColor3 = Theme.ControlBg
				selBtn.Text = "  " .. tostring(chosen) .. "   v"
				selBtn.TextColor3 = Theme.Text
				selBtn.TextSize = 11
				selBtn.Font = Enum.Font.GothamSemibold
				selBtn.TextXAlignment = Enum.TextXAlignment.Left
				selBtn.TextTruncate = Enum.TextTruncate.AtEnd
				selBtn.Parent = wrap
				addCorner(selBtn, 5)
				addStroke(selBtn, Theme.Border, 1)

				local popupScroll = Instance.new("ScrollingFrame")
				popupScroll.Size = UDim2.fromOffset(140, 118)
				popupScroll.BackgroundColor3 = Theme.CardHeader
				popupScroll.ScrollBarThickness = 2
				popupScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
				popupScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				popupScroll.Visible = false
				popupScroll.ZIndex = 16
				popupScroll.Parent = popupLayer
				addCorner(popupScroll, 5)
				addStroke(popupScroll, Theme.Accent, 1)

				local popLayout = Instance.new("UIListLayout")
				popLayout.Padding = UDim.new(0, 3)
				popLayout.Parent = popupScroll

				local popPad = Instance.new("UIPadding")
				popPad.PaddingTop = UDim.new(0, 3)
				popPad.PaddingBottom = UDim.new(0, 3)
				popPad.PaddingLeft = UDim.new(0, 3)
				popPad.PaddingRight = UDim.new(0, 3)
				popPad.Parent = popupScroll

				local open = false
				local function closeMenu()
					open = false
					popupScroll.Visible = false
					hub.ClearDropdown(closeMenu)
				end

				local function getPopupHeight()
					local itemCount = math.max(#items, 1)
					return math.min(itemCount * 23 + 6, 118)
				end

				local function openMenu()
					hub.SetOpenDropdown(closeMenu)
					open = true
					local absPos = selBtn.AbsolutePosition
					local absSize = selBtn.AbsoluteSize
					local view = getViewportSize()
					local menuW = math.max(absSize.X, 110)
					local popH = getPopupHeight()
					local posX = math.clamp(absPos.X, 6, math.max(6, view.X - menuW - 6))
					local posY = absPos.Y + absSize.Y + 3
					if posY + popH > view.Y - 6 then
						posY = math.max(6, absPos.Y - popH - 3)
					end
					popupScroll.Size = UDim2.fromOffset(menuW, popH)
					popupScroll.Position = UDim2.fromOffset(posX, posY)
					popupScroll.Visible = true
				end

				local function setChoice(newVal, fire)
					chosen = newVal
					selBtn.Text = "  " .. tostring(chosen) .. "   v"
					if fire then
						pcall(cb, chosen)
					end
				end

				local function rebuildOptions(newList)
					items = newList or {}
					for _, child in ipairs(popupScroll:GetChildren()) do
						if child:IsA("TextButton") then
							child:Destroy()
						end
					end
					for _, item in ipairs(items) do
						local optBtn = Instance.new("TextButton")
						optBtn.Size = UDim2.new(1, 0, 0, 20)
						optBtn.BackgroundColor3 = Theme.ControlBg
						optBtn.Text = tostring(item)
						optBtn.TextColor3 = Theme.Text
						optBtn.TextSize = 10
						optBtn.Font = Enum.Font.Gotham
						optBtn.TextTruncate = Enum.TextTruncate.AtEnd
						optBtn.ZIndex = 17
						optBtn.Parent = popupScroll
						addCorner(optBtn, 4)

						optBtn.MouseButton1Click:Connect(function()
							setChoice(item, true)
							closeMenu()
						end)
					end
				end

				rebuildOptions(items)

				selBtn.MouseButton1Click:Connect(function()
					if open then
						closeMenu()
					else
						openMenu()
					end
				end)

				local api = {
					Set = function(_, v) setChoice(v, true) end,
					Get = function() return chosen end,
					Refresh = function(_, newList, newDefault)
						rebuildOptions(newList)
						if newDefault ~= nil then
							setChoice(newDefault, false)
						end
					end,
				}
				registerFlag(opt.Flag, api)
				return api
			end

			function secApi:AddInput(opt)
				opt = opt or {}
				local labelText = opt.Name or "Input"
				local placeholder = opt.Placeholder or "Enter value..."
				local currentText = tostring(opt.Default or "")
				local cb = opt.Callback or function(_) end

				local wrap = Instance.new("Frame")
				wrap.Size = UDim2.new(1, 0, 0, 42)
				wrap.BackgroundTransparency = 1
				wrap.Parent = body

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, 0, 0, 15)
				lbl.BackgroundTransparency = 1
				lbl.Text = labelText
				lbl.TextColor3 = Theme.Text
				lbl.TextSize = 11
				lbl.Font = Enum.Font.GothamSemibold
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Parent = wrap

				local box = Instance.new("TextBox")
				box.Size = UDim2.new(1, 0, 0, 24)
				box.Position = UDim2.new(0, 0, 0, 17)
				box.BackgroundColor3 = Theme.ControlBg
				box.Text = currentText
				box.PlaceholderText = tostring(placeholder)
				box.PlaceholderColor3 = Theme.Muted
				box.TextColor3 = Theme.Text
				box.TextSize = 11
				box.Font = Enum.Font.Gotham
				box.ClearTextOnFocus = false
				box.TextXAlignment = Enum.TextXAlignment.Left
				box.Parent = wrap
				addCorner(box, 5)
				addStroke(box, Theme.Border, 1)

				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 6)
				pad.PaddingRight = UDim.new(0, 6)
				pad.Parent = box

				local function setInput(v, fire)
					currentText = tostring(v or "")
					box.Text = currentText
					if fire then
						pcall(cb, currentText)
					end
				end

				box.FocusLost:Connect(function()
					setInput(box.Text, true)
				end)

				local api = {
					Set = function(_, v) setInput(v, true) end,
					Get = function() return currentText end,
				}
				registerFlag(opt.Flag, api)
				return api
			end

			function secApi:AddKeybind(opt)
				opt = opt or {}
				local labelText = opt.Name or "Keybind"
				local keyCodeName = tostring(opt.Default or "RightShift")
				local cb = opt.Callback or function(_) end

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 24)
				row.BackgroundTransparency = 1
				row.Parent = body

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -78, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = labelText
				lbl.TextColor3 = Theme.Text
				lbl.TextSize = 11
				lbl.Font = Enum.Font.GothamSemibold
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Parent = row

				local bindBtn = Instance.new("TextButton")
				bindBtn.Size = UDim2.fromOffset(72, 20)
				bindBtn.Position = UDim2.new(1, -72, 0.5, -10)
				bindBtn.BackgroundColor3 = Theme.ControlBg
				bindBtn.Text = keyCodeName
				bindBtn.TextColor3 = Theme.Text
				bindBtn.TextSize = 10
				bindBtn.Font = Enum.Font.GothamBold
				bindBtn.TextTruncate = Enum.TextTruncate.AtEnd
				bindBtn.Parent = row
				addCorner(bindBtn, 5)
				addStroke(bindBtn, Theme.Border, 1)

				local listening = false

				local function setKey(newName)
					keyCodeName = tostring(newName or "RightShift")
					bindBtn.Text = keyCodeName
				end

				bindBtn.MouseButton1Click:Connect(function()
					listening = true
					bindBtn.Text = "..."
				end)

				UserInputService.InputBegan:Connect(function(input, gameProcessed)
					if listening then
						if input.UserInputType == Enum.UserInputType.Keyboard then
							listening = false
							setKey(input.KeyCode.Name)
						end
						return
					end
					if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
						if input.KeyCode.Name == keyCodeName then
							pcall(cb, keyCodeName)
						end
					end
				end)

				local api = {
					Set = function(_, v) setKey(v) end,
					Get = function() return keyCodeName end,
				}
				registerFlag(opt.Flag, api)
				return api
			end

			function secApi:AddColorPicker(opt)
				opt = opt or {}
				local labelText = opt.Name or "Color"
				local currentColor = opt.Default or Theme.Accent
				local cb = opt.Callback or function(_) end

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 24)
				row.BackgroundTransparency = 1
				row.Parent = body

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -44, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = labelText
				lbl.TextColor3 = Theme.Text
				lbl.TextSize = 11
				lbl.Font = Enum.Font.GothamSemibold
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.Parent = row

				local swatchBtn = Instance.new("TextButton")
				swatchBtn.Size = UDim2.fromOffset(34, 18)
				swatchBtn.Position = UDim2.new(1, -34, 0.5, -9)
				swatchBtn.BackgroundColor3 = currentColor
				swatchBtn.Text = ""
				swatchBtn.Parent = row
				addCorner(swatchBtn, 5)
				addStroke(swatchBtn, Theme.Border, 1)

				local palette = {
					Color3.fromRGB(99, 102, 241),
					Color3.fromRGB(139, 92, 246),
					Color3.fromRGB(236, 72, 153),
					Color3.fromRGB(239, 68, 68),
					Color3.fromRGB(245, 158, 11),
					Color3.fromRGB(34, 197, 94),
					Color3.fromRGB(6, 182, 212),
					Color3.fromRGB(241, 244, 252),
				}

				local pickerPopup = Instance.new("Frame")
				pickerPopup.Size = UDim2.fromOffset(172, 64)
				pickerPopup.BackgroundColor3 = Theme.CardHeader
				pickerPopup.Visible = false
				pickerPopup.ZIndex = 18
				pickerPopup.Parent = popupLayer
				addCorner(pickerPopup, 6)
				addStroke(pickerPopup, Theme.Accent, 1)

				local grid = Instance.new("UIGridLayout")
				grid.CellSize = UDim2.fromOffset(34, 20)
				grid.CellPadding = UDim2.fromOffset(6, 6)
				grid.Parent = pickerPopup

				local pad = Instance.new("UIPadding")
				pad.PaddingTop = UDim.new(0, 7)
				pad.PaddingLeft = UDim.new(0, 8)
				pad.Parent = pickerPopup

				local open = false
				local function closePicker()
					open = false
					pickerPopup.Visible = false
					hub.ClearDropdown(closePicker)
				end

				local function applyColor(col, fire)
					currentColor = col
					swatchBtn.BackgroundColor3 = currentColor
					if fire then
						pcall(cb, currentColor)
					end
				end

				for _, col in ipairs(palette) do
					local cBtn = Instance.new("TextButton")
					cBtn.BackgroundColor3 = col
					cBtn.Text = ""
					cBtn.ZIndex = 19
					cBtn.Parent = pickerPopup
					addCorner(cBtn, 4)
					addStroke(cBtn, Theme.Border, 1)

					cBtn.MouseButton1Click:Connect(function()
						applyColor(col, true)
						closePicker()
					end)
				end

				swatchBtn.MouseButton1Click:Connect(function()
					if open then
						closePicker()
						return
					end
					hub.SetOpenDropdown(closePicker)
					open = true
					local absPos = swatchBtn.AbsolutePosition
					local absSize = swatchBtn.AbsoluteSize
					local view = getViewportSize()
					local posX = math.clamp(absPos.X + absSize.X - 172, 6, math.max(6, view.X - 178))
					local posY = absPos.Y + absSize.Y + 3
					if posY + 64 > view.Y - 6 then
						posY = math.max(6, absPos.Y - 67)
					end
					pickerPopup.Position = UDim2.fromOffset(posX, posY)
					pickerPopup.Visible = true
				end)

				local api = {
					Set = function(_, c) applyColor(c, true) end,
					Get = function() return currentColor end,
				}
				registerFlag(opt.Flag, api)
				return api
			end

			function secApi:AddButton(opt)
				opt = opt or {}
				local text = opt.Name or "Button"
				local cb = opt.Callback or function() end

				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 26)
				b.BackgroundColor3 = Theme.Accent
				b.Text = text
				b.TextColor3 = Theme.Text
				b.TextSize = 11
				b.Font = Enum.Font.GothamBold
				b.TextTruncate = Enum.TextTruncate.AtEnd
				b.Parent = body
				addCorner(b, 5)

				b.MouseButton1Click:Connect(function()
					pcall(cb)
				end)
			end

			function secApi:AddParagraph(titleStr, bodyStr)
				local pFrame = Instance.new("Frame")
				pFrame.Size = UDim2.new(1, 0, 0, 0)
				pFrame.BackgroundTransparency = 1
				pFrame.AutomaticSize = Enum.AutomaticSize.Y
				pFrame.Parent = body

				local lay = Instance.new("UIListLayout")
				lay.Padding = UDim.new(0, 2)
				lay.Parent = pFrame

				local tLbl = Instance.new("TextLabel")
				tLbl.Size = UDim2.new(1, 0, 0, 15)
				tLbl.BackgroundTransparency = 1
				tLbl.Text = titleStr or "Paragraph"
				tLbl.TextColor3 = Theme.Text
				tLbl.TextSize = 11
				tLbl.Font = Enum.Font.GothamBold
				tLbl.TextXAlignment = Enum.TextXAlignment.Left
				tLbl.TextTruncate = Enum.TextTruncate.AtEnd
				tLbl.Parent = pFrame

				local bLbl = Instance.new("TextLabel")
				bLbl.Size = UDim2.new(1, 0, 0, 0)
				bLbl.BackgroundTransparency = 1
				bLbl.Text = bodyStr or ""
				bLbl.TextColor3 = Theme.Muted
				bLbl.TextSize = 10
				bLbl.Font = Enum.Font.Gotham
				bLbl.TextXAlignment = Enum.TextXAlignment.Left
				bLbl.TextWrapped = true
				bLbl.AutomaticSize = Enum.AutomaticSize.Y
				bLbl.Parent = pFrame
			end

			return secApi
		end

		return tabApi
	end

	return window
end

local function trimStr(s)
	return string.match(tostring(s or ""), "^%s*(.-)%s*$") or ""
end

local function fetchRemoteKeys(keyUrl)
	if type(keyUrl) ~= "string" or keyUrl == "" then
		return {}
	end
	local ok, body = pcall(game.HttpGet, game, keyUrl)
	if not ok or type(body) ~= "string" or body == "" then
		return {}
	end
	local list = {}
	for line in string.gmatch(body, "[^\r\n]+") do
		local cleaned = trimStr(line)
		if cleaned ~= "" then
			table.insert(list, cleaned)
		end
	end
	return list
end

function Library:CreateKeySystem(opts)
	opts = opts or {}
	local Theme = resolveTheme(opts.Theme)
	local titleText = opts.Title or "CORTEX KEY"
	local noteText = opts.Note or opts.Description or "Nhập key để mở giao diện."
	local keyLink = opts.KeyLink or ""
	local grabFromSite = (opts.GrabKeyFromSite == true)
	local keyUrl = opts.KeyUrl or ""
	local saveKey = (opts.SaveKey == true)
	local fileName = opts.FileName or "CortexKey"
	local staticKeys = opts.Keys or opts.Key or {}
	if type(staticKeys) == "string" then
		staticKeys = { staticKeys }
	end
	local customValidator = opts.Validate
	local onSuccess = opts.OnSuccess or function(_) end

	local function checkKeyDetail(raw)
		local val = trimStr(raw)
		if val == "" then
			return false, "Vui lòng nhập key trước khi xác nhận."
		end
		if type(customValidator) == "function" then
			local ok, valid, reason = pcall(customValidator, val)
			if not ok then
				return false, "Lỗi khi kiểm tra key."
			end
			if valid == true then
				return true, ""
			end
			return false, tostring(reason or "Key không hợp lệ.")
		end
		local allowed = staticKeys
		if grabFromSite and keyUrl ~= "" then
			local remoteList = fetchRemoteKeys(keyUrl)
			if #remoteList > 0 then
				allowed = remoteList
			end
		end
		for _, k in ipairs(allowed) do
			if trimStr(k) == val then
				return true, ""
			end
		end
		return false, "Key sai hoặc đã hết hạn."
	end

	if saveKey then
		local cached = loadSavedKey(fileName)
		if cached then
			local ok = checkKeyDetail(cached)
			if ok then
				task.defer(function()
					pcall(onSuccess, cached)
				end)
				return
			end
			clearSavedKey(fileName)
		end
	end

	local old = getParentGui():FindFirstChild("CortexKeyGui")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CortexKeyGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = getParentGui()

	local notifyHolder = Instance.new("Frame")
	notifyHolder.Name = "KeyNotifyHolder"
	notifyHolder.Size = UDim2.new(0, 220, 1, -24)
	notifyHolder.Position = UDim2.new(1, -232, 0, 12)
	notifyHolder.BackgroundTransparency = 1
	notifyHolder.ZIndex = 30
	notifyHolder.Parent = gui

	local notifyLayout = Instance.new("UIListLayout")
	notifyLayout.Padding = UDim.new(0, 6)
	notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	notifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifyLayout.Parent = notifyHolder

	local card = Instance.new("Frame")
	card.Size = UDim2.fromOffset(310, 192)
	card.Position = UDim2.new(0.5, -155, 0.5, -96)
	card.BackgroundColor3 = Theme.CanvasBg
	card.ZIndex = 10
	card.Parent = gui
	addCorner(card, 8)
	addStroke(card, Theme.Accent, 1)

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 32)
	header.BackgroundColor3 = Theme.TopBarBg
	header.BorderSizePixel = 0
	header.ZIndex = 11
	header.Parent = card
	addCorner(header, 8)

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.new(1, -40, 1, 0)
	hTitle.Position = UDim2.new(0, 12, 0, 0)
	hTitle.BackgroundTransparency = 1
	hTitle.Text = titleText
	hTitle.TextColor3 = Theme.Text
	hTitle.TextSize = 12
	hTitle.Font = Enum.Font.GothamBlack
	hTitle.TextXAlignment = Enum.TextXAlignment.Left
	hTitle.ZIndex = 12
	hTitle.Parent = header

	local xBtn = Instance.new("TextButton")
	xBtn.Size = UDim2.fromOffset(22, 22)
	xBtn.Position = UDim2.new(1, -28, 0.5, -11)
	xBtn.BackgroundColor3 = Theme.ControlBg
	xBtn.Text = "×"
	xBtn.TextColor3 = Theme.Text
	xBtn.TextSize = 14
	xBtn.Font = Enum.Font.GothamBold
	xBtn.ZIndex = 12
	xBtn.Parent = header
	addCorner(xBtn, 5)

	xBtn.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(1, -24, 0, 32)
	dLbl.Position = UDim2.new(0, 12, 0, 38)
	dLbl.BackgroundTransparency = 1
	dLbl.Text = noteText
	dLbl.TextColor3 = Theme.Muted
	dLbl.TextSize = 10
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.TextWrapped = true
	dLbl.ZIndex = 11
	dLbl.Parent = card

	local keyBox = Instance.new("TextBox")
	keyBox.Size = UDim2.new(1, -24, 0, 30)
	keyBox.Position = UDim2.new(0, 12, 0, 76)
	keyBox.BackgroundColor3 = Theme.ControlBg
	keyBox.Text = ""
	keyBox.PlaceholderText = "Enter Key..."
	keyBox.PlaceholderColor3 = Theme.Muted
	keyBox.TextColor3 = Theme.Text
	keyBox.TextSize = 11
	keyBox.Font = Enum.Font.GothamSemibold
	keyBox.ClearTextOnFocus = false
	keyBox.ZIndex = 11
	keyBox.Parent = card
	addCorner(keyBox, 5)
	addStroke(keyBox, Theme.Border, 1)

	local submitBtn = Instance.new("TextButton")
	submitBtn.Size = UDim2.new(0.5, -16, 0, 30)
	submitBtn.Position = UDim2.new(0, 12, 0, 116)
	submitBtn.BackgroundColor3 = Theme.Accent
	submitBtn.Text = "Submit Key"
	submitBtn.TextColor3 = Theme.Text
	submitBtn.TextSize = 11
	submitBtn.Font = Enum.Font.GothamBold
	submitBtn.ZIndex = 11
	submitBtn.Parent = card
	addCorner(submitBtn, 5)

	local getKeyBtn = Instance.new("TextButton")
	getKeyBtn.Size = UDim2.new(0.5, -16, 0, 30)
	getKeyBtn.Position = UDim2.new(0.5, 4, 0, 116)
	getKeyBtn.BackgroundColor3 = Theme.ControlBg
	getKeyBtn.Text = "Get Key"
	getKeyBtn.TextColor3 = Theme.Text
	getKeyBtn.TextSize = 11
	getKeyBtn.Font = Enum.Font.GothamBold
	getKeyBtn.ZIndex = 11
	getKeyBtn.Parent = card
	addCorner(getKeyBtn, 5)
	addStroke(getKeyBtn, Theme.Border, 1)

	local clearBtn = Instance.new("TextButton")
	clearBtn.Size = UDim2.new(1, -24, 0, 22)
	clearBtn.Position = UDim2.new(0, 12, 0, 154)
	clearBtn.BackgroundColor3 = Theme.CardHeader
	clearBtn.Text = "Clear Saved Key"
	clearBtn.TextColor3 = Theme.Muted
	clearBtn.TextSize = 10
	clearBtn.Font = Enum.Font.GothamSemibold
	clearBtn.ZIndex = 11
	clearBtn.Parent = card
	addCorner(clearBtn, 5)

	clearBtn.MouseButton1Click:Connect(function()
		clearSavedKey(fileName)
		keyBox.Text = ""
		pushNotify(notifyHolder, Theme, "Key Cache", "Đã xóa key đã lưu trên máy.", 2.5)
	end)

	getKeyBtn.MouseButton1Click:Connect(function()
		if keyLink == "" then
			pushNotify(notifyHolder, Theme, "Get Key", "Chưa cấu hình KeyLink.", 2.5)
			return
		end
		if type(setclipboard) == "function" then
			pcall(setclipboard, keyLink)
			pushNotify(notifyHolder, Theme, "Get Key", "Đã copy link lấy key vào clipboard.", 3)
		else
			pushNotify(notifyHolder, Theme, "Get Key Link", keyLink, 4)
		end
	end)

	submitBtn.MouseButton1Click:Connect(function()
		local entered = trimStr(keyBox.Text)
		local valid, errMsg = checkKeyDetail(entered)
		if valid then
			if saveKey then
				saveSavedKey(fileName, entered)
			end
			gui:Destroy()
			pcall(onSuccess, entered)
		else
			pushNotify(notifyHolder, Theme, "Key Invalid", errMsg or "Key không hợp lệ.", 3)
		end
	end)
end

return Library
