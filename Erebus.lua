--[[
	EREBUS v1.0.0 - Premium Roblox GUI Library (FIXED)
	
	All-in-one bundled file with themes and components.
	
	GitHub: https://github.com/eyesaberyt/erebus
	License: MIT
]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Erebus = {}
Erebus.Version = "1.0.0"
Erebus.Windows = {}
Erebus.ScreenGui = nil

-- THEMES
Erebus.Themes = {}
Erebus.Themes.Dark = {
	Background = Color3.fromRGB(15, 10, 20),
	BackgroundSecondary = Color3.fromRGB(25, 15, 35),
	TitleBar = Color3.fromRGB(20, 10, 30),
	TextPrimary = Color3.fromRGB(240, 240, 250),
	TextSecondary = Color3.fromRGB(180, 180, 200),
	TextMuted = Color3.fromRGB(120, 120, 140),
	Accent = Color3.fromRGB(200, 30, 100),
	AccentSecondary = Color3.fromRGB(150, 50, 200),
	AccentTertiary = Color3.fromRGB(100, 200, 255),
	Button = Color3.fromRGB(40, 20, 60),
	ButtonHover = Color3.fromRGB(60, 30, 90),
	ButtonActive = Color3.fromRGB(80, 40, 120),
	Success = Color3.fromRGB(100, 200, 150),
	Warning = Color3.fromRGB(255, 180, 50),
	Error = Color3.fromRGB(220, 100, 100),
	Info = Color3.fromRGB(100, 180, 255),
}
Erebus.Themes.Void = {
	Background = Color3.fromRGB(5, 2, 10),
	BackgroundSecondary = Color3.fromRGB(15, 8, 20),
	TitleBar = Color3.fromRGB(10, 5, 15),
	TextPrimary = Color3.fromRGB(230, 230, 245),
	TextSecondary = Color3.fromRGB(170, 170, 190),
	TextMuted = Color3.fromRGB(110, 110, 130),
	Accent = Color3.fromRGB(220, 20, 120),
	AccentSecondary = Color3.fromRGB(180, 60, 220),
	AccentTertiary = Color3.fromRGB(80, 220, 255),
	Button = Color3.fromRGB(30, 10, 50),
	ButtonHover = Color3.fromRGB(50, 20, 80),
	ButtonActive = Color3.fromRGB(70, 30, 110),
	Success = Color3.fromRGB(80, 180, 130),
	Warning = Color3.fromRGB(255, 170, 40),
	Error = Color3.fromRGB(210, 90, 90),
	Info = Color3.fromRGB(80, 160, 240),
}
Erebus.Themes.Neon = {
	Background = Color3.fromRGB(20, 15, 40),
	BackgroundSecondary = Color3.fromRGB(30, 20, 50),
	TitleBar = Color3.fromRGB(25, 12, 45),
	TextPrimary = Color3.fromRGB(255, 255, 255),
	TextSecondary = Color3.fromRGB(200, 200, 220),
	TextMuted = Color3.fromRGB(130, 130, 150),
	Accent = Color3.fromRGB(255, 30, 150),
	AccentSecondary = Color3.fromRGB(200, 100, 255),
	AccentTertiary = Color3.fromRGB(0, 255, 200),
	Button = Color3.fromRGB(50, 30, 80),
	ButtonHover = Color3.fromRGB(70, 40, 110),
	ButtonActive = Color3.fromRGB(90, 50, 140),
	Success = Color3.fromRGB(50, 255, 150),
	Warning = Color3.fromRGB(255, 200, 0),
	Error = Color3.fromRGB(255, 80, 100),
	Info = Color3.fromRGB(100, 200, 255),
}

-- BUTTON COMPONENT
local Button = {}
function Button.new(parent, text, callback, theme)
	theme = theme or Erebus.Themes.Dark
	local button = {Text = text, Callback = callback or function() end, Enabled = true, Theme = theme}
	local mainFrame = Instance.new("TextButton")
	mainFrame.Name = "Button_" .. text:gsub(" ", "_")
	mainFrame.Size = UDim2.new(1, 0, 0, 40)
	mainFrame.BackgroundColor3 = theme.Button
	mainFrame.TextColor3 = theme.TextPrimary
	mainFrame.TextSize = 14
	mainFrame.Font = Enum.Font.GothamBold
	mainFrame.Text = text
	mainFrame.BorderSizePixel = 0
	mainFrame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = mainFrame
	local stroke = Instance.new("UIStroke")
	stroke.Color = theme.Accent
	stroke.Thickness = 1.5
	stroke.Transparency = 0.5
	stroke.Parent = mainFrame
	mainFrame.MouseButton1Click:Connect(function()
		if not button.Enabled then return end
		mainFrame.BackgroundColor3 = theme.ButtonActive
		task.wait(0.1)
		mainFrame.BackgroundColor3 = theme.Button
		button.Callback()
	end)
	mainFrame.MouseEnter:Connect(function()
		if not button.Enabled then return end
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(mainFrame, tweenInfo, {BackgroundColor3 = theme.ButtonHover})
		tween:Play()
	end)
	mainFrame.MouseLeave:Connect(function()
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(mainFrame, tweenInfo, {BackgroundColor3 = theme.Button})
		tween:Play()
	end)
	function button:SetText(newText) mainFrame.Text = newText self.Text = newText return self end
	function button:SetCallback(newCallback) self.Callback = newCallback return self end
	function button:SetEnabled(enabled) self.Enabled = enabled return self end
	function button:Destroy() mainFrame:Destroy() end
	button.Frame = mainFrame
	return button
end

-- TOGGLE COMPONENT
local Toggle = {}
function Toggle.new(parent, text, defaultState, callback, theme)
	theme = theme or Erebus.Themes.Dark
	local toggle = {State = defaultState or false, Text = text, Callback = callback or function() end, Theme = theme}
	local container = Instance.new("Frame")
	container.Name = "Toggle_" .. text:gsub(" ", "_")
	container.Size = UDim2.new(1, 0, 0, 50)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 0, 50)
	label.BackgroundTransparency = 1
	label.TextColor3 = theme.TextPrimary
	label.TextSize = 14
	label.Font = Enum.Font.Gotham
	label.Text = text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = container
	local toggleBg = Instance.new("Frame")
	toggleBg.Size = UDim2.new(0, 50, 0, 26)
	toggleBg.Position = UDim2.new(1, -55, 0.5, -13)
	toggleBg.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
	toggleBg.BorderSizePixel = 0
	toggleBg.Parent = container
	local bgCorner = Instance.new("UICorner")
	bgCorner.CornerRadius = UDim.new(0, 13)
	bgCorner.Parent = toggleBg
	local bgStroke = Instance.new("UIStroke")
	bgStroke.Color = theme.Accent
	bgStroke.Thickness = 1
	bgStroke.Transparency = 0.5
	bgStroke.Parent = toggleBg
	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(0, 22, 0, 22)
	thumb.Position = UDim2.new(0, 2, 0.5, -11)
	thumb.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
	thumb.BorderSizePixel = 0
	thumb.Parent = toggleBg
	local thumbCorner = Instance.new("UICorner")
	thumbCorner.CornerRadius = UDim.new(0, 11)
	thumbCorner.Parent = thumb
	local function updateState()
		if toggle.State then
			local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(thumb, tweenInfo, {Position = UDim2.new(0, 26, 0.5, -11)}):Play()
			TweenService:Create(toggleBg, tweenInfo, {BackgroundColor3 = theme.Success}):Play()
		else
			local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(thumb, tweenInfo, {Position = UDim2.new(0, 2, 0.5, -11)}):Play()
			TweenService:Create(toggleBg, tweenInfo, {BackgroundColor3 = Color3.fromRGB(40, 20, 60)}):Play()
		end
	end
	updateState()
	toggleBg.MouseButton1Click:Connect(function()
		toggle.State = not toggle.State
		updateState()
		toggle.Callback(toggle.State)
	end)
	function toggle:SetState(state) self.State = state updateState() return self end
	function toggle:GetState() return self.State end
	function toggle:Destroy() container:Destroy() end
	toggle.Frame = container
	return toggle
