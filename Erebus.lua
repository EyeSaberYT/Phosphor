--[[
	EREBUS v1.0.0 - Premium Roblox GUI Library
	A sleek, modern GUI framework for Roblox executors with complete component system
	
	All-in-one bundled file with themes and components included.
	No external dependencies required.
	
	GitHub: https://github.com/eyesaberyt/erebus
	License: MIT
	
	Usage:
		local Erebus = loadstring(game:HttpGet("https://raw.githubusercontent.com/eyesaberyt/erebus/main/Erebus.lua"))()
		Erebus:Init()
		local window = Erebus:CreateWindow("My App", {size = UDim2.new(0, 600, 0, 400)})
		window:AddButton("Click Me!", function() print("Clicked!") end)
--]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Erebus = {}
Erebus.Version = "1.0.0"
Erebus.Windows = {}
Erebus.ScreenGui = nil

-- =============================================
-- EREBUS - THEMES
-- =============================================

Erebus.Themes = {}

-- Dark Theme (Default)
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

-- Void Theme (Darker variant)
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

-- Neon Theme (Vibrant variant)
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

-- =============================================
-- EREBUS - COMPONENTS / BUTTON
-- =============================================

local Button = {}

function Button.new(parent, text, callback, theme)
	theme = theme or {
		Button = Color3.fromRGB(40, 20, 60),
		ButtonHover = Color3.fromRGB(60, 30, 90),
		ButtonActive = Color3.fromRGB(80, 40, 120),
		Accent = Color3.fromRGB(200, 30, 100),
		TextPrimary = Color3.fromRGB(240, 240, 250),
	}
	
	local button = {}
	button.Text = text
	button.Callback = callback or function() end
	button.Enabled = true
	button.Theme = theme
	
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
	
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.Button),
		ColorSequenceKeypoint.new(1, theme.ButtonActive)
	})
	gradient.Rotation = 90
	gradient.Parent = mainFrame
	
	local rippleContainer = Instance.new("Frame")
	rippleContainer.Name = "RippleContainer"
	rippleContainer.Size = UDim2.new(1, 0, 1, 0)
	rippleContainer.BackgroundTransparency = 1
	rippleContainer.BorderSizePixel = 0
	rippleContainer.ClipsDescendants = true
	rippleContainer.Parent = mainFrame
	
	local function createRipple(inputPos)
		local ripple = Instance.new("Frame")
		ripple.Name = "Ripple"
		ripple.BackgroundColor3 = theme.Accent
		ripple.BorderSizePixel = 0
		ripple.BackgroundTransparency = 0.5
		
		local relativeX = inputPos.X - mainFrame.AbsolutePosition.X
		local relativeY = inputPos.Y - mainFrame.AbsolutePosition.Y
		
		ripple.Position = UDim2.new(0, relativeX, 0, relativeY)
		ripple.Size = UDim2.new(0, 0, 0, 0)
		ripple.Parent = rippleContainer
		
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(ripple, tweenInfo, {
			Size = UDim2.new(0, 200, 0, 200),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, relativeX - 100, 0, relativeY - 100)
		})
		tween:Play()
		
		game:GetService("Debris"):AddItem(ripple, 0.6)
	end
	
	mainFrame.MouseEnter:Connect(function()
		if not button.Enabled then return end
		
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(mainFrame, tweenInfo, {
			BackgroundColor3 = theme.ButtonHover
		})
		tween:Play()
		
		local scaleInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local scaleTween = TweenService:Create(mainFrame, scaleInfo, {Size = UDim2.new(1, 0, 0, 44)})
		scaleTween:Play()
	end)
	
	mainFrame.MouseLeave:Connect(function()
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(mainFrame, tweenInfo, {
			BackgroundColor3 = theme.Button
		})
		tween:Play()
		
		local scaleInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local scaleTween = TweenService:Create(mainFrame, scaleInfo, {Size = UDim2.new(1, 0, 0, 40)})
		scaleTween:Play()
	end)
	
	mainFrame.MouseButton1Click:Connect(function()
		if not button.Enabled then return end
		
		createRipple(UserInputService:GetMouseLocation())
		
		mainFrame.BackgroundColor3 = theme.ButtonActive
		task.wait(0.1)
		mainFrame.BackgroundColor3 = theme.Button
		
		button.Callback()
	end)
	
	function button:SetText(newText)
		mainFrame.Text = newText
		self.Text = newText
		return self
	end
	
	function button:SetCallback(newCallback)
		self.Callback = newCallback
		return self
	end
	
	function button:SetEnabled(enabled)
		self.Enabled = enabled
		mainFrame.TextTransparency = enabled and 0 or 0.5
		mainFrame.BackgroundTransparency = enabled and 0 or 0.3
		return self
	end
	
	function button:Destroy()
		mainFrame:Destroy()
	end
	
	button.Frame = mainFrame
	return button
end

-- =============================================
-- EREBUS - COMPONENTS / TOGGLE
-- =============================================

local Toggle = {}

