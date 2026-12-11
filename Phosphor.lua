--!nocheck
--[[
	phosphor ui - terminal-style UI library (rounded edition)
	Only the UI lives here. Load it with loadstring and build your own tabs:

	local Phosphor = loadstring(readfile("phosphor/ui.lua"))()
	local Window = Phosphor:CreateWindow({Name = "phosphor", HideKey = Enum.KeyCode.RightShift, Width = 470, Height = 500})
	local Tab = Window:Tab("main")
	Tab:Section("stuff")
	Tab:Toggle({Name = "thing", Desc = "comment", Default = false, Callback = function(on) end})
	Tab:Slider({Name = "amount", Min = 0, Max = 100, Default = 50, Step = 1, Callback = function(value) end})
	Tab:Button({Name = "do_it", Hint = "[enter]", Callback = function() end})
	Tab:Keybind({Name = "key", Default = Enum.KeyCode.F, AllowNone = true, Callback = function(key) end})
	Tab:Label("text")

	Toggle / Slider / Keybind return an object with :Set(value) and :Get(); Slider also has :Reset().
	Window:Notify("message", "ok" | "info" | "warn" | "err", seconds)
	Window:SetStatus("footer text")
	Window:SetHideKey(Enum.KeyCode.RightShift)
	Window:SetVisible(true) / Window:SetMinimized(false)
	Window:Track(connection)          -- disconnected automatically when the window closes
	Window:OnUnload(function() end)   -- runs when the window closes or gets replaced
	Window:Destroy()

	Only one window exists at a time: creating a new one closes the old one.

	Settings + configs are built in (since 1.1). Every window gets a "settings" tab (always last) with
	hide key, notifications, 5 config slots, auto_save, save/load and unload. Every Toggle, Slider and
	Keybind is saved automatically under "<tab>/<name>" (or Flag = "custom_id"; Flag = false = not saved).
	CreateWindow options:
		ConfigName = "myhub"       -- file prefix in workspace/phosphor (default: the window name)
		Reload = "lua code"         -- adds auto_reload: this code runs again after every teleport
		SettingsTab = false         -- opt out of the automatic settings tab
	Window:SaveConfig() / Window:LoadConfig() / Window:SetSlot(n)

	Server tools (since 1.4, also in the settings tab): rejoin, server_hop (the emptiest server you
	haven't been in for 30 minutes) and auto_rejoin (after a kick or disconnect).
	Window:Rejoin() / Window:ServerHop()
]]

local Library = {Version = "1.4"}
local DEFAULT_NAME = "phosphor"
local DEFAULT_WIDTH, DEFAULT_HEIGHT = 470, 500

local cloneref = cloneref or function(o) return o end
local function svc(name) return cloneref(game:GetService(name)) end

local Players = svc("Players")
local TweenService = svc("TweenService")
local UserInputService = svc("UserInputService")
local RunService = svc("RunService")
local TeleportService = svc("TeleportService")
local GuiService = svc("GuiService")
local LocalPlayer = Players.LocalPlayer

local genv = (getgenv and getgenv()) or _G

local C = {
	bg = Color3.fromRGB(6, 8, 7),
	line = Color3.fromRGB(29, 58, 40),
	green = Color3.fromRGB(141, 255, 173),
	text = Color3.fromRGB(201, 255, 216),
	dim = Color3.fromRGB(62, 122, 83),
	dimmer = Color3.fromRGB(47, 94, 64),
	off = Color3.fromRGB(20, 38, 27),
	amber = Color3.fromRGB(255, 200, 87),
	red = Color3.fromRGB(255, 110, 110),
}
local FONT = Font.new("rbxasset://fonts/families/RobotoMono.json")
local FONT_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)

---------------------------------------------------------------- helpers

local function new(class, props, children)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else inst[k] = v end
	end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(px) return new("UICorner", {CornerRadius = UDim.new(0, px)}) end

local function stroke(color, thickness, transparency)
	return new("UIStroke", {
		Color = color, Thickness = thickness or 1, Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function padding(t, r, b, l)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r or t),
		PaddingBottom = UDim.new(0, b or t), PaddingLeft = UDim.new(0, l or r or t),
	})
end

local function hlist(gap, halign)
	return new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap or 0), VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
	})
end

local function tween(obj, time, props, style, dir)
	if time <= 0 then
		for k, v in pairs(props) do obj[k] = v end
		return nil
	end
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function label(props)
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	props.BorderSizePixel = 0
	props.FontFace = props.FontFace or FONT
	props.TextColor3 = props.TextColor3 or C.text
	props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return new("TextLabel", props)
end

local function dashed(parent, position, size)
	local holder = new("Frame", {BackgroundTransparency = 1, Position = position, Size = size, ClipsDescendants = true, Parent = parent}, {hlist(4)})
	for i = 1, 80 do
		new("Frame", {BackgroundColor3 = C.line, BorderSizePixel = 0, Size = UDim2.fromOffset(4, 1), LayoutOrder = i, Parent = holder})
	end
	return holder