end

-- LABEL COMPONENT
local Label = {}
function Label.new(parent, text, labelType, theme)
	theme = theme or Erebus.Themes.Dark
	labelType = labelType or "normal"
	local label = {Text = text, Type = labelType, Theme = theme}
	local size, textSize, font, textColor = UDim2.new(1, 0, 0, 30), 14, Enum.Font.Gotham, theme.TextPrimary
	if labelType == "title" then
		size = UDim2.new(1, 0, 0, 35)
		textSize = 20
		font = Enum.Font.GothamBold
	elseif labelType == "subtitle" then
		size = UDim2.new(1, 0, 0, 28)
		textSize = 15
		font = Enum.Font.GothamSemibold
		textColor = theme.TextSecondary
	elseif labelType == "small" then
		size = UDim2.new(1, 0, 0, 20)
		textSize = 12
		textColor = theme.TextSecondary
	end
	local labelFrame = Instance.new("TextLabel")
	labelFrame.Size = size
	labelFrame.BackgroundTransparency = 1
	labelFrame.BorderSizePixel = 0
	labelFrame.TextColor3 = textColor
	labelFrame.TextSize = textSize
	labelFrame.Font = font
	labelFrame.Text = text
	labelFrame.TextWrapped = true
	labelFrame.TextXAlignment = Enum.TextXAlignment.Left
	labelFrame.TextYAlignment = Enum.TextYAlignment.Center
	labelFrame.Parent = parent
	function label:SetText(newText) labelFrame.Text = newText self.Text = newText return self end
	function label:Destroy() labelFrame:Destroy() end
	label.Frame = labelFrame
	return label