function Toggle.new(parent, text, defaultState, callback, theme)
	theme = theme or {
		Button = Color3.fromRGB(40, 20, 60),
		Accent = Color3.fromRGB(200, 30, 100),
		TextPrimary = Color3.fromRGB(240, 240, 250),
		TextSecondary = Color3.fromRGB(180, 180, 200),
		Success = Color3.fromRGB(100, 200, 150),
	}
	
	defaultState = defaultState or false
	
	local toggle = {}
	toggle.State = defaultState
	toggle.Text = text
	toggle.Callback = callback or function() end
	toggle.Theme = theme
	
	local container = Instance.new("Frame")
	container.Name = "Toggle_" .. text:gsub(" ", "_")
	container.Size = UDim2.new(1, 0, 0, 50)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -60, 0, 50)
	label.BackgroundTransparency = 1
	label.TextColor3 = theme.TextPrimary
	label.TextSize = 14
	label.Font = Enum.Font.Gotham
	label.Text = text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = container
	
	local toggleBg = Instance.new("Frame")
	toggleBg.Name = "ToggleBg"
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
	thumb.Name = "Thumb"
	thumb.Size = UDim2.new(0, 22, 0, 22)
	thumb.Position = UDim2.new(0, 2, 0.5, -11)
	thumb.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
	thumb.BorderSizePixel = 0
	thumb.Parent = toggleBg
	
	local thumbCorner = Instance.new("UICorner")
	thumbCorner.CornerRadius = UDim.new(0, 11)
	thumbCorner.Parent = thumb
	
	local thumbGradient = Instance.new("UIGradient")
	thumbGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 220, 240)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 180, 200))
	})
	thumbGradient.Rotation = 90
	thumbGradient.Parent = thumb
	
	local function updateState()
		if toggle.State then
			local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			
			local thumbTween = TweenService:Create(thumb, tweenInfo, {
				Position = UDim2.new(0, 26, 0.5, -11)
			})
			thumbTween:Play()
			
			local bgTween = TweenService:Create(toggleBg, tweenInfo, {
				BackgroundColor3 = theme.Success
			})
			bgTween:Play()
			
			bgStroke.Color = Color3.fromRGB(100, 255, 150)
		else
			local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			
			local thumbTween = TweenService:Create(thumb, tweenInfo, {
				Position = UDim2.new(0, 2, 0.5, -11)
			})
			thumbTween:Play()
			
			local bgTween = TweenService:Create(toggleBg, tweenInfo, {
				BackgroundColor3 = Color3.fromRGB(40, 20, 60)
			})
			bgTween:Play()
			
			bgStroke.Color = theme.Accent
		end
	end
	
	updateState()
	
	toggleBg.MouseButton1Click:Connect(function()
		toggle.State = not toggle.State
		updateState()
		toggle.Callback(toggle.State)
	end)
	
	thumb.MouseButton1Click:Connect(function()
		toggle.State = not toggle.State
		updateState()
		toggle.Callback(toggle.State)
	end)
	
	toggleBg.MouseEnter:Connect(function()
		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(bgStroke, tweenInfo, {Transparency = 0.2})
		tween:Play()
	end)
	
	toggleBg.MouseLeave:Connect(function()
		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(bgStroke, tweenInfo, {Transparency = 0.5})
		tween:Play()
	end)
	
	function toggle:SetState(state)
		self.State = state
		updateState()
		return self
	end
	
	function toggle:GetState()
		return self.State
	end
	
	function toggle:SetCallback(newCallback)
		self.Callback = newCallback
		return self
	end
	
	function toggle:Destroy()
		container:Destroy()
	end
	
	toggle.Frame = container
	return toggle
end

-- =============================================
-- EREBUS - COMPONENTS / SLIDER
-- =============================================

local Slider = {}