end

local function shortKey(key)
	if not key then return "none" end
	local s = key.Name:lower()
	s = s:gsub("right", "r"):gsub("left", "l"):gsub("control", "ctrl")
	return s
end

---------------------------------------------------------------- config files

local HttpService = svc("HttpService")
local function canFiles()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end
local function readJSON(path)
	if not (canFiles() and isfile(path)) then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	return ok and type(data) == "table" and data or nil
end
local function writeText(dir, path, text)
	if not canFiles() then return false end
	if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(dir) then pcall(makefolder, dir) end
	return (pcall(writefile, path, text))
end
local queueTeleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)

-- servers you've been in lately (a file, so it lasts through teleports): server_hop skips them for 30 min
local VISITED_FILE = "phosphor/visited_servers.json"
local function visitedServers()
	local list, now, kept = readJSON(VISITED_FILE) or {}, os.time(), {}
	for id, t in pairs(list) do
		if now - (tonumber(t) or 0) < 1800 then kept[id] = t end
	end
	return kept
end
local function markVisited(jobId)
	if not (canFiles() and type(jobId) == "string" and jobId ~= "") then return end
	local list = visitedServers()
	list[jobId] = os.time()
	writeText("phosphor", VISITED_FILE, HttpService:JSONEncode(list))
end

-- queued on teleport: waits for the new server, then re-runs the window's Reload code until a window is up.
-- It keeps itself queued through every server, but only reloads in the game (universe) it was made for,
-- so several hubs for different games can each keep their own boot without getting in each other's way.
local BOOT_BODY = [==[
local q = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
local slot = 1
pcall(function() slot = tonumber(readfile(SLOT_FILE)) or 1 end)
local okCfg, cfg = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(CFG_PREFIX .. slot .. ".json")) end)
if okCfg and type(cfg) == "table" and cfg["settings/auto_reload"] == false then return end
-- cover the next teleport straight away, once per server and hub (the window's own queue checks the same flag)
local flags = getgenv().__phosphorQueuedFor or {}
getgenv().__phosphorQueuedFor = flags
if q and not flags[CONFIG] then
	flags[CONFIG] = true
	pcall(q, ("loadstring(readfile(%q))()"):format(BOOT))
end
if not game:IsLoaded() then game.Loaded:Wait() end
if GAME_ID ~= 0 and game.GameId ~= 0 and game.GameId ~= GAME_ID then return end -- another game: just ride along
for _ = 1, 40 do
	local w = getgenv().__phosphor
	if w and w.alive then return end
	pcall(function() loadstring(RELOAD)() end)
	w = getgenv().__phosphor
	if w and w.alive then return end
	task.wait(3)
end
]==]

---------------------------------------------------------------- window

local Tab = {}
Tab.__index = Tab
local Lib = {}
Lib.__index = Lib