end

-- DIVIDER COMPONENT
local Divider = {}
function Divider.new(parent, text, theme)
	theme = theme or Erebus.Themes.Dark
	local divider = {Text = text, Theme = theme}
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, text and 35 or 15)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	if text then
		local lineLeft = Instance.new("Frame")
		lineLeft.Size = UDim2.new(0.35, -20, 0, 2)
		lineLeft.Position = UDim2.new(0, 0, 0.5, -1)
		lineLeft.BackgroundColor3 = Color3.new(1, 1, 1)
		lineLeft.BorderSizePixel = 0
		lineLeft.Parent = container
		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.new(0.3, 0, 1, 0)
		textLabel.Position = UDim2.new(0.35, 0, 0, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.TextColor3 = theme.TextSecondary
		textLabel.TextSize = 12
		textLabel.Font = Enum.Font.GothamSemibold
		textLabel.Text = text
		textLabel.Parent = container
		local lineRight = Instance.new("Frame")
		lineRight.Size = UDim2.new(0.35, -20, 0, 2)
		lineRight.Position = UDim2.new(0.65, 20, 0.5, -1)
		lineRight.BackgroundColor3 = Color3.new(1, 1, 1)
		lineRight.BorderSizePixel = 0
		lineRight.Parent = container
	else
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, 0, 0, 2)
		line.Position = UDim2.new(0, 0, 0.5, -1)
		line.BackgroundColor3 = theme.Accent
		line.BorderSizePixel = 0
		line.Parent = container
	end
	function divider:Destroy() container:Destroy() end
	divider.Frame = container
	return divider
end

-- SLIDER COMPONENT (SIMPLIFIED)
local Slider = {}
function Slider.new(parent, text, minValue, maxValue, defaultValue, step, callback, theme)
	theme = theme or Erebus.Themes.Dark
	local slider = {Value = defaultValue or minValue, MinValue = minValue, MaxValue = maxValue, Step = step or 1, Text = text, Callback = callback or function() end, Dragging = false, Theme = theme}
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 70)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	local labelContainer = Instance.new("Frame")
	labelContainer.Size = UDim2.new(1, 0, 0, 25)
	labelContainer.BackgroundTransparency = 1
	labelContainer.BorderSizePixel = 0
	labelContainer.Parent = container
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.5, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = theme.TextPrimary
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = labelContainer
	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0.5, 0, 1, 0)
	valueLabel.Position = UDim2.new(0.5, 0, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.TextColor3 = theme.Accent
	valueLabel.TextSize = 13
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.Text = tostring(math.floor(defaultValue))
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Parent = labelContainer
	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 6)
	track.Position = UDim2.new(0, 0, 0, 35)
	track.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
	track.BorderSizePixel = 0
	track.Parent = container
	local progress = Instance.new("Frame")
	progress.Size = UDim2.new(0, 0, 1, 0)
	progress.BackgroundColor3 = theme.Accent
	progress.BorderSizePixel = 0
	progress.Parent = track
	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(0, 16, 0, 16)
	thumb.Position = UDim2.new(0, 0, 0.5, -8)
	thumb.BackgroundColor3 = theme.Accent
	thumb.BorderSizePixel = 0
	thumb.Parent = track
	local thumbCorner = Instance.new("UICorner")
	thumbCorner.CornerRadius = UDim.new(0, 8)
	thumbCorner.Parent = thumb
	local function updateSlider()
		local percentage = (slider.Value - minValue) / (maxValue - minValue)
		TweenService:Create(progress, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(percentage, -8, 1, 0)}):Play()
		TweenService:Create(thumb, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(percentage, -8, 0.5, -8)}):Play()
		valueLabel.Text = tostring(math.floor(slider.Value))
	end
	updateSlider()
	track.MouseButton1Click:Connect(function()
		local relative = math.clamp(game:GetService("UserInputService"):GetMouseLocation().X - track.AbsolutePosition.X, 0, track.AbsoluteSize.X)
		slider.Value = minValue + (relative / track.AbsoluteSize.X) * (maxValue - minValue)
		slider.Value = math.round(slider.Value / step) * step
		slider.Value = math.clamp(slider.Value, minValue, maxValue)
		updateSlider()
		slider.Callback(slider.Value)
	end)
	function slider:SetValue(value) self.Value = math.clamp(value, minValue, maxValue) updateSlider() return self end
	function slider:GetValue() return self.Value end
	function slider:Destroy() container:Destroy() end
	slider.Frame = container
	return slider