function Slider.new(parent, text, minValue, maxValue, defaultValue, step, callback, theme)
	theme = theme or {
		Button = Color3.fromRGB(40, 20, 60),
		Accent = Color3.fromRGB(200, 30, 100),
		TextPrimary = Color3.fromRGB(240, 240, 250),
		TextSecondary = Color3.fromRGB(180, 180, 200),
	}
	
	minValue = minValue or 0
	maxValue = maxValue or 100
	defaultValue = defaultValue or minValue
	step = step or 1
	
	local slider = {}
	slider.Value = defaultValue
	slider.MinValue = minValue
	slider.MaxValue = maxValue
	slider.Step = step
	slider.Text = text
	slider.Callback = callback or function() end
	slider.Dragging = false
	slider.Theme = theme
	
	local container = Instance.new("Frame")
	container.Name = "Slider_" .. text:gsub(" ", "_")
	container.Size = UDim2.new(1, 0, 0, 70)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	
	local labelContainer = Instance.new("Frame")
	labelContainer.Name = "LabelContainer"
	labelContainer.Size = UDim2.new(1, 0, 0, 25)
	labelContainer.BackgroundTransparency = 1
	labelContainer.BorderSizePixel = 0
	labelContainer.Parent = container
	
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(0.5, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = theme.TextPrimary
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = labelContainer
	
	local valueLabel = Instance.new("TextLabel")
	valueLabel.Name = "ValueLabel"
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
	track.Name = "Track"
	track.Size = UDim2.new(1, 0, 0, 6)
	track.Position = UDim2.new(0, 0, 0, 35)
	track.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
	track.BorderSizePixel = 0
	track.Parent = container
	
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 3)
	trackCorner.Parent = track
	
	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = theme.Accent
	trackStroke.Thickness = 1
	trackStroke.Transparency = 0.5
	trackStroke.Parent = track
	
	local progress = Instance.new("Frame")
	progress.Name = "Progress"
	progress.Size = UDim2.new(0, 0, 1, 0)
	progress.BackgroundColor3 = theme.Accent
	progress.BorderSizePixel = 0
	progress.Parent = track
	
	local progressCorner = Instance.new("UICorner")
	progressCorner.CornerRadius = UDim.new(0, 3)
	progressCorner.Parent = progress
	
	local thumb = Instance.new("Frame")
	thumb.Name = "Thumb"
	thumb.Size = UDim2.new(0, 16, 0, 16)
	thumb.Position = UDim2.new(0, 0, 0.5, -8)
	thumb.BackgroundColor3 = theme.Accent
	thumb.BorderSizePixel = 0
	thumb.Parent = track
	
	local thumbCorner = Instance.new("UICorner")
	thumbCorner.CornerRadius = UDim.new(0, 8)
	thumbCorner.Parent = thumb
	
	local thumbGradient = Instance.new("UIGradient")
	thumbGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 150)),
		ColorSequenceKeypoint.new(1, theme.Accent)
	})
	thumbGradient.Rotation = 90
	thumbGradient.Parent = thumb
	
	local function updateSlider()
		local percentage = (slider.Value - minValue) / (maxValue - minValue)
		local newSize = UDim2.new(percentage, -8, 1, 0)
		
		local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(progress, tweenInfo, {Size = newSize})
		tween:Play()
		
		local thumbPos = UDim2.new(percentage, -8, 0.5, -8)
		local thumbTween = TweenService:Create(thumb, tweenInfo, {Position = thumbPos})
		thumbTween:Play()
		
		valueLabel.Text = tostring(math.floor(slider.Value))
	end
	
	updateSlider()
	
	local function updateFromMouse(input)
		local trackPos = track.AbsolutePosition.X
		local trackSize = track.AbsoluteSize.X
		local mouseX = input.Position.X
		
		local relative = math.clamp(mouseX - trackPos, 0, trackSize)
		local percentage = relative / trackSize
		
		slider.Value = minValue + (percentage * (maxValue - minValue))
		slider.Value = math.round((slider.Value / step)) * step
		slider.Value = math.clamp(slider.Value, minValue, maxValue)
		
		updateSlider()
		slider.Callback(slider.Value)
	end
	
	thumb.MouseButton1Down:Connect(function()
		slider.Dragging = true
	end)
	
	UserInputService.InputChanged:Connect(function(input)
		if slider.Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromMouse(input)
		end
	end)
	
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			slider.Dragging = false
		end
	end)
	
	track.MouseButton1Click:Connect(function(x, y)
		local input = {Position = UserInputService:GetMouseLocation()}
		updateFromMouse(input)
	end)
	
	thumb.MouseEnter:Connect(function()
		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(thumb, tweenInfo, {Size = UDim2.new(0, 20, 0, 20)})
		tween:Play()
	end)
	
	thumb.MouseLeave:Connect(function()
		if not slider.Dragging then
			local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local tween = TweenService:Create(thumb, tweenInfo, {Size = UDim2.new(0, 16, 0, 16)})
			tween:Play()
		end
	end)
	
	function slider:SetValue(value)
		self.Value = math.clamp(value, minValue, maxValue)
		updateSlider()
		return self
	end
	
	function slider:GetValue()
		return self.Value
	end
	
	function slider:SetCallback(newCallback)
		self.Callback = newCallback
		return self
	end
	
	function slider:Destroy()
		container:Destroy()
	end
	
	slider.Frame = container
	return slider
end

-- =============================================
-- EREBUS - COMPONENTS / DROPDOWN
-- =============================================

local Dropdown = {}