function Lib.new(opts)
	opts = opts or {}
	-- one window at a time: a new window closes the previous one cleanly
	if genv.__phosphor then
		pcall(function() genv.__phosphor:Destroy() end)
		genv.__phosphor = nil
	end
	local self = setmetatable({}, Lib)
	genv.__phosphor = self
	self.name = opts.Name or DEFAULT_NAME
	self.width, self.height = opts.Width or DEFAULT_WIDTH, opts.Height or DEFAULT_HEIGHT
	self.hideKey = opts.HideKey or Enum.KeyCode.RightShift
	self.conns, self.cleanups, self.tabs = {}, {}, {}
	self.alive, self.visible, self.notifyOn = true, true, true

	-- configs: workspace/<ConfigFolder>/<ConfigName>_<slot>.json
	self.flags = {}
	self.configDir = opts.ConfigFolder or "phosphor"
	self.configName = (tostring(opts.ConfigName or self.name):gsub("[^%w_%-]", "_"))
	self.reloadCode = type(opts.Reload) == "string" and opts.Reload or nil
	self.autoSave, self.autoReload = true, true
	self.slot = 1
	if canFiles() then
		pcall(function() self.slot = math.clamp(tonumber(readfile(self:_slotFile())) or 1, 1, 5) end)
	end
	self.loadedConfig = readJSON(self:_path())
	self.dirty = self.loadedConfig == nil -- nothing saved yet: write the first setup soon

	local ok, hui = pcall(function() return gethui and gethui() end)
	local gui = new("ScreenGui", {
		Name = self.name .. "_" .. math.random(100000, 999999),
		ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	gui.Parent = (ok and hui) or svc("CoreGui")
	self.gui = gui

	local holder = new("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, -self.height / 2), Size = UDim2.fromOffset(self.width, self.height), Parent = gui,
	})
	self.holder = holder
	self.scale = new("UIScale", {Scale = 0.92, Parent = holder})

	-- faint phosphor glow around the window
	new("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = holder}, {corner(10), stroke(C.green, 6, 0.93)})

	local main = new("Frame", {
		BackgroundColor3 = C.bg, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true, Active = true, Parent = holder,
	}, {corner(10), stroke(C.line, 1)})
	self.main = main

	-- header: typed prompt, blinking cursor, window controls
	local header = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), Active = true, Parent = main})
	local promptRow = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -110, 1, 0), Parent = header}, {hlist(5)})
	local prompt = label({Text = "", FontFace = FONT_BOLD, TextColor3 = C.green, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 1, Parent = promptRow})
	new("UIStroke", {Color = C.green, Thickness = 1, Transparency = 0.86, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = prompt})
	local cursor = new("Frame", {BackgroundColor3 = C.green, BorderSizePixel = 0, Size = UDim2.fromOffset(8, 15), LayoutOrder = 2, Parent = promptRow}, {corner(2)})

	local controls = new("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0, 80, 1, 0), Parent = header,
	}, {hlist(2, Enum.HorizontalAlignment.Right)})
	local function control(txt, order, hot)
		local b = new("TextButton", {
			AutoButtonColor = false, BackgroundColor3 = hot, BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.fromOffset(30, 22), FontFace = FONT, Text = txt, TextSize = 13, TextColor3 = C.dim,
			LayoutOrder = order, Parent = controls,
		}, {corner(5)})
		b.MouseEnter:Connect(function() tween(b, 0.12, {TextColor3 = hot, BackgroundTransparency = 0.9}) end)
		b.MouseLeave:Connect(function() tween(b, 0.12, {TextColor3 = C.dim, BackgroundTransparency = 1}) end)
		return b
	end
	local minimize = control("[_]", 1, C.green)
	local close = control("[x]", 2, C.red)
	minimize.MouseButton1Click:Connect(function() self:SetMinimized(not self.minimized) end)
	close.MouseButton1Click:Connect(function() self:Destroy() end)

	dashed(main, UDim2.fromOffset(12, 36), UDim2.new(1, -24, 0, 1))

	self.tabBar = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 45), Size = UDim2.new(1, -24, 0, 22), Parent = main}, {hlist(6)})
	self.body = new("Frame", {BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(12, 74), Size = UDim2.new(1, -24, 1, -106), Parent = main})

	local footer = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 30), Parent = main})
	dashed(footer, UDim2.fromOffset(12, 0), UDim2.new(1, -24, 0, 1))
	self.status = label({
		Text = "ready", TextColor3 = C.dimmer, TextSize = 12, Position = UDim2.fromOffset(14, 1),
		Size = UDim2.new(1, -150, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer,
	})
	self.hint = label({
		Text = "", TextColor3 = C.dimmer, TextSize = 12, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 1),
		Size = UDim2.new(0, 140, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Parent = footer,
	})
	self.footer = footer
	self:SetHideKey(self.hideKey)

	self.notifyHolder = new("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 300, 1, -32), Parent = gui,
	}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6)})})

	-- drag by the header
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, holder.Position
		end
	end)
	self:Track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	self:Track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	-- hide / show key
	self:Track(UserInputService.InputBegan:Connect(function(input)
		if self.listening or not self.hideKey or input.KeyCode ~= self.hideKey then return end
		if UserInputService:GetFocusedTextBox() then return end
		self:SetVisible(not self.visible)
	end))

	-- boot: pop in, type the prompt, blink the cursor
	tween(self.scale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
	task.spawn(function()
		local full = ("root@%s:~$"):format(self.name)
		for i = 1, #full do
			if not self.alive then return end
			prompt.Text = full:sub(1, i)
			task.wait(0.022)
		end
	end)
	task.spawn(function()
		while self.alive do
			cursor.BackgroundTransparency = 0
			task.wait(0.53)
			if not self.alive then break end
			cursor.BackgroundTransparency = 1
			task.wait(0.53)
		end
	end)

	if opts.SettingsTab ~= false then self:_buildSettings() end
	markVisited(game.JobId) -- server_hop won't send you straight back here
	task.spawn(function() self:_watchKicks() end) -- waits briefly for Roblox's prompt gui
	task.spawn(function() -- auto-save: write the slot whenever something changed
		while self.alive do
			task.wait(2)
			if self.alive and self.autoSave and self.dirty then self:SaveConfig() end
		end
	end)
	task.delay(1.5, function() -- after saved values are applied, so a saved "auto_reload off" is respected
		if self.alive then self:_queueReload() end
	end)

	return self
end

function Lib:Track(conn)
	if not self.alive then -- closed already (e.g. while something waited): don't keep it around
		pcall(function() conn:Disconnect() end)
		return conn
	end
	table.insert(self.conns, conn)
	return conn
end

function Lib:OnUnload(fn)
	table.insert(self.cleanups, fn)
end

function Lib:SetStatus(s)
	if self.alive then self.status.Text = s end
end

function Lib:SetHideKey(key)
	self.hideKey = key
	self.hint.Text = shortKey(key) .. " = hide"
end

function Lib:SetVisible(v)
	self.visible = v
	if v then
		self.holder.Visible = true
		self.scale.Scale = 0.94
		tween(self.scale, 0.22, {Scale = 1}, Enum.EasingStyle.Back)
	else
		local t = tween(self.scale, 0.12, {Scale = 0.94})
		t.Completed:Once(function()
			if not self.visible then self.holder.Visible = false end
		end)
	end
end

function Lib:SetMinimized(m)
	self.minimized = m
	if m then
		self.tabBar.Visible, self.body.Visible, self.footer.Visible = false, false, false
		tween(self.holder, 0.22, {Size = UDim2.fromOffset(self.width, 36)})
	else
		local t = tween(self.holder, 0.22, {Size = UDim2.fromOffset(self.width, self.height)})
		t.Completed:Once(function()
			if not self.minimized then
				self.tabBar.Visible, self.body.Visible, self.footer.Visible = true, true, true
			end
		end)
	end
end

local NOTIFY_TAGS = {
	ok = {" ok ", C.green}, info = {"info", C.dim}, warn = {"warn", C.amber}, err = {"fail", C.red},
}

function Lib:Notify(msg, kind, duration)
	if not self.alive or not self.notifyOn then return end
	local tag = NOTIFY_TAGS[kind or "ok"] or NOTIFY_TAGS.ok
	local slot = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Parent = self.notifyHolder})
	local card = new("Frame", {
		BackgroundColor3 = C.bg, BorderSizePixel = 0, Position = UDim2.fromOffset(330, 0), Size = UDim2.fromScale(1, 1), Parent = slot,
	}, {corner(8), stroke(C.line, 1), padding(0, 10, 0, 10), hlist(8)})
	label({Text = "[" .. tag[1] .. "]", FontFace = FONT_BOLD, TextColor3 = tag[2], TextSize = 12, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 1, Parent = card})
	label({Text = msg, TextSize = 12, Size = UDim2.new(1, -60, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Parent = card})
	tween(card, 0.3, {Position = UDim2.fromOffset(0, 0)})
	task.delay(duration or 3.5, function()
		if not slot.Parent then return end
		local t = tween(card, 0.25, {Position = UDim2.fromOffset(330, 0)}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		t.Completed:Wait()
		slot:Destroy()
	end)
end

function Lib:Tab(name)
	return self:_newTab(name, false)
end

function Lib:_newTab(name, isSettings)
	local tab = setmetatable({lib = self, name = name, order = 0, isSettings = isSettings}, Tab)
	local btn = new("TextButton", {
		AutoButtonColor = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22),
		BackgroundColor3 = C.green, BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = FONT,
		Text = name, TextSize = 12, TextColor3 = C.dim, LayoutOrder = isSettings and 1000 or (#self.tabs + 1),
		Parent = self.tabBar,
	}, {corner(5), padding(0, 9, 0, 9)})
	local page = new("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.dim,
		ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = self.body,
	}, {
		new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}),
		padding(2, 8, 6, 0),
	})
	tab.btn, tab.page = btn, page
	btn.MouseButton1Click:Connect(function() self:SelectTab(tab) end)
	btn.MouseEnter:Connect(function() if self.current ~= tab then tween(btn, 0.12, {TextColor3 = C.text}) end end)
	btn.MouseLeave:Connect(function() if self.current ~= tab then tween(btn, 0.12, {TextColor3 = C.dim}) end end)
	table.insert(self.tabs, tab)
	-- settings is built first but sits last; the script's first tab is the one that opens
	if not self.current or (not isSettings and self.current.isSettings and not self.userTabShown) then
		if not isSettings then self.userTabShown = true end
		self:SelectTab(tab)
	end
	return tab
