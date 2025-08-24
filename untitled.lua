local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera or workspace:WaitForChild("Camera")

-- ===== Utils =====
local function tween(o, info, props) TweenService:Create(o, info, props):Play() end
local function quadOut(t) return TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) end
local function quartOut(t) return TweenInfo.new(t, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
local function backOut(t) return TweenInfo.new(t, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end

local function addRipple(btn)
	-- Ripple "ink" effect saat klik
	btn.AutoButtonColor = false
	btn.MouseButton1Down:Connect(function(x,y)
		local absPos = btn.AbsolutePosition
		local absSize = btn.AbsoluteSize
		local r = Instance.new("Frame")
		r.Name = "Ripple"
		r.ZIndex = (btn.ZIndex or 1) + 1
		r.BackgroundTransparency = 0.6
		r.BackgroundColor3 = Color3.fromRGB(255,255,255)
		r.Size = UDim2.fromOffset(0,0)
		r.Position = UDim2.fromOffset(x-absPos.X, y-absPos.Y)
		r.AnchorPoint = Vector2.new(0.5,0.5)
		local c = Instance.new("UICorner", r) c.CornerRadius = UDim.new(1,0)
		r.Parent = btn

		local maxD = math.max(absSize.X, absSize.Y) * 1.3
		tween(r, quadOut(0.4), {Size = UDim2.fromOffset(maxD, maxD), BackgroundTransparency = 1})
		task.delay(0.45, function() r:Destroy() end)
	end)
end

local function mk(text, props, parent, class)
	local inst = Instance.new(class or "Frame")
	for k,v in pairs(props or {}) do inst[k] = v end
	if text ~= nil and inst:IsA("TextLabel") or inst:IsA("TextButton") then inst.Text = text end
	inst.Parent = parent
	return inst
end

-- ===== Theme System =====
local theme = {
	mode = "dark",
	dark = {
		bg = Color3.fromRGB(20,20,24),
		card = Color3.fromRGB(28,28,34),
		surface = Color3.fromRGB(36,36,44),
		stroke = Color3.fromRGB(70,70,85),
		text = Color3.fromRGB(240,240,255),
		muted = Color3.fromRGB(180,185,200),
		primary = Color3.fromRGB(88,130,255),
	},
	light = {
		bg = Color3.fromRGB(240,242,247),
		card = Color3.fromRGB(255,255,255),
		surface = Color3.fromRGB(248,249,252),
		stroke = Color3.fromRGB(210,215,225),
		text = Color3.fromRGB(28,28,32),
		muted = Color3.fromRGB(90,95,110),
		primary = Color3.fromRGB(60,120,255),
	}
}
local function current()
	return theme[theme.mode]
end

-- ===== ScreenGui + Blur + Responsive Scale =====
local gui = Instance.new("ScreenGui")
gui.Name = "UltraModernUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local uiScale = Instance.new("UIScale", gui)
local function updateScale()
	local vp = camera.ViewportSize
	local s = math.clamp(vp.X/1280, 0.75, 1.15)
	uiScale.Scale = s
end
updateScale()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

local blur = Instance.new("BlurEffect")
blur.Size = 0
blur.Enabled = true
blur.Parent = Lighting
tween(blur, quadOut(0.35), {Size = 8})

-- ===== Main Container (glass card) =====
local container = Instance.new("Frame")
container.Name = "Container"
container.Size = UDim2.fromOffset(860, 520)
container.AnchorPoint = Vector2.new(0.5,0.5)
container.Position = UDim2.fromScale(0.5, 0.5)
container.BackgroundColor3 = current().card
container.BackgroundTransparency = 0.06
container.BorderSizePixel = 0
container.ClipsDescendants = true
container.Active = true
container.Parent = gui

local cornerMain = Instance.new("UICorner", container)
cornerMain.CornerRadius = UDim.new(0, 24)

local stroke = Instance.new("UIStroke", container)
stroke.Color = current().stroke
stroke.Thickness = 1.6
stroke.Transparency = 0.25
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Soft shadow (Nine-slice image)
local shadow = Instance.new("ImageLabel")
shadow.Name = "Shadow"
shadow.ZIndex = 0
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://1316045217"
shadow.ImageTransparency = 0.4
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(10,10,118,118)
shadow.Size = UDim2.new(1, 60, 1, 60)
shadow.Position = UDim2.new(0, -30, 0, -30)
shadow.Parent = container

-- ===== Header (draggable) =====
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 64)
header.BackgroundColor3 = current().surface
header.BorderSizePixel = 0
header.Parent = container
local headerCorner = Instance.new("UICorner", header) headerCorner.CornerRadius = UDim.new(0,24)

-- Gradient aksen di header
local grad = Instance.new("UIGradient", header)
grad.Rotation = 45
grad.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(80,130,255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(140,90,255)),
}
grad.Transparency = NumberSequence.new{
	NumberSequenceKeypoint.new(0, 0.15),
	NumberSequenceKeypoint.new(1, 0.15),
}

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -180, 1, 0)
title.Position = UDim2.new(0, 20, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextSize = 22
title.Text = "⚡ Ultra Modern UI"
title.TextColor3 = current().text
title.Parent = header

-- Header controls (Theme / Bell / Minimize)
local btnHolder = Instance.new("Frame")
btnHolder.BackgroundTransparency = 1
btnHolder.Size = UDim2.fromOffset(160, 40)
btnHolder.AnchorPoint = Vector2.new(1,0.5)
btnHolder.Position = UDim2.new(1, -16, 0.5, 0)
btnHolder.Parent = header
local listHeader = Instance.new("UIListLayout", btnHolder)
listHeader.FillDirection = Enum.FillDirection.Horizontal
listHeader.Padding = UDim.new(0,10)
listHeader.HorizontalAlignment = Enum.HorizontalAlignment.Right
listHeader.VerticalAlignment = Enum.VerticalAlignment.Center

local function makeHeaderButton(txt)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(40,40)
	b.BackgroundColor3 = current().primary
	b.Text = txt
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 20
	b.AutoButtonColor = false
	b.Parent = btnHolder
	local c = Instance.new("UICorner", b) c.CornerRadius = UDim.new(0,12)
	addRipple(b)
	b.MouseEnter:Connect(function() tween(b, quadOut(0.2), {BackgroundTransparency = 0.05}) end)
	b.MouseLeave:Connect(function() tween(b, quadOut(0.2), {BackgroundTransparency = 0}) end)
	return b
end

local themeBtn = makeHeaderButton("☀")
local bellBtn  = makeHeaderButton("🔔")
local minBtn   = makeHeaderButton("—")

-- Dragging via header
do
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = container.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			container.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

-- ===== Layout: Sidebar + Pages =====
local content = Instance.new("Frame")
content.Name = "Content"
content.BackgroundTransparency = 1
content.Size = UDim2.new(1, 0, 1, -64)
content.Position = UDim2.new(0, 0, 0, 64)
content.Parent = container

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 200, 1, 0)
sidebar.BackgroundColor3 = current().surface
sidebar.BorderSizePixel = 0
sidebar.Parent = content
local sideCorner = Instance.new("UICorner", sidebar) sideCorner.CornerRadius = UDim.new(0,20)