function Dropdown.new(parent, text, options, defaultValue, callback, theme)
	theme = theme or {
		Button = Color3.fromRGB(40, 20, 60),
		ButtonHover = Color3.fromRGB(60, 30, 90),
		Accent = Color3.fromRGB(200, 30, 100),
		TextPrimary = Color3.fromRGB(240, 240, 250),
		TextSecondary = Color3.fromRGB(180, 180, 200),
	}
	
	options = options or {}
	
	local dropdown = {}
	dropdown.Text = text
	dropdown.Options = options
	dropdown.SelectedValue = defaultValue or (options[1] or "")
	dropdown.Callback = callback or function() end
	dropdown.Theme = theme
	dropdown.Expanded = false
	
	local mainButton = Instance.new("TextButton")
	mainButton.Name = "Dropdown_" .. text:gsub(" ", "_")
	mainButton.Size = UDim2.new(1, 0, 0, 40)
	mainButton.BackgroundColor3 = theme.Button
	mainButton.TextColor3 = theme.TextPrimary
	mainButton.TextSize = 14
	mainButton.Font = Enum.Font.Gotham
	mainButton.Text = dropdown.SelectedValue
	mainButton.BorderSizePixel = 0
	mainButton.Parent = parent
	
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = mainButton
	
	local buttonStroke = Instance.new("UIStroke")
	buttonStroke.Color = theme.Accent
	buttonStroke.Thickness = 1.5
	buttonStroke.Transparency = 0.5
	buttonStroke.Parent = mainButton
	
	local arrow = Instance.new("TextLabel")
	arrow.Name = "Arrow"
	arrow.Size = UDim2.new(0, 20, 0, 20)
	arrow.Position = UDim2.new(1, -25, 0.5, -10)
	arrow.BackgroundTransparency = 1
	arrow.TextColor3 = theme.Accent
	arrow.TextSize = 16
	arrow.Font = Enum.Font.GothamBold
	arrow.Text = "▼"
	arrow.Parent = mainButton
	
	local menu = Instance.new("Frame")
	menu.Name = "Menu"
	menu.Size = UDim2.new(1, 0, 0, 0)
	menu.Position = UDim2.new(0, 0, 1, 5)
	menu.BackgroundColor3 = theme.Button
	menu.BorderSizePixel = 0
	menu.Visible = false
	menu.Parent = mainButton
	menu.ZIndex = 100
	
	local menuCorner = Instance.new("UICorner")
	menuCorner.CornerRadius = UDim.new(0, 8)
	menuCorner.Parent = menu
	
	local menuStroke = Instance.new("UIStroke")
	menuStroke.Color = theme.Accent
	menuStroke.Thickness = 1.5
	menuStroke.Transparency = 0.5
	menuStroke.Parent = menu
	
	local scrollContainer = Instance.new("ScrollingFrame")
	scrollContainer.Name = "ScrollContainer"
	scrollContainer.Size = UDim2.new(1, 0, 1, 0)
	scrollContainer.BackgroundTransparency = 1
	scrollContainer.BorderSizePixel = 0
	scrollContainer.ScrollBarThickness = 4
	scrollContainer.Parent = menu
	
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 2)
	listLayout.Parent = scrollContainer
	
	local function createOptions()
		for _, option in ipairs(options) do
			local optionButton = Instance.new("TextButton")
			optionButton.Name = "Option_" .. option:gsub(" ", "_")
			optionButton.Size = UDim2.new(1, -8, 0, 35)
			optionButton.BackgroundColor3 = theme.Button
			optionButton.TextColor3 = option == dropdown.SelectedValue and theme.Accent or theme.TextPrimary
			optionButton.TextSize = 13
			optionButton.Font = Enum.Font.Gotham
			optionButton.Text = option
			optionButton.BorderSizePixel = 0
			optionButton.Parent = scrollContainer
			
			local optCorner = Instance.new("UICorner")
			optCorner.CornerRadius = UDim.new(0, 6)
			optCorner.Parent = optionButton
			
			local optPadding = Instance.new("UIPadding")
			optPadding.PaddingLeft = UDim.new(0, 10)
			optPadding.Parent = optionButton
			
			optionButton.MouseEnter:Connect(function()
				local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local tween = TweenService:Create(optionButton, tweenInfo, {
					BackgroundColor3 = theme.ButtonHover
				})
				tween:Play()
			end)
			
			optionButton.MouseLeave:Connect(function()
				if option ~= dropdown.SelectedValue then
					local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					local tween = TweenService:Create(optionButton, tweenInfo, {
						BackgroundColor3 = theme.Button
					})
					tween:Play()
				end
			end)
			
			optionButton.MouseButton1Click:Connect(function()
				dropdown.SelectedValue = option
				mainButton.Text = option
				
				for _, btn in ipairs(scrollContainer:GetChildren()) do
					if btn:IsA("TextButton") then
						btn.TextColor3 = btn.Text == option and theme.Accent or theme.TextPrimary
						btn.BackgroundColor3 = btn.Text == option and theme.ButtonHover or theme.Button
					end
				end
				
				dropdown:Toggle()
				dropdown.Callback(option)
			end)
		end
	end
	
	createOptions()
	
	function dropdown:Toggle()
		self.Expanded = not self.Expanded
		
		if self.Expanded then
			menu.Visible = true
			local itemCount = math.min(#options, 5)
			local newSize = UDim2.new(1, 0, 0, itemCount * 37 + 8)
			
			local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local tween = TweenService:Create(menu, tweenInfo, {Size = newSize})
			tween:Play()
		else
			local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local tween = TweenService:Create(menu, tweenInfo, {Size = UDim2.new(1, 0, 0, 0)})
			tween.Completed:Connect(function()
				menu.Visible = false
			end)
			tween:Play()
		end
		
		return self
	end
	
	mainButton.MouseButton1Click:Connect(function()
		dropdown:Toggle()
	end)
	
	mainButton.MouseEnter:Connect(function()
		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(mainButton, tweenInfo, {
			BackgroundColor3 = theme.ButtonHover
		})
		tween:Play()
	end)
	
	mainButton.MouseLeave:Connect(function()
		local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(mainButton, tweenInfo, {
			BackgroundColor3 = theme.Button
		})
		tween:Play()
	end)
	
	function dropdown:SetValue(value)
		if table.find(options, value) then
			self.SelectedValue = value
			mainButton.Text = value
		end
		return self
	end
	
	function dropdown:GetValue()
		return self.SelectedValue
	end
	
	function dropdown:SetCallback(newCallback)
		self.Callback = newCallback
		return self
	end
	
	function dropdown:Destroy()
		mainButton:Destroy()
	end
	
	dropdown.Frame = mainButton
	return dropdown
end

-- =============================================
-- EREBUS - COMPONENTS / TEXTBOX
-- =============================================

local TextBox = {}

function TextBox.new(parent, placeholder, callback, theme)
	theme = theme or {
		Button = Color3.fromRGB(40, 20, 60),
		Accent = Color3.fromRGB(200, 30, 100),
		TextPrimary = Color3.fromRGB(240, 240, 250),
		TextSecondary = Color3.fromRGB(180, 180, 200),
	}
	
	local textBox = {}
	textBox.Placeholder = placeholder or "Enter text..."
	textBox.Callback = callback or function() end
	textBox.Theme = theme
	textBox.Focused = false
	
	local container = Instance.new("Frame")
	container.Name = "TextBox_" .. placeholder:sub(1, 15):gsub(" ", "_")
	container.Size = UDim2.new(1, 0, 0, 40)
	container.BackgroundColor3 = theme.Button
	container.BorderSizePixel = 0
	container.Parent = parent
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = container
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = theme.Accent
	stroke.Thickness = 1.5
	stroke.Transparency = 0.5
	stroke.Parent = container
	
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.Parent = container
	
	local textInput = Instance.new("TextBox")
	textInput.Name = "Input"
	textInput.Size = UDim2.new(1, 0, 1, 0)
	textInput.BackgroundTransparency = 1
	textInput.BorderSizePixel = 0
	textInput.TextColor3 = theme.TextPrimary
	textInput.PlaceholderColor3 = theme.TextSecondary
	textInput.PlaceholderText = placeholder
	textInput.TextSize = 14
	textInput.Font = Enum.Font.Gotham
	textInput.ClearTextOnFocus = false
	textInput.Parent = container
	
	textInput.Focused:Connect(function()
		textBox.Focused = true
		
		local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(stroke, tweenInfo, {
			Color = Color3.fromRGB(255, 100, 150),
			Thickness = 2,
			Transparency = 0.3
		})
		tween:Play()
	end)
	
	textInput.FocusLost:Connect(function(enterPressed)
		textBox.Focused = false
		
		local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(stroke, tweenInfo, {
			Color = theme.Accent,
			Thickness = 1.5,
			Transparency = 0.5
		})
		tween:Play()
		
		if enterPressed then
			textBox.Callback(textInput.Text)
		end
	end)
	
	function textBox:GetText()
		return textInput.Text
	end
	
	function textBox:SetText(text)
		textInput.Text = text
		return self
	end
	
	function textBox:SetPlaceholder(newPlaceholder)
		textInput.PlaceholderText = newPlaceholder
		self.Placeholder = newPlaceholder
		return self
	end
	
	function textBox:SetCallback(newCallback)
		self.Callback = newCallback
		return self
	end
	
	function textBox:Focus()
		textInput:CaptureFocus()
		return self
	end
	
	function textBox:Blur()
		textInput:ReleaseFocus()
		return self
	end
	
	function textBox:Destroy()
		container:Destroy()
	end
	
	textBox.Frame = container
	textBox.Input = textInput
	return textBox
end

-- =============================================
-- EREBUS - COMPONENTS / LABEL
-- =============================================

local Label = {}

function Label.new(parent, text, labelType, theme)
	theme = theme or {
		TextPrimary = Color3.fromRGB(240, 240, 250),
		TextSecondary = Color3.fromRGB(180, 180, 200),
		Accent = Color3.fromRGB(200, 30, 100),
	}
	
	labelType = labelType or "normal"
	
	local label = {}
	label.Text = text
	label.Type = labelType
	label.Theme = theme
	
	local size = UDim2.new(1, 0, 0, 30)
	local textSize = 14
	local font = Enum.Font.Gotham
	local textColor = theme.TextPrimary
	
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
		font = Enum.Font.Gotham
		textColor = theme.TextSecondary
	end
	
	local labelFrame = Instance.new("TextLabel")
	labelFrame.Name = "Label_" .. text:sub(1, 20):gsub(" ", "_")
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
	
	if labelType == "title" then
		local accentLine = Instance.new("Frame")
		accentLine.Name = "AccentLine"
		accentLine.Size = UDim2.new(0, 4, 0, 25)
		accentLine.Position = UDim2.new(0, -8, 0.5, -12)
		accentLine.BackgroundColor3 = theme.Accent
		accentLine.BorderSizePixel = 0
		accentLine.Parent = labelFrame
		
		local lineCorner = Instance.new("UICorner")
		lineCorner.CornerRadius = UDim.new(0, 2)
		lineCorner.Parent = accentLine
	end
	
	function label:SetText(newText)
		labelFrame.Text = newText
		self.Text = newText
		return self
	end
	
	function label:Destroy()
		labelFrame:Destroy()
	end
	
	label.Frame = labelFrame
	return label
end

-- =============================================
-- EREBUS - COMPONENTS / DIVIDER
-- =============================================

local Divider = {}

function Divider.new(parent, text, theme)
	theme = theme or {
		Accent = Color3.fromRGB(200, 30, 100),
		TextSecondary = Color3.fromRGB(180, 180, 200),
	}
	
	local divider = {}
	divider.Text = text
	divider.Theme = theme
	
	local container = Instance.new("Frame")
	container.Name = "Divider_" .. (text or ""):gsub(" ", "_")
	container.Size = UDim2.new(1, 0, 0, text and 35 or 15)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	
	if text then
		local lineLeft = Instance.new("Frame")
		lineLeft.Name = "LineLeft"
		lineLeft.Size = UDim2.new(0.35, -20, 0, 2)
		lineLeft.Position = UDim2.new(0, 0, 0.5, -1)
		lineLeft.BackgroundColor3 = Color3.new(1, 1, 1)
		lineLeft.BorderSizePixel = 0
		lineLeft.Parent = container
		
		local leftGradient = Instance.new("UIGradient")
		leftGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 10, 20)),
			ColorSequenceKeypoint.new(1, theme.Accent)
		})
		leftGradient.Rotation = 0
		leftGradient.Parent = lineLeft
		
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Text"
		textLabel.Size = UDim2.new(0.3, 0, 1, 0)
		textLabel.Position = UDim2.new(0.35, 0, 0, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.TextColor3 = theme.TextSecondary
		textLabel.TextSize = 12
		textLabel.Font = Enum.Font.GothamSemibold
		textLabel.Text = text
		textLabel.Parent = container
		
		local lineRight = Instance.new("Frame")
		lineRight.Name = "LineRight"
		lineRight.Size = UDim2.new(0.35, -20, 0, 2)
		lineRight.Position = UDim2.new(0.65, 20, 0.5, -1)
		lineRight.BackgroundColor3 = Color3.new(1, 1, 1)
		lineRight.BorderSizePixel = 0
		lineRight.Parent = container
		
		local rightGradient = Instance.new("UIGradient")
		rightGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme.Accent),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 10, 20))
		})
		rightGradient.Rotation = 0
		rightGradient.Parent = lineRight
	else
		local line = Instance.new("Frame")
		line.Name = "Line"
		line.Size = UDim2.new(1, 0, 0, 2)
		line.Position = UDim2.new(0, 0, 0.5, -1)
		line.BackgroundColor3 = Color3.new(1, 1, 1)
		line.BorderSizePixel = 0
		line.Parent = container
		
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(15, 10, 20)),
			ColorSequenceKeypoint.new(0.5, theme.Accent),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(15, 10, 20))
		})
		gradient.Rotation = 0
		gradient.Parent = line
	end
	
	function divider:Destroy()
		container:Destroy()
	end
	
	divider.Frame = container
	return divider