end

function Lib:SelectTab(tab)
	if self.current == tab then return end
	local old = self.current
	self.current = tab
	if old then
		old.page.Visible = false
		tween(old.btn, 0.15, {BackgroundTransparency = 1, TextColor3 = C.dim})
	end
	tab.page.Visible = true
	tab.page.CanvasPosition = Vector2.zero
	tab.page.Position = UDim2.fromOffset(0, 8)
	tween(tab.page, 0.22, {Position = UDim2.new()})
	tween(tab.btn, 0.15, {BackgroundTransparency = 0, TextColor3 = C.bg})
end

function Lib:Destroy()
	if not self.alive then return end
	self.alive = false
	for _, fn in ipairs(self.cleanups) do pcall(fn) end
	for _, c in ipairs(self.conns) do pcall(function() c:Disconnect() end) end
	table.clear(self.conns)
	pcall(function() self.gui:Destroy() end)
	if genv.__phosphor == self then genv.__phosphor = nil end
end

---------------------------------------------------------------- configs

function Lib:_path(slot) return ("%s/%s_%d.json"):format(self.configDir, self.configName, slot or self.slot) end
function Lib:_slotFile() return ("%s/%s_slot.txt"):format(self.configDir, self.configName) end
function Lib:_markDirty() self.dirty = true end