local sideList = Instance.new("UIListLayout", sidebar)
sideList.Padding = UDim.new(0,8)
sideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
sideList.VerticalAlignment = Enum.VerticalAlignment.Top

local function sideButton(txt)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -24, 0, 44)
	b.Position = UDim2.fromOffset(12, 0)
	b.BackgroundColor3 = current().card
	b.AutoButtonColor = false
	b.Font = Enum.Font.Gotham
	b.TextColor3 = current().text
	b.TextSize = 18
	b.Text = txt
	b.Parent = sidebar
	local c = Instance.new("UICorner", b) c.CornerRadius = UDim.new(0,12)
	local s = Instance.new("UIStroke", b) s.Color = current().stroke s.Thickness=1 s.Transparency=0.2
	addRipple(b)
	b.MouseEnter:Connect(function() tween(b, quadOut(0.2), {BackgroundColor3 = current().surface}) end)
	b.MouseLeave:Connect(function() tween(b, quadOut(0.2), {BackgroundColor3 = current().card}) end)
	return b
end

local btnDash = sideButton("🏠  Dashboard")
local btnProf = sideButton("👤  Profile")
local btnSett = sideButton("⚙️  Settings")

local pages = Instance.new("Frame")
pages.Name = "Pages"
pages.BackgroundTransparency = 1
pages.Size = UDim2.new(1, -200, 1, -16)
pages.Position = UDim2.new(0, 200, 0, 8)
pages.Parent = content

local pageLayout = Instance.new("UIPageLayout", pages)
pageLayout.EasingStyle = Enum.EasingStyle.Quart
pageLayout.EasingDirection = Enum.EasingDirection.Out
pageLayout.TweenTime = 0.45
pageLayout.Padding = UDim.new(0, 6)
pageLayout.FillDirection = Enum.FillDirection.Horizontal
pageLayout.AnimationDirection = Enum.AnimationDirection.Left

