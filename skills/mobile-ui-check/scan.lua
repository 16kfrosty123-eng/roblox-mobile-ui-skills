-- Part 1. Run in the Client. Lists the top-level visible UI pieces (w) and every pair that overlaps by more than 1 px.
local p = game.Players.LocalPlayer
local vp = workspace.CurrentCamera.ViewportSize
local function vis(o) local x=o while x and not x:IsA("LayerCollector") do if x:IsA("GuiObject") and not x.Visible then return false end x=x.Parent end return x and x.Enabled end
local function container(o) if o:IsA("LayerCollector") or not o:IsA("GuiObject") then return true end local s=o.AbsoluteSize return (o:IsA("Frame") or o:IsA("ScrollingFrame")) and o.BackgroundTransparency>=1 and s.X>=vp.X*0.5 and s.Y>=vp.Y*0.5 end
local function lit(d) return d.BackgroundTransparency<1 or ((d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text~="" and d.TextTransparency<1) or ((d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image~="" and d.ImageTransparency<1) end
local function shows(o)
	if o.Name:find("DynamicThumbstick") then return false end
	if lit(o) then return true end
	for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible and lit(d) then return true end end
	return false
end
local w = {}
for _,g in ipairs(p.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled then
	for _,o in ipairs(g:GetDescendants()) do
		if o:IsA("GuiObject") and container(o.Parent) and not container(o) and vis(o) and o.AbsoluteSize.X>2 and shows(o) then
			local a,s = o.AbsolutePosition,o.AbsoluteSize
			if a.X<vp.X and a.X+s.X>0 and a.Y<vp.Y and a.Y+s.Y>-58 then table.insert(w,o) end
		end
	end
end end
local clash = {}
for i=1,#w do for j=i+1,#w do local a,b=w[i],w[j]
	if not (a:IsDescendantOf(b) or b:IsDescendantOf(a)) then
		local ox=math.min(a.AbsolutePosition.X+a.AbsoluteSize.X,b.AbsolutePosition.X+b.AbsoluteSize.X)-math.max(a.AbsolutePosition.X,b.AbsolutePosition.X)
		local oy=math.min(a.AbsolutePosition.Y+a.AbsoluteSize.Y,b.AbsolutePosition.Y+b.AbsoluteSize.Y)-math.max(a.AbsolutePosition.Y,b.AbsolutePosition.Y)
		if ox>1 and oy>1 then table.insert(clash, a:GetFullName().." x "..b:GetFullName()) end
	end
end end
_G.uiScanPieces = w
return clash

-- ===== Part 2: a separate Client run, straight after part 1 in the same state. =====
-- Drawn check: every piece must be hit at its own centre.
-- A piece it lists is not drawn where it reports: find it in a screenshot, then every script that writes its Position.
-- False positive: a piece whose centre is clipped by a parent ClipsDescendants.
local p = game.Players.LocalPlayer
local w = _G.uiScanPieces
local stale = {}
for _,o in ipairs(w) do
	local c = o.AbsolutePosition + o.AbsoluteSize/2
	if not table.find(p.PlayerGui:GetGuiObjectsAtPosition(c.X, c.Y), o) then table.insert(stale, o:GetFullName()) end
end
print(#stale .. " not drawn where they report:\n" .. table.concat(stale, "\n"))