-- every Toggle / Slider / Keybind lands here; a saved value is applied right after the element exists
function Lib:_register(o, tab, api, kind)
	if o.Flag == false then return end
	local flag = o.Flag or (tab.name .. "/" .. o.Name)
	self.flags[flag] = {api = api, kind = kind}
	local saved = self.loadedConfig and self.loadedConfig[flag]
	if saved ~= nil then
		task.defer(function()
			if self.alive then self:_applyValue(flag, saved) end
		end)
	end
end

function Lib:_applyValue(flag, v)
	local entry = self.flags[flag]
	if not entry then return end
	local api, kind = entry.api, entry.kind
	if kind == "toggle" and type(v) == "boolean" then
		if api:Get() ~= v then api:Set(v) end
	elseif kind == "slider" and type(v) == "number" then
		if api:Get() ~= v then api:Set(v) end
	elseif kind == "keybind" and type(v) == "string" then
		local key
		if v ~= "none" then
			local ok, k = pcall(function() return Enum.KeyCode[v] end)
			if ok then key = k end
		end
		if api:Get() ~= key then api:Set(key) end
	end
end

function Lib:_collect()
	local out = {}
	for flag, e in pairs(self.flags) do
		local v = e.api:Get()
		if e.kind == "keybind" then v = v and v.Name or "none" end
		out[flag] = v
	end
	return out
end

function Lib:SaveConfig()
	local ok = writeText(self.configDir, self:_path(), HttpService:JSONEncode(self:_collect()))
	if ok then self.dirty = false end
	return ok
end

function Lib:LoadConfig()
	local data = readJSON(self:_path())
	if not data then return false end
	self.loadedConfig = data
	for flag, v in pairs(data) do self:_applyValue(flag, v) end
	self.dirty = false
	return true
end

function Lib:SetSlot(n)
	n = math.clamp(math.floor(n), 1, 5)
	if n == self.slot then return end
	self.slot = n
	writeText(self.configDir, self:_slotFile(), tostring(n))
	if readJSON(self:_path()) then
		self:LoadConfig()
		self:Notify(("loaded slot %d"):format(n), "ok")
	else
		self:SaveConfig()
		self:Notify(("slot %d was empty, saved your current setup to it"):format(n), "info")
	end
end

