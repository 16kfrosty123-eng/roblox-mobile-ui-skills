-- Space audit for the mobile-ui-scale skill. Run once in the Client (execute_luau) to define _G.spaceAudit,
-- then call _G.spaceAudit(desktopSnap, extraIgnore) in each state. Pieces are chosen like part 1 of mobile-ui-check's scan.lua.
-- Screen y = AbsolutePosition.Y + GetGuiInset().Y (AbsolutePosition y 0 sits under the top bar).
local MIN_GAP = 8        -- px between unrelated pieces and from the edges
local COVER_MAX = 0.20   -- HUD share of the viewport
local MODAL_FRAC = 0.25  -- a piece this big (share of the viewport) counts as a modal, not HUD
local MODAL_MAX = 0.84   -- modal share of safe width / height
local PARITY = 1.35      -- phone size vs desktop size, per piece
local IGNORE = { "Thumbstick", "TouchGui", "Backdrop" }

_G.spaceAudit = function(base, extraIgnore)
	local p = game.Players.LocalPlayer
	local vp = workspace.CurrentCamera.ViewportSize
	local gy = game:GetService("GuiService"):GetGuiInset().Y
	local skip = table.clone(IGNORE)
	for _, k in ipairs(extraIgnore or {}) do table.insert(skip, k) end

	local function ignored(o)
		local n = o:GetFullName()
		for _, k in ipairs(skip) do if n:find(k, 1, true) then return true end end
		return false
	end
	local function vis(o)
		local x = o
		while x and not x:IsA("LayerCollector") do
			if x:IsA("GuiObject") and not x.Visible then return false end
			x = x.Parent
		end
		return x and x.Enabled
	end
	local function container(o)
		if o:IsA("LayerCollector") or not o:IsA("GuiObject") then return true end
		local s = o.AbsoluteSize
		return (o:IsA("Frame") or o:IsA("ScrollingFrame")) and o.BackgroundTransparency >= 1 and s.X >= vp.X * 0.5 and s.Y >= vp.Y * 0.5
	end
	local function lit(d)
		return d.BackgroundTransparency < 1
			or ((d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 1)
			or ((d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and d.ImageTransparency < 1)
	end
	local function shows(o)
		if lit(o) then return true end
		for _, d in ipairs(o:GetDescendants()) do
			if d:IsA("GuiObject") and vis(d) and lit(d) then return true end
		end
		return false
	end
	local function pct(x) return math.floor(x * 1000 + 0.5) / 10 end

	-- collect pieces: {o, name, x1, y1, x2, y2} in screen pixels
	local hud, modals = {}, {}
	for _, g in ipairs(p.PlayerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g.Enabled then
			for _, o in ipairs(g:GetDescendants()) do
				-- skip GUI inside a SurfaceGui or BillboardGui: its coordinates aren't screen pixels
				if o:IsA("GuiObject") and o:FindFirstAncestorWhichIsA("LayerCollector") == g and vis(o) and not ignored(o)
					and container(o.Parent) and not container(o) and o.AbsoluteSize.X > 2 and shows(o) then
					local a, s = o.AbsolutePosition, o.AbsoluteSize
					local r = { o = o, name = o:GetFullName():match("PlayerGui%.(.*)"), x1 = a.X, y1 = a.Y + gy, x2 = a.X + s.X, y2 = a.Y + gy + s.Y }
					if r.x1 < vp.X and r.x2 > 0 and r.y1 < vp.Y and r.y2 > 0 then
						table.insert(s.X * s.Y >= MODAL_FRAC * vp.X * vp.Y and modals or hud, r)
					end
				end
			end
		end
	end

	-- coverage: union area of the HUD pieces clipped to the viewport (sweep over y bands)
	local clipped, ys = {}, {}
	for _, r in ipairs(hud) do
		local c = { x1 = math.max(0, r.x1), x2 = math.min(vp.X, r.x2), y1 = math.max(0, r.y1), y2 = math.min(vp.Y, r.y2) }
		table.insert(clipped, c)
		ys[c.y1], ys[c.y2] = true, true
	end
	local bands = {}
	for y in pairs(ys) do table.insert(bands, y) end
	table.sort(bands)
	local area = 0
	for i = 1, #bands - 1 do
		local inBand = {}
		for _, c in ipairs(clipped) do if c.y1 <= bands[i] and c.y2 >= bands[i + 1] then table.insert(inBand, c) end end
		table.sort(inBand, function(a, b) return a.x1 < b.x1 end)
		local w, right = 0, -math.huge
		for _, c in ipairs(inBand) do
			if c.x2 > right then w += c.x2 - math.max(c.x1, right) right = c.x2 end
		end
		area += w * (bands[i + 1] - bands[i])
	end
	local coverage = area / (vp.X * vp.Y)

	local center, tight, edges, bloated, snap, modalOut = {}, {}, {}, {}, {}, {}
	local cx1, cx2, cy1, cy2 = vp.X * 0.25, vp.X * 0.75, vp.Y * 0.25, vp.Y * 0.75
	for _, r in ipairs(hud) do
		-- open centre: the middle 50% x 50%
		if math.min(r.x2, cx2) - math.max(r.x1, cx1) > 1 and math.min(r.y2, cy2) - math.max(r.y1, cy1) > 1 then
			table.insert(center, r.name)
		end
		-- edges: 0 to MIN_GAP px from a safe edge (below the top bar); negative means off-screen, which mobile-ui-check reports
		local e = math.min(r.x1, r.y1 - gy, vp.X - r.x2, vp.Y - r.y2)
		if e >= 0 and e < MIN_GAP then table.insert(edges, string.format("%.0fpx %s", e, r.name)) end
		-- parity against the desktop snapshot
		local w, h = (r.x2 - r.x1) / vp.X, (r.y2 - r.y1) / vp.Y
		snap[r.name] = { w = w, h = h }
		local b = base and base[r.name]
		if b and (w / b.w > PARITY or h / b.h > PARITY) then
			table.insert(bloated, string.format("%s w %.2fx h %.2fx", r.name, w / b.w, h / b.h))
		end
	end
	-- breathing room: gap between pieces with different parents (siblings in one layout are meant to sit close)
	for i = 1, #hud do
		for j = i + 1, #hud do
			local a, b = hud[i], hud[j]
			if a.o.Parent ~= b.o.Parent and not (a.o:IsDescendantOf(b.o) or b.o:IsDescendantOf(a.o)) then
				local dx = math.max(a.x1 - b.x2, b.x1 - a.x2)
				local dy = math.max(a.y1 - b.y2, b.y1 - a.y2)
				local gap = (dx >= 0 and dy >= 0) and math.sqrt(dx * dx + dy * dy) or math.max(dx, dy)
				if gap >= 0 and gap < MIN_GAP then table.insert(tight, string.format("%.0fpx %s | %s", gap, a.name, b.name)) end
			end
		end
	end
	-- modals: share of safe width and height (height without the top bar)
	for _, r in ipairs(modals) do
		local w, h = (r.x2 - r.x1) / vp.X, (r.y2 - r.y1) / (vp.Y - gy)
		table.insert(modalOut, string.format("%s %s%% x %s%% %s", r.name, pct(w), pct(h), (w > MODAL_MAX or h > MODAL_MAX) and "OVER" or "ok"))
	end

	return {
		vp = tostring(vp),
		coverage = pct(coverage) .. "%" .. (coverage > COVER_MAX and " OVER" or " ok"),
		center = center, tight = tight, edges = edges, bloated = bloated, modals = modalOut,
		snap = snap, -- pass this to the phone runs as desktopSnap (duplicate names keep the last piece)
	}
end
return "spaceAudit ready"