local function makePage(name)
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = UDim2.fromScale(1,1)
	f.BackgroundColor3 = current().card
	f.BackgroundTransparency = 0.02
	f.Parent = pages
	local c = Instance.new("UICorner", f) c.CornerRadius = UDim.new(0,16)
	local s = Instance.new("UIStroke", f) s.Color = current().stroke s.Transparency=0.3
	return f
end

local pageDash = makePage("Dashboard")
local pageProf = makePage("Profile")
local pageSett = makePage("Settings")

-- ===== Dashboard Content =====
local grid = Instance.new("UIGridLayout", pageDash)
grid.CellPadding = UDim2.fromOffset(14,14)
grid.CellSize = UDim2.new(0.33, -16, 0, 120)
grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
grid.VerticalAlignment = Enum.VerticalAlignment.Top
grid.SortOrder = Enum.SortOrder.LayoutOrder

local function statCard(titleText, valueText, progress)
	local card = Instance.new("Frame")
	card.BackgroundColor3 = current().surface
	card.Size = UDim2.fromOffset(260,120)
	card.Parent = pageDash
	local c = Instance.new("UICorner", card) c.CornerRadius = UDim.new(0,12)
	local s = Instance.new("UIStroke", card) s.Color=current().stroke s.Transparency=0.35

	local t = mk(nil, {Name="Title", BackgroundTransparency=1, Size=UDim2.new(1,-16,0,28), Position=UDim2.new(0,8,0,8)}, card, "TextLabel")
	t.Font = Enum.Font.GothamSemibold; t.TextXAlignment = Enum.TextXAlignment.Left; t.TextColor3=current().muted; t.TextSize=16; t.Text=titleText

	local v = mk(nil, {Name="Value", BackgroundTransparency=1, Size=UDim2.new(1,-16,0,38), Position=UDim2.new(0,8,0,38)}, card, "TextLabel")
	v.Font = Enum.Font.GothamBold; v.TextXAlignment = Enum.TextXAlignment.Left; v.TextColor3=current().text; v.TextSize=26; v.Text=valueText

	local bar = mk(nil, {BackgroundColor3=Color3.fromRGB(80,85,100), Size=UDim2.new(1,-16,0,8), Position=UDim2.new(0,8,1,-16)}, card, "Frame")
	local bc = Instance.new("UICorner", bar) bc.CornerRadius = UDim.new(0,4)

	local fill = mk(nil, {BackgroundColor3=current().primary, Size=UDim2.new(0,0,1,0)}, bar, "Frame")
	local fc = Instance.new("UICorner", fill) fc.CornerRadius = UDim.new(0,4)

	task.delay(0.15, function()
		tween(fill, quadOut(0.6), {Size = UDim2.new(math.clamp(progress,0,1), 0, 1, 0)})
	end)

	return card
end

statCard("Coins", "12,450", 0.72)
statCard("Level", "36", 0.36)
statCard("Quests", "8 / 10", 0.8)

-- Quick actions bar
do
	local qa = Instance.new("Frame")
	qa.Size = UDim2.new(1, -20, 0, 64)
	qa.Position = UDim2.new(0, 10, 0, 270)
	qa.BackgroundColor3 = current().surface
	qa.Parent = pageDash
	local c = Instance.new("UICorner", qa) c.CornerRadius = UDim.new(0,12)
	local s = Instance.new("UIStroke", qa) s.Color=current().stroke s.Transparency=0.35

	local layout = Instance.new("UIListLayout", qa)
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0,10)

	local function quickBtn(txt)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(160,40)
		b.BackgroundColor3 = current().card
		b.Text = txt
		b.TextColor3 = current().text
		b.TextSize = 18
		b.Font = Enum.Font.GothamSemibold
		b.AutoButtonColor = false
		b.Parent = qa
		local c2 = Instance.new("UICorner", b) c2.CornerRadius = UDim.new(0,10)
		local s2 = Instance.new("UIStroke", b) s2.Color=current().stroke s2.Transparency=0.35
		addRipple(b)
		b.MouseEnter:Connect(function() tween(b, quadOut(0.2), {BackgroundColor3 = current().surface}) end)
		b.MouseLeave:Connect(function() tween(b, quadOut(0.2), {BackgroundColor3 = current().card}) end)
		return b
	end

	local a1 = quickBtn("✨ Boost")
	local a2 = quickBtn("🎁 Claim")
	local a3 = quickBtn("🗺️ Teleport")

	a1.MouseButton1Click:Connect(function() SoundService:PlayLocalSound(Instance.new("Sound")) end)
	a2.MouseButton1Click:Connect(function() end)
	a3.MouseButton1Click:Connect(function() end)