function Lib:_queueReload()
	-- one queued reload per server for each hub (keyed by config name, so hubs don't block each other)
	local flags = genv.__phosphorQueuedFor or {}
	genv.__phosphorQueuedFor = flags
	if self.queued or flags[self.configName] then return end
	if not (self.reloadCode and self.autoReload and queueTeleport and canFiles()) then return end
	local boot = ("%s/%s_boot.lua"):format(self.configDir, self.configName)
	local source = table.concat({
		"local RELOAD = [==========[" .. self.reloadCode .. "]==========]",
		("local SLOT_FILE, CFG_PREFIX, BOOT, CONFIG = %q, %q, %q, %q"):format(
			self:_slotFile(), ("%s/%s_"):format(self.configDir, self.configName), boot, self.configName),
		("local GAME_ID = %d"):format(game.GameId), -- reload only in this game
		BOOT_BODY,
	}, "\n")
	if writeText(self.configDir, boot, source) and pcall(queueTeleport, ("loadstring(readfile(%q))()"):format(boot)) then
		self.queued = true
		flags[self.configName] = true
	end
end

---------------------------------------------------------------- server tools

-- back into this server; alone in it, it closes as you leave, so then a fresh one of the same place
function Lib:Rejoin()
	self:Notify("rejoining...", "info")
	local ok, err = pcall(function()
		if #Players:GetPlayers() <= 1 or game.PrivateServerId ~= "" then
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end)
	if not ok then self:Notify("rejoin failed: " .. tostring(err), "err") end
end

-- another public server: the emptiest ones with room you haven't been in for 30 minutes,
-- trying the next one when a teleport fails
function Lib:ServerHop()
	if self._hopping then return end
	self._hopping = true
	self:Notify("looking for another server...", "info")
	task.spawn(function()
		local placeId, visited = game.PlaceId, visitedServers()
		visited[game.JobId] = true
		local found, cursor = {}, nil
		for _ = 1, 4 do -- up to 400 servers, emptiest first
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"):format(placeId)
			if cursor then url ..= "&cursor=" .. HttpService:UrlEncode(cursor) end
			local ok, body = pcall(game.HttpGet, game, url)
			local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
			if not (ok and okJ and type(data) == "table") then break end
			for _, s in ipairs(data.data or {}) do
				if type(s) == "table" and type(s.id) == "string" and not visited[s.id]
					and (tonumber(s.playing) or 0) < (tonumber(s.maxPlayers) or 0) then
					table.insert(found, s)
				end
			end
			cursor = data.nextPageCursor
			if not cursor or #found >= 25 then break end
		end
		if #found == 0 then
			self._hopping = false
			self:Notify("no other server with room found", "warn")
			return
		end
		table.sort(found, function(a, b) return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0) end)
		local failed = false
		local conn = TeleportService.TeleportInitFailed:Connect(function(player)
			if player == LocalPlayer then failed = true end
		end)
		for i = 1, math.min(4, #found) do
			local s = found[i]
			failed = false
			markVisited(s.id)
			self:Notify(("joining a server with %d/%d players"):format(tonumber(s.playing) or 0, tonumber(s.maxPlayers) or 0), "info")
			pcall(function() TeleportService:TeleportToPlaceInstance(placeId, s.id, LocalPlayer) end)
			local t = os.clock()
			while not failed and os.clock() - t < 8 do task.wait(0.25) end
			if not failed then break end -- on our way out
		end
		conn:Disconnect()
		self._hopping = false
	end)
end

-- auto_rejoin: a kick or a lost connection shows Roblox's error prompt; join the game again from there
function Lib:_watchKicks()
	local function onError()
		if not (self.alive and self.autoRejoin) then return end
		if self._rejoinAt and os.clock() - self._rejoinAt < 15 then return end -- one try every 15 s
		self._rejoinAt = os.clock()
		task.delay(2, function()
			pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		end)
	end
	self:Track(GuiService.ErrorMessageChanged:Connect(function()
		local ok, msg = pcall(function() return GuiService:GetErrorMessage() end)
		if ok and msg == "" then return end -- the prompt went away again
		onError()
	end))
	pcall(function() -- the error prompt itself, as a second signal
		local overlay = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 5):WaitForChild("promptOverlay", 5)
		self:Track(overlay.ChildAdded:Connect(function(child)
			if child.Name == "ErrorPrompt" then onError() end
		end))
	end)
end

function Lib:_buildSettings()
	local s = self:_newTab("settings", true)
	self.settingsTab = s

	s:Section("interface")
	s:Keybind({Name = "hide_key", Default = self.hideKey, Callback = function(key)
		self:SetHideKey(key)
		self:Notify("hide_key = " .. shortKey(key), "info")
	end})
	s:Toggle({Name = "notifications", Default = true, Callback = function(on) self.notifyOn = on end})

	if canFiles() then
		s:Section("config")
		local token = 0
		s:Slider({Name = "slot", Desc = "5 separate setups", Min = 1, Max = 5, Default = self.slot, Flag = false, Callback = function(v)
			token += 1
			local mine = token
			task.delay(0.4, function() -- let the slider settle before switching
				if mine == token and self.alive then self:SetSlot(v) end
			end)
		end})
		s:Toggle({Name = "auto_save", Desc = "saves every change to this slot", Default = true, Callback = function(on)
			self.autoSave = on
		end})
		if self.reloadCode then
			s:Toggle({Name = "auto_reload", Desc = "comes back after teleports", Default = true, Callback = function(on)
				self.autoReload = on
				if on then self:_queueReload() end
			end})
		end
		s:Button({Name = "save_config", Hint = "[save now]", Callback = function()
			if self:SaveConfig() then self:Notify("saved to slot " .. self.slot, "ok") else self:Notify("couldn't write the config file", "err") end
		end})
		s:Button({Name = "load_config", Hint = "[load slot]", Callback = function()
			if self:LoadConfig() then self:Notify("loaded slot " .. self.slot, "ok") else self:Notify("slot " .. self.slot .. " is empty", "warn") end
		end})
	end

	s:Section("server")
	s:Button({Name = "rejoin", Hint = "[same server]", Callback = function() self:Rejoin() end})
	s:Button({Name = "server_hop", Hint = "[emptiest server]", Callback = function() self:ServerHop() end})
	s:Toggle({Name = "auto_rejoin", Desc = "joins again after a kick or disconnect", Default = false, Callback = function(on)
		self.autoRejoin = on
	end})

	s:Section("session")
	s:Button({Name = "unload", Hint = "[remove gui]", Callback = function() self:Destroy() end})
	local execName, execVersion = "unknown", ""
	pcall(function() execName, execVersion = identifyexecutor() end)
	s:Label(("%s v%s · %s %s"):format(self.name, Library.Version, tostring(execName):lower(), tostring(execVersion or "")))