end

-- NOTIFICATION COMPONENT
local Notification = {}
function Notification.new(parent, message, notificationType, duration, theme)
	theme = theme or Erebus.Themes.Dark
	notificationType = notificationType or "info"
	duration = duration or 4
	local notification = {Message = message, Type = notificationType, Duration = duration, Theme = theme}
	local notifTypes = {success = Color3.fromRGB(100, 200, 150), error = Color3.fromRGB(220, 100, 100), info = Color3.fromRGB(100, 180, 255), warning = Color3.fromRGB(255, 180, 50)}
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0.8, 0, 0, 60)
	container.Position = UDim2.new(0, 0, 0, -80)
	container.BackgroundColor3 = theme.Background
	container.BorderSizePixel = 0
	container.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = container
	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 4, 1, 0)
	accentBar.BackgroundColor3 = notifTypes[notificationType] or notifTypes.info
	accentBar.BorderSizePixel = 0
	accentBar.Parent = container
	local messageLabel = Instance.new("TextLabel")
	messageLabel.Size = UDim2.new(1, -30, 1, 0)
	messageLabel.Position = UDim2.new(0, 15, 0, 0)
	messageLabel.BackgroundTransparency = 1
	messageLabel.TextColor3 = theme.TextPrimary
	messageLabel.TextSize = 13
	messageLabel.Font = Enum.Font.Gotham
	messageLabel.Text = message
	messageLabel.TextWrapped = true
	messageLabel.TextXAlignment = Enum.TextXAlignment.Left
	messageLabel.TextYAlignment = Enum.TextYAlignment.Center
	messageLabel.Parent = container
	local slideInInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(container, slideInInfo, {Position = UDim2.new(0, 0, 0, 10)}):Play()
	if duration > 0 then
		task.wait(duration)
		local slideOutInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tween = TweenService:Create(container, slideOutInfo, {Position = UDim2.new(0, 0, 0, -80)})
		tween.Completed:Connect(function() container:Destroy() end)
		tween:Play()
	end
	function notification:SetMessage(newMessage) messageLabel.Text = newMessage self.Message = newMessage return self end
	notification.Frame = container
	return notification
end

-- INIT
function Erebus:Init()
	if self.ScreenGui then return self end
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ErebusGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local parent = game:GetService("Players"):FindFirstChild(game.Players.LocalPlayer.Name) and game.Players.LocalPlayer:WaitForChild("PlayerGui") or game.CoreGui
	if parent:FindFirstChild("ErebusGui") then parent:FindFirstChild("ErebusGui"):Destroy() end
	pcall(function() screenGui.Parent = parent end)
	if not screenGui.Parent then screenGui.Parent = game.CoreGui end
	self.ScreenGui = screenGui
	pcall(function() game:BindToClose(function() self:Cleanup() end) end)
	return self
end