end

-- ===== Profile Content =====
do
	local wrap = Instance.new("Frame", pageProf)
	wrap.BackgroundTransparency = 1
	wrap.Size = UDim2.fromScale(1,1)

local avatar = Instance.new("ImageLabel")
	avatar.BackgroundColor3 = current().surface
	avatar.Size = UDim2.fromOffset(120,120)
	avatar.Position = UDim2.new(0, 24, 0, 24)
	avatar.Parent = wrap
	local ac = Instance.new("UICorner", avatar) ac.CornerRadius = UDim.new(1,0)
	local ast = Instance.new("UIStroke", avatar) ast.Color=current().stroke ast.Transparency=0.3

	-- Load headshot
	task.spawn(function()
		local t, isReady = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size180x180)
		if isReady then avatar.Image = t avatar.BackgroundTransparency = 1 end
	end)

	local name = mk(nil, {BackgroundTransparency=1, Size=UDim2.new(1,-180,0,34), Position=UDim2.new(0, 160, 0, 28)}, wrap, "TextLabel")
	name.Font=Enum.Font.GothamBold; name.TextColor3=current().text; name.TextXAlignment=Enum.TextXAlignment.Left; name.TextSize=24
	name.Text = string.format("%s  (@%s)", player.DisplayName, player.Name)

	local uid = mk(nil, {BackgroundTransparency=1, Size=UDim2.new(1,-180,0,22), Position=UDim2.new(0,160,0,64)}, wrap, "TextLabel")
	uid.Font=Enum.Font.Gotham; uid.TextColor3=current().muted; uid.TextXAlignment=Enum.TextXAlignment.Left; uid.TextSize=16
	uid.Text = "UserId: "..player.UserId

	local badge = Instance.new("TextLabel", wrap)
	badge.BackgroundColor3 = current().surface
	badge.TextColor3 = current().text
	badge.Font = Enum.Font.GothamSemibold
	badge.TextSize = 16
	badge.Text = "✅ Verified (Demo)"
	badge.Position = UDim2.new(0,160,0,96)
	badge.Size = UDim2.fromOffset(150,28)
	local bc = Instance.new("UICorner", badge) bc.CornerRadius = UDim.new(0,8)
	local bs = Instance.new("UIStroke", badge) bs.Color=current().stroke bs.Transparency=0.35
end

-- ===== Settings Content (Theme + Volume Slider + Toggle) =====
local settPad = Instance.new("UIPadding", pageSett)
settPad.PaddingTop = UDim.new(0,16)
settPad.PaddingLeft = UDim.new(0,16)
settPad.PaddingRight = UDim.new(0,16)

local function settingRow(labelText)
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, 0, 0, 56)
	r.BackgroundColor3 = current().surface
	r.Parent = pageSett
	local c = Instance.new("UICorner", r) c.CornerRadius = UDim.new(0,12)
	local s = Instance.new("UIStroke", r) s.Color=current().stroke s.Transparency=0.35
	local l = Instance.new("TextLabel", r)
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(0.5, -10, 1, 0)
	l.Position = UDim2.new(0, 14, 0, 0)
	l.Font = Enum.Font.GothamSemibold
	l.TextColor3 = current().text
	l.TextSize = 18
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = labelText
	return r
end

local layoutSett = Instance.new("UIListLayout", pageSett)
layoutSett.Padding = UDim.new(0,10)

-- Theme Toggle
local rowTheme = settingRow("Theme")
local btnTheme = Instance.new("TextButton", rowTheme)
btnTheme.AutoButtonColor = false
btnTheme.Size = UDim2.fromOffset(120,36)
btnTheme.Position = UDim2.new(1, -140, 0.5, -18)
btnTheme.BackgroundColor3 = current().card
btnTheme.Text = "Dark"
btnTheme.TextColor3 = current().text
btnTheme.Font = Enum.Font.GothamSemibold
btnTheme.TextSize = 16
local bct = Instance.new("UICorner", btnTheme) bct.CornerRadius=UDim.new(0,10)
local bst = Instance.new("UIStroke", btnTheme) bst.Color=current().stroke bst.Transparency=0.35
addRipple(btnTheme)