end


---------------------------------------------------------------- elements

function Tab:_row(height)
	self.order += 1
	local row = new("TextButton", {
		AutoButtonColor = false, Text = "", BackgroundColor3 = C.green, BackgroundTransparency = 1,
		BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, height or 28), LayoutOrder = self.order, Parent = self.page,
	}, {corner(6)})
	row.MouseEnter:Connect(function() tween(row, 0.12, {BackgroundTransparency = 0.93}) end)
	row.MouseLeave:Connect(function() tween(row, 0.12, {BackgroundTransparency = 1}) end)
	return row
end

-- name + optional "# comment" laid out side by side
local function rowText(row, x, rightReserve, name, desc)
	local holder = new("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + rightReserve), 1, 0),
		ClipsDescendants = true, Parent = row,
	}, {hlist(10)})
	label({Text = name, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 1, Parent = holder})
	if desc then
		label({Text = "# " .. desc, TextColor3 = C.dimmer, TextSize = 12, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 2, Parent = holder})
	end
	return holder
end

function Tab:Section(name)
	self.order += 1
	local f = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = self.order, Parent = self.page})
	new("Frame", {BackgroundColor3 = C.line, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 16), Size = UDim2.new(1, 0, 0, 1), Parent = f})
	label({
		Text = "-- " .. name .. " ", TextColor3 = C.dim, TextSize = 12, AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0, BackgroundColor3 = C.bg, Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(0, 16), Parent = f,
	})
end

function Tab:Label(text)
	self.order += 1
	local l = label({
		Text = text, TextColor3 = C.dimmer, TextSize = 12, Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = self.order, Parent = self.page,
	})
	padding(0, 0, 0, 8).Parent = l
	return l
end

function Tab:Toggle(o)
	local lib = self.lib
	local state = o.Default and true or false
	local row = self:_row(28)

	local box = new("Frame", {
		BackgroundColor3 = C.bg, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(12, 12), Parent = row,
	}, {corner(3)})
	local boxStroke = stroke(C.dim, 1)
	boxStroke.Parent = box
	local fill = new("Frame", {
		BackgroundColor3 = C.green, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), Parent = box,
	}, {corner(2)})
	rowText(row, 28, 60, o.Name, o.Desc)
	local st = label({
		Text = "OFF", FontFace = FONT_BOLD, TextSize = 12, TextColor3 = C.dim, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 16), TextXAlignment = Enum.TextXAlignment.Right, Parent = row,
	})

	local api = {}
	local function render(animate)
		local t = animate and 0.15 or 0
		tween(fill, t, {BackgroundTransparency = state and 0 or 1, Size = state and UDim2.fromOffset(6, 6) or UDim2.fromOffset(2, 2)})
		tween(boxStroke, t, {Color = state and C.green or C.dim})
		tween(st, t, {TextColor3 = state and C.green or C.dim})
		st.Text = state and "ON" or "OFF"
	end
	function api:Set(v, silent)
		state = v and true or false
		render(true)
		lib:_markDirty()
		if not silent and o.Callback then task.spawn(o.Callback, state) end
	end
	function api:Get() return state end
	row.MouseButton1Click:Connect(function() api:Set(not state) end)
	render(false)
	lib:_register(o, self, api, "toggle")
	return api
end