end

-- =============================================
-- EREBUS - COMPONENTS / TABS
-- =============================================

local Tabs = {}

function Tabs.new(parent, tabNames, theme)
	theme = theme or {
		Button = Color3.fromRGB(40, 20, 60),
		Accent = Color3.fromRGB(200, 30, 100),
		TextPrimary = Color3.fromRGB(240, 240, 250),
		TextSecondary = Color3.fromRGB(180, 180, 200),
	}
	
	tabNames = tabNames or {}
	
	local tabs = {}
	tabs.TabNames = tabNames
	tabs.CurrentTab = tabNames[1] or ""
	tabs.Theme = theme
	tabs.TabFrames = {}
	
	local container = Instance.new("Frame")
	container.Name = "TabsContainer"
	container.Size = UDim2.new(1, 0, 1, 0)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Parent = parent
	
	local headerContainer = Instance.new("Frame")
	headerContainer.Name = "HeaderContainer"
	headerContainer.Size = UDim2.new(1, 0, 0, 45)
	headerContainer.BackgroundColor3 = Color3.fromRGB(20, 10, 30)
	headerContainer.BorderSizePixel = 0
	headerContainer.Parent = container
	
	local headerPadding = Instance.new("UIPadding")
	headerPadding.PaddingLeft = UDim.new(0, 12)
	headerPadding.PaddingRight = UDim.new(0, 12)
	headerPadding.Parent = headerContainer
	
	local layoutList = Instance.new("UIListLayout")
	layoutList.Orientation = Enum.Orientation.Horizontal
	layoutList.Padding = UDim.new(0, 5)
	layoutList.VerticalAlignment = Enum.VerticalAlignment.Center
	layoutList.Parent = headerContainer
	
	local tabButtons = {}
	
	for _, tabName in ipairs(tabNames) do
		local tabButton = Instance.new("TextButton")
		tabButton.Name = "Tab_" .. tabName:gsub(" ", "_")
		tabButton.Size = UDim2.new(0, 100, 0, 35)
		tabButton.BackgroundTransparency = 1
		tabButton.TextColor3 = theme.TextSecondary
		tabButton.TextSize = 13
		tabButton.Font = Enum.Font.GothamSemibold
		tabButton.Text = tabName
		tabButton.BorderSizePixel = 0
		tabButton.Parent = headerContainer
		
		local underline = Instance.new("Frame")
		underline.Name = "Underline"
		underline.Size = UDim2.new(0, 0, 0, 3)
		underline.Position = UDim2.new(0, 0, 1, -3)
		underline.BackgroundColor3 = theme.Accent
		underline.BorderSizePixel = 0
		underline.Parent = tabButton
		
		tabButtons[tabName] = {
			Button = tabButton,
			Underline = underline
		}
	end
	
	local contentContainer = Instance.new("Frame")
	contentContainer.Name = "ContentContainer"
	contentContainer.Size = UDim2.new(1, 0, 1, -45)
	contentContainer.Position = UDim2.new(0, 0, 0, 45)
	contentContainer.BackgroundTransparency = 1
	contentContainer.BorderSizePixel = 0
	contentContainer.Parent = container
	
	for _, tabName in ipairs(tabNames) do
		local tabContent = Instance.new("Frame")
		tabContent.Name = "Content_" .. tabName:gsub(" ", "_")
		tabContent.Size = UDim2.new(1, 0, 1, 0)
		tabContent.BackgroundTransparency = 1
		tabContent.BorderSizePixel = 0
		tabContent.Visible = false
		tabContent.Parent = contentContainer
		
		local contentPadding = Instance.new("UIPadding")
		contentPadding.PaddingLeft = UDim.new(0, 12)
		contentPadding.PaddingRight = UDim.new(0, 12)
		contentPadding.PaddingTop = UDim.new(0, 12)
		contentPadding.PaddingBottom = UDim.new(0, 12)
		contentPadding.Parent = tabContent
		
		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = UDim.new(0, 8)
		listLayout.Parent = tabContent
		
		tabs.TabFrames[tabName] = tabContent
	end
	
	if tabNames[1] then
		tabs.TabFrames[tabNames[1]].Visible = true
		tabButtons[tabNames[1]].Button.TextColor3 = theme.TextPrimary
		
		local underlineInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local underlineTween = TweenService:Create(tabButtons[tabNames[1]].Underline, underlineInfo, {
			Size = UDim2.new(1, 0, 0, 3)
		})
		underlineTween:Play()
	end
	
	function tabs:SelectTab(tabName)
		if not table.find(tabNames, tabName) then return self end
		
		if self.TabFrames[self.CurrentTab] then
			self.TabFrames[self.CurrentTab].Visible = false
		end
		
		for name, btn in pairs(tabButtons) do
			if name == tabName then
				local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local colorTween = TweenService:Create(btn.Button, tweenInfo, {
					TextColor3 = theme.TextPrimary
				})
				colorTween:Play()
				
				local underlineTween = TweenService:Create(btn.Underline, tweenInfo, {
					Size = UDim2.new(1, 0, 0, 3)
				})
				underlineTween:Play()
			else
				local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local colorTween = TweenService:Create(btn.Button, tweenInfo, {
					TextColor3 = theme.TextSecondary
				})
				colorTween:Play()
				
				local underlineTween = TweenService:Create(btn.Underline, tweenInfo, {
					Size = UDim2.new(0, 0, 0, 3)
				})
				underlineTween:Play()
			end
		end
		
		self.TabFrames[tabName].Visible = true
		self.CurrentTab = tabName
		
		return self
	end
	
	for tabName, btn in pairs(tabButtons) do
		btn.Button.MouseButton1Click:Connect(function()
			tabs:SelectTab(tabName)
		end)
	end
	
	function tabs:GetTabContent(tabName)
		return self.TabFrames[tabName]
	end
	
	function tabs:GetCurrentTab()
		return self.CurrentTab
	end
	
	function tabs:Destroy()
		container:Destroy()
	end
	
	tabs.Frame = container
	return tabs