-- Volume Slider
local rowVol = settingRow("Master Volume")
local slider = Instance.new("Frame", rowVol)
slider.Size = UDim2.new(0, 260, 0, 6)
slider.Position = UDim2.new(1, -300, 0.5, -3)
slider.BackgroundColor3 = Color3.fromRGB(95,100,115)
local sc = Instance.new("UICorner", slider) sc.CornerRadius = UDim.new(0,3)

local knob = Instance.new("Frame", slider)
knob.Size = UDim2.fromOffset(12,12)
knob.Position = UDim2.new(SoundService.Volume, -6, 0.5, -6)
knob.BackgroundColor3 = current().primary
local kc = Instance.new("UICorner", knob) kc.CornerRadius = UDim.new(1,0)

local fill = Instance.new("Frame", slider)
fill.BackgroundColor3 = current().primary
fill.Size = UDim2.new(SoundService.Volume, 0, 1, 0)

-- FX Toggle (mock)
local rowFX = settingRow("Special FX")
local fxToggle = Instance.new("TextButton", rowFX)
fxToggle.AutoButtonColor = false
fxToggle.Size = UDim2.fromOffset(80,36)
fxToggle.Position = UDim2.new(1, -120, 0.5, -18)
fxToggle.BackgroundColor3 = current().card
fxToggle.Text = "OFF"
fxToggle.TextColor3 = current().text
fxToggle.Font = Enum.Font.GothamSemibold
fxToggle.TextSize = 16
local fxc = Instance.new("UICorner", fxToggle) fxc.CornerRadius=UDim.new(0,10)
local fxs = Instance.new("UIStroke", fxToggle) fxs.Color=current().stroke fxs.Transparency=0.35
addRipple(fxToggle)

-- Slider logic
do
	local dragging = false
	local function setVolumeFromX(x)
		local rel = math.clamp((x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
		SoundService.Volume = rel
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, -6, 0.5, -6)
	end
	slider.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
			dragging = true; setVolumeFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
			setVolumeFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging = false end
	end)
end

fxToggle.MouseButton1Click:Connect(function()
	local isOn = (fxToggle.Text == "ON")
	fxToggle.Text = isOn and "OFF" or "ON"
	tween(fxToggle, quadOut(0.2), {BackgroundColor3 = isOn and current().card or current().primary})
end)

-- ===== Toast Notification =====
	btnTheme.Text = (theme.mode == "dark") and "Dark" or "Light"
	themeBtn.Text = (theme.mode == "dark") and "☀" or "🌙"
	applyTheme()
	toast("Theme switched to "..theme.mode)
end)
btnTheme.MouseButton1Click:Connect(function()
	themeBtn:Activate()
end)
applyTheme()

-- ===== Tab Switching =====
local function goTo(page)
	pageLayout:JumpTo(page)
end
btnDash.MouseButton1Click:Connect(function() goTo(pageDash) end)
btnProf.MouseButton1Click:Connect(function() goTo(pageProf) end)
btnSett.MouseButton1Click:Connect(function() goTo(pageSett) end)
goTo(pageDash)

-- ===== Minimize / Dock =====
local dock = Instance.new("TextButton")
dock.Name = "Dock"
dock.Text = "⚡"
dock.TextColor3 = Color3.new(1,1,1)
dock.Font = Enum.Font.GothamBold
dock.TextSize = 20
dock.Size = UDim2.fromOffset(48,48)
dock.AnchorPoint = Vector2.new(1,1)
dock.Position = UDim2.new(1, -20, 1, -20)
dock.BackgroundColor3 = current().primary
dock.Visible = false
dock.Parent = gui
local dc = Instance.new("UICorner", dock) dc.CornerRadius = UDim.new(1,0)
addRipple(dock)

minBtn.MouseButton1Click:Connect(function()
	tween(container, backOut(0.35), {Size = UDim2.fromOffset(0,0), BackgroundTransparency = 1})
	tween(blur, quadOut(0.25), {Size = 0})
	task.delay(0.2, function() container.Visible = false dock.Visible = true end)
end)
dock.MouseButton1Click:Connect(function()
	dock.Visible = false
	container.Visible = true
	container.Size = UDim2.fromOffset(720, 440)
	tween(container, backOut(0.35), {Size = UDim2.fromOffset(860,520), BackgroundTransparency = 0.06})
	tween(blur, quadOut(0.3), {Size = 8})
end)

-- ===== Entrance animation =====
container.Size = UDim2.fromOffset(720, 440)
container.BackgroundTransparency = 1
tween(container, backOut(0.45), {Size = UDim2.fromOffset(860, 520), BackgroundTransparency = 0.06})