-- CREATE WINDOW
function Erebus:CreateWindow(title, options)
	if not self.ScreenGui then self:Init() end
	options = options or {}
	local position = options.position or UDim2.new(0.5, -300, 0.5, -200)
	local size = options.size or UDim2.new(0, 600, 0, 400)
	local window = {Title = title, Position = position, Size = size, Dragging = false, DragStart = nil, Visible = true, Theme = self.Themes.Dark}
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "ErebusWindow_" .. title:gsub(" ", "_")
	mainFrame.Size = size
	mainFrame.Position = position
	mainFrame.BackgroundColor3 = window.Theme.Background
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = self.ScreenGui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = mainFrame
	local stroke = Instance.new("UIStroke")
	stroke.Color = window.Theme.Accent
	stroke.Thickness = 2
	stroke.Transparency = 0.5
	stroke.Parent = mainFrame
	local titleBar = Instance.new("Frame")
	titleBar.Size = UDim2.new(1, 0, 0, 40)
	titleBar.BackgroundColor3 = window.Theme.TitleBar
	titleBar.BorderSizePixel = 0
	titleBar.Parent = mainFrame
	local titleText = Instance.new("TextLabel")
	titleText.Size = UDim2.new(1, -50, 1, 0)
	titleText.Position = UDim2.new(0, 15, 0, 0)
	titleText.BackgroundTransparency = 1
	titleText.TextColor3 = window.Theme.TextPrimary
	titleText.TextSize = 16
	titleText.Font = Enum.Font.GothamBold
	titleText.TextXAlignment = Enum.TextXAlignment.Left
	titleText.Text = title
	titleText.Parent = titleBar
	local closeButton = Instance.new("TextButton")
	closeButton.Size = UDim2.new(0, 35, 0, 35)
	closeButton.Position = UDim2.new(1, -40, 0, 2)
	closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	closeButton.BackgroundTransparency = 0.7
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.TextSize = 18
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Text = "×"
	closeButton.BorderSizePixel = 0
	closeButton.Parent = titleBar
	local contentFrame = Instance.new("Frame")
	contentFrame.Size = UDim2.new(1, 0, 1, -40)
	contentFrame.Position = UDim2.new(0, 0, 0, 40)
	contentFrame.BackgroundTransparency = 1
	contentFrame.BorderSizePixel = 0
	contentFrame.ClipsDescendants = true
	contentFrame.Parent = mainFrame
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = contentFrame
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.Parent = contentFrame
	window.MainFrame = mainFrame
	window.TitleBar = titleBar
	window.ContentFrame = contentFrame
	local function startDrag(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then window.Dragging = true window.DragStart = input.Position window.FrameStartPosition = mainFrame.AbsolutePosition end end
	local function drag(input) if window.Dragging and window.DragStart then local delta = input.Position - window.DragStart local newPosition = window.FrameStartPosition + delta newPosition = Vector2.new(math.max(0, math.min(newPosition.X, self.ScreenGui.AbsoluteSize.X - mainFrame.AbsoluteSize.X)), math.max(0, math.min(newPosition.Y, self.ScreenGui.AbsoluteSize.Y - mainFrame.AbsoluteSize.Y))) mainFrame.Position = UDim2.new(0, newPosition.X, 0, newPosition.Y) end end
	local function stopDrag() window.Dragging = false window.DragStart = nil end
	titleBar.InputBegan:Connect(startDrag)
	titleBar.InputChanged:Connect(drag)
	titleBar.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then stopDrag() end end)
	closeButton.MouseButton1Click:Connect(function() window:Destroy() end)
	mainFrame.Size = UDim2.new(0, 0, 0, 0)
	mainFrame.Position = mainFrame.Position + UDim2.new(0, 300, 0, 200)
	TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = size, Position = position}):Play()
	function window:AddButton(text, callback) return Button.new(contentFrame, text, callback, window.Theme) end
	function window:AddToggle(text, defaultState, callback) return Toggle.new(contentFrame, text, defaultState, callback, window.Theme) end
	function window:AddSlider(text, minValue, maxValue, defaultValue, step, callback) return Slider.new(contentFrame, text, minValue, maxValue, defaultValue, step, callback, window.Theme) end
	function window:AddLabel(text, labelType) return Label.new(contentFrame, text, labelType, window.Theme) end
	function window:AddDivider(text) return Divider.new(contentFrame, text, window.Theme) end
	function window:ShowNotification(message, notificationType, duration) return Notification.new(self.MainFrame, message, notificationType, duration, window.Theme) end
	function window:GetContentFrame() return contentFrame end
	function window:Destroy() local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In) local tween = TweenService:Create(mainFrame, tweenInfo, {Size = UDim2.new(0, 0, 0, 0), Position = self:GetPosition() + UDim2.new(0, 300, 0, 200)}) tween.Completed:Connect(function() mainFrame:Destroy() end) tween:Play() table.remove(Erebus.Windows, table.find(Erebus.Windows, self)) end
	function window:GetPosition() return mainFrame.Position end
	function window:SetPosition(newPosition) mainFrame.Position = newPosition return self end
	table.insert(self.Windows, window)
	return window
end

function Erebus:Cleanup()
	for _, window in ipairs(self.Windows) do pcall(function() window.MainFrame:Destroy() end) end
	if self.ScreenGui then self.ScreenGui:Destroy() end
	self.Windows = {}
	self.ScreenGui = nil
end

return Erebus