end

-- =============================================
-- EREBUS - COMPONENTS / NOTIFICATION
-- =============================================

local Notification = {}

local NotificationTypes = {
	success = Color3.fromRGB(100, 200, 150),
	error = Color3.fromRGB(220, 100, 100),
	info = Color3.fromRGB(100, 180, 255),
	warning = Color3.fromRGB(255, 180, 50),
}

function Notification.new(parent, message, notificationType, duration, theme)
	theme = theme or {
		Background = Color3.fromRGB(15, 10, 20),
		TextPrimary = Color3.fromRGB(240, 240, 250),
	}
	
	notificationType = notificationType or "info"
	duration = duration or 4
	
	local notification = {}
	notification.Message = message
	notification.Type = notificationType
	notification.Duration = duration
	notification.Theme = theme
	
	local container = Instance.new("Frame")
	container.Name = "Notification_" .. notificationType
	container.Size = UDim2.new(0.8, 0, 0, 60)
	container.Position = UDim2.new(0, 0, 0, -80)
	container.BackgroundColor3 = theme.Background
	container.BorderSizePixel = 0
	container.Parent = parent
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = container
	
	local accentBar = Instance.new("Frame")
	accentBar.Name = "AccentBar"
	accentBar.Size = UDim2.new(0, 4, 1, 0)
	accentBar.BackgroundColor3 = NotificationTypes[notificationType] or NotificationTypes.info
	accentBar.BorderSizePixel = 0
	accentBar.Parent = container
	
	local accentCorner = Instance.new("UICorner")
	accentCorner.CornerRadius = UDim.new(0, 2)
	accentCorner.Parent = accentBar
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = NotificationTypes[notificationType] or NotificationTypes.info
	stroke.Thickness = 1
	stroke.Transparency = 0.5
	stroke.Parent = container
	
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 15)
	padding.PaddingRight = UDim.new(0, 15)
	padding.PaddingTop = UDim.new(0, 10)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.Parent = container
	
	local messageLabel = Instance.new("TextLabel")
	messageLabel.Name = "Message"
	messageLabel.Size = UDim2.new(1, -30, 1, 0)
	messageLabel.BackgroundTransparency = 1
	messageLabel.TextColor3 = theme.TextPrimary
	messageLabel.TextSize = 13
	messageLabel.Font = Enum.Font.Gotham
	messageLabel.Text = message
	messageLabel.TextWrapped = true
	messageLabel.TextXAlignment = Enum.TextXAlignment.Left
	messageLabel.TextYAlignment = Enum.TextYAlignment.Top
	messageLabel.Parent = container
	
	local closeButton = Instance.new("TextButton")
	closeButton.Name = "CloseButton"
	closeButton.Size = UDim2.new(0, 25, 0, 25)
	closeButton.Position = UDim2.new(1, -30, 0.5, -12)
	closeButton.BackgroundTransparency = 1
	closeButton.TextColor3 = Color3.fromRGB(180, 180, 200)
	closeButton.TextSize = 16
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Text = "×"
	closeButton.BorderSizePixel = 0
	closeButton.Parent = container
	
	local function close()
		local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tween = TweenService:Create(container, tweenInfo, {
			Position = UDim2.new(0, 0, 0, -80)
		})
		
		tween.Completed:Connect(function()
			container:Destroy()
		end)
		
		tween:Play()
	end
	
	closeButton.MouseButton1Click:Connect(close)
	
	local slideInInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local slideInTween = TweenService:Create(container, slideInInfo, {
		Position = UDim2.new(0, 0, 0, 10)
	})
	slideInTween:Play()
	
	if duration > 0 then
		task.wait(duration)
		close()
	end
	
	function notification:SetMessage(newMessage)
		messageLabel.Text = newMessage
		self.Message = newMessage
		return self
	end
	
	function notification:Close()
		close()
		return self
	end
	
	notification.Frame = container
	return notification