function Tab:Slider(o)
	local lib = self.lib
	local min, max, step = o.Min, o.Max, o.Step or 1
	local default = math.clamp(o.Default or min, min, max)
	local value = default
	local dragging, hovering = false, false

	local row = self:_row(48)

	-- top line: name, comment, editable value
	local top = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), Parent = row})
	rowText(top, 8, 110, o.Name, o.Desc)
	local valueGroup = new("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0, 100, 1, 0), Parent = top,
	}, {hlist(0, Enum.HorizontalAlignment.Right)})
	local box = new("TextBox", {
		BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, FontFace = FONT_BOLD, TextSize = 12,
		TextColor3 = C.green, Text = "", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16),
		TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 1, Parent = valueGroup,
	}, {padding(0, 0, 0, 8)})
	label({
		Text = " /" .. tostring(max), TextColor3 = C.dimmer, TextSize = 12, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 16), LayoutOrder = 2, Parent = valueGroup,
	})

	-- track: full-width hit area, filled bar, ruler ticks, block-cursor handle
	local hit = new("TextButton", {
		AutoButtonColor = false, Text = "", BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromOffset(8, 24), Size = UDim2.new(1, -18, 0, 22), Parent = row,
	})
	local track = new("Frame", {
		BackgroundColor3 = C.off, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 4), Parent = hit,
	}, {corner(2)})
	for i = 0, 10 do
		new("Frame", {
			BackgroundColor3 = C.line, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(i / 10, 0, 1, 3), Size = UDim2.fromOffset(1, (i % 5 == 0) and 4 or 2), Parent = track,
		})
	end
	local fill = new("Frame", {BackgroundColor3 = C.green, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = track}, {
		corner(2),
		new("UIGradient", {Color = ColorSequence.new(C.dim, C.green)}),
	})
	local knob = new("Frame", {
		BackgroundColor3 = C.green, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(6, 14), ZIndex = 2, Parent = track,
	}, {corner(2)})
	local glow = stroke(C.green, 3, 1)
	glow.Parent = knob

	local function render(instant)
		local a = (value - min) / (max - min)
		local t = instant and 0 or 0.08
		tween(fill, t, {Size = UDim2.fromScale(a, 1)}, Enum.EasingStyle.Quad)
		tween(knob, t, {Position = UDim2.fromScale(a, 0.5)}, Enum.EasingStyle.Quad)
		if not box:IsFocused() then box.Text = tostring(value) end
	end
	local function look()
		local big = dragging or hovering
		tween(knob, 0.12, {Size = big and UDim2.fromOffset(8, 16) or UDim2.fromOffset(6, 14)})
		tween(glow, 0.12, {Transparency = dragging and 0.55 or 1})
		tween(track, 0.12, {BackgroundColor3 = big and Color3.fromRGB(28, 54, 38) or C.off})
		tween(box, 0.12, {TextColor3 = dragging and Color3.fromRGB(228, 255, 236) or C.green})
	end

	local api = {}
	function api:Set(v, silent, instant)
		v = math.clamp(tonumber(v) or value, min, max)
		v = min + math.floor((v - min) / step + 0.5) * step
		if step < 1 then v = tonumber(("%.2f"):format(v)) end
		v = math.clamp(v, min, max)
		if v == value then render(instant) return end
		value = v
		render(instant)
		lib:_markDirty()
		if not silent and o.Callback then task.spawn(o.Callback, value) end
	end
	function api:Get() return value end
	function api:Reset() api:Set(default) end

	local function fromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		api:Set(min + a * (max - min))
	end
	hit.MouseButton1Down:Connect(function(x)
		dragging = true
		look()
		fromX(x)
	end)
	hit.MouseButton2Click:Connect(function() api:Reset() end) -- right-click: back to default
	hit.MouseEnter:Connect(function() hovering = true look() end)
	hit.MouseLeave:Connect(function() hovering = false look() end)
	lib:Track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end))
	lib:Track(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			look()
		end
	end))

	box.Focused:Connect(function()
		box.CursorPosition = #box.Text + 1
		box.SelectionStart = 1
	end)
	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then api:Set(n) else render(true) end
	end)

	render(true)
	lib:_register(o, self, api, "slider")
	return api
end

function Tab:Button(o)
	local row = self:_row(28)
	label({Text = "> " .. o.Name, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -110, 1, 0), Parent = row})
	label({
		Text = o.Hint or "[enter]", TextColor3 = C.dimmer, TextSize = 12, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 100, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Parent = row,
	})
	row.MouseButton1Click:Connect(function()
		row.BackgroundTransparency = 0.72
		tween(row, 0.35, {BackgroundTransparency = 0.93})
		if o.Callback then task.spawn(o.Callback) end
	end)
end

function Tab:Keybind(o)
	local lib = self.lib
	local key = o.Default
	local listening = false
	local row = self:_row(28)
	rowText(row, 8, 140, o.Name, o.Desc)
	local chip = label({
		Text = "", FontFace = FONT_BOLD, TextSize = 12, TextColor3 = C.green, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(130, 16), TextXAlignment = Enum.TextXAlignment.Right, Parent = row,
	})
	local function render()
		chip.Text = listening and "[ press a key ]" or ("[" .. shortKey(key) .. "]")
		chip.TextColor3 = listening and C.amber or C.green
	end

	local api = {}
	function api:Set(k, silent)
		key = k
		render()
		lib:_markDirty()
		if not silent and o.Callback then task.spawn(o.Callback, key) end
	end
	function api:Get() return key end

	row.MouseButton1Click:Connect(function()
		if listening then return end
		listening, lib.listening = true, true
		render()
	end)
	lib:Track(UserInputService.InputBegan:Connect(function(input)
		if not listening or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		listening = false
		task.delay(0.05, function() lib.listening = false end)
		if input.KeyCode == Enum.KeyCode.Escape then
			render()
		elseif input.KeyCode == Enum.KeyCode.Backspace and o.AllowNone then
			api:Set(nil)
		else
			api:Set(input.KeyCode)
		end
	end))
	render()
	lib:_register(o, self, api, "keybind")
	return api
end

---------------------------------------------------------------- public api

function Library:CreateWindow(opts)
	return Lib.new(opts)
end

Library.KeyName = shortKey -- Enum.KeyCode -> short name, e.g. RightShift -> "rshift"

return Library