end

-- =============================================
-- EREBUS - CORE INITIALIZATION
-- =============================================

function Erebus:Init()
	if self.ScreenGui then
		return self
	end
	
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ErebusGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	
	local parent = if game:GetService("Players"):FindFirstChild(game.Players.LocalPlayer.Name) then
		game.Players.LocalPlayer:WaitForChild("PlayerGui")
	else
		game.CoreGui
	end
	
	if parent:FindFirstChild("ErebusGui") then
		parent:FindFirstChild("ErebusGui"):Destroy()
	end
	
	pcall(function()
		screenGui.Parent = parent
	end)
	
	if not screenGui.Parent then
		screenGui.Parent = game.CoreGui
	end
	
	self.ScreenGui = screenGui
	
	game:BindToClose(function()
		self:Cleanup()
	end)
	
	return self
end

-- =============================================
-- EREBUS - WINDOW CREATION
-- =============================================

function Erebus:CreateWindow(title, options)
	if not self.ScreenGui then
		self:Init()
	end
	
	options = options or {}
	local position = options.position or UDim2.new(0.5, -300, 0.5, -200)
	local size = options.size or UDim2.new(0, 600, 0, 400)
	
	local window = {}
	window.Title = title
	window.Position = position
	window.Size = size
	window.Dragging = false
	window.DragStart = nil
	window.Visible = true
	window.Theme = self.Themes.Dark
	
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
	
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, window.Theme.Background),
		ColorSequenceKeypoint.new(1, window.Theme.BackgroundSecondary)
	})
	gradient.Rotation = 45
	gradient.Parent = mainFrame
	
	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, 0, 0, 40)
	titleBar.Position = UDim2.new(0, 0, 0, 0)
	titleBar.BackgroundColor3 = window.Theme.TitleBar
	titleBar.BorderSizePixel = 0
	titleBar.Parent = mainFrame
	
	local titleGradient = Instance.new("UIGradient")
	titleGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, window.Theme.TitleBar),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 10, 40))
	})
	titleGradient.Rotation = 0
	titleGradient.Parent = titleBar
	
	local titleText = Instance.new("TextLabel")
	titleText.Name = "Title"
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
	closeButton.Name = "CloseButton"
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
	
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 6)
	closeCorner.Parent = closeButton
	
	local contentFrame = Instance.new("Frame")
	contentFrame.Name = "Content"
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
	window.CloseButton = closeButton
	
	local function startDrag(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			window.Dragging = true
			window.DragStart = input.Position
			window.FrameStartPosition = mainFrame.AbsolutePosition
		end
	end
	
	local function drag(input)
		if window.Dragging and window.DragStart then
			local delta = input.Position - window.DragStart
			local newPosition = window.FrameStartPosition + delta
			
			newPosition = Vector2.new(
				math.max(0, math.min(newPosition.X, self.ScreenGui.AbsoluteSize.X - mainFrame.AbsoluteSize.X)),
				math.max(0, math.min(newPosition.Y, self.ScreenGui.AbsoluteSize.Y - mainFrame.AbsoluteSize.Y))
			)
			
			mainFrame.Position = UDim2.new(0, newPosition.X, 0, newPosition.Y)
		end
	end
	
	local function stopDrag()
		window.Dragging = false
		window.DragStart = nil
	end
	
	titleBar.InputBegan:Connect(startDrag)
	titleBar.InputChanged:Connect(drag)
	titleBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			stopDrag()
		end
	end)
	
	closeButton.MouseButton1Click:Connect(function()
		window:Destroy()
	end)
	
	titleBar.MouseEnter:Connect(function()
		stroke.Color = Color3.fromRGB(255, 100, 150)
		
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(stroke, tweenInfo, {Transparency = 0.3})
		tween:Play()
	end)
	
	titleBar.MouseLeave:Connect(function()
		stroke.Color = window.Theme.Accent
		
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tween = TweenService:Create(stroke, tweenInfo, {Transparency = 0.5})
		tween:Play()
	end)
	
	mainFrame.Size = UDim2.new(0, 0, 0, 0)
	mainFrame.Position = mainFrame.Position + UDim2.new(0, 300, 0, 200)
	
	local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local tween = TweenService:Create(mainFrame, tweenInfo, {
		Size = size,
		Position = position
	})
	tween:Play()
	
	function window:SetPosition(newPosition)
		mainFrame.Position = newPosition
		return self
	end
	
	function window:GetPosition()
		return mainFrame.Position
	end
	
	function window:SetSize(newSize)
		mainFrame.Size = newSize
		return self
	end
	
	function window:GetSize()
		return mainFrame.Size
	end
	
	function window:Destroy()
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		local tween = TweenService:Create(mainFrame, tweenInfo, {
			Size = UDim2.new(0, 0, 0, 0),
			Position = self:GetPosition() + UDim2.new(0, 300, 0, 200)
		})
		
		tween.Completed:Connect(function()
			mainFrame:Destroy()
		end)
		
		tween:Play()
		
		table.remove(Erebus.Windows, table.find(Erebus.Windows, self))
	end
	
	function window:Toggle()
		self.Visible = not self.Visible
		mainFrame.Visible = self.Visible
		return self
	end
	
	function window:Show()
		self.Visible = true
		mainFrame.Visible = true
		return self
	end
	
	function window:Hide()
		self.Visible = false
		mainFrame.Visible = false
		return self
	end
	
	function window:GetContentFrame()
		return contentFrame
	end
	
	-- Component creation methods
	function window:AddButton(text, callback)
		return Button.new(contentFrame, text, callback, window.Theme)
	end
	
	function window:AddToggle(text, defaultState, callback)
		return Toggle.new(contentFrame, text, defaultState, callback, window.Theme)
	end
	
	function window:AddSlider(text, minValue, maxValue, defaultValue, step, callback)
		return Slider.new(contentFrame, text, minValue, maxValue, defaultValue, step, callback, window.Theme)
	end
	
	function window:AddDropdown(text, options, defaultValue, callback)
		return Dropdown.new(contentFrame, text, options, defaultValue, callback, window.Theme)
	end
	
	function window:AddTextBox(placeholder, callback)
		return TextBox.new(contentFrame, placeholder, callback, window.Theme)
	end
	
	function window:AddLabel(text, labelType)
		return Label.new(contentFrame, text, labelType, window.Theme)
	end
	
	function window:AddDivider(text)
		return Divider.new(contentFrame, text, window.Theme)
	end
	
	function window:AddTabs(tabNames)
		local tabsComponent = Tabs.new(contentFrame, tabNames, window.Theme)
		return tabsComponent
	end
	
	function window:ShowNotification(message, notificationType, duration)
		return Notification.new(self.MainFrame, message, notificationType, duration, window.Theme)
	end
	
	table.insert(self.Windows, window)
	return window
end

-- =============================================
-- EREBUS - CLEANUP
-- =============================================

function Erebus:Cleanup()
	for _, window in ipairs(self.Windows) do
		pcall(function()
			window.MainFrame:Destroy()
		end)
	end
	
	if self.ScreenGui then
		self.ScreenGui:Destroy()
	end
	
	self.Windows = {}
	self.ScreenGui = nil
end

return Erebus
