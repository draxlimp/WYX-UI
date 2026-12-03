local UI=require(script.Parent.Parent.utils.UI)
local Scope=require(script.Parent.Parent.utils.Scope)
local Motion=require(script.Parent.Parent.animations.Motion)
local Royal=require(script.Parent.Parent.themes.Royal)
local Gesture=require(script.Parent.Parent.utils.Gesture)
local Portrait=require(script.Parent.Parent.components.Portrait)
local Icon=require(script.Parent.Parent.components.Icon)
local Controls=require(script.Parent.Parent.components.Controls)
local Mascot=require(script.Parent.Mascot)
local Startup=require(script.Parent.Startup)
local Overlay=require(script.Parent.Overlay)
local Dashboard=require(script.Parent.Dashboard)
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local RunService=game:GetService('RunService')
local Window={}; Window.__index=Window
local Tab={}; Tab.__index=Tab
local Section={}; Section.__index=Section
for name,fn in pairs(Controls) do Section[name]=fn; Tab[name]=function(self,o) if not self.defaultSection then self.defaultSection=self:CreateSection({Name='GERAL'}) end; return fn(self.defaultSection,o) end end
function Window.new(o)
    o=o or {}; assert(RunService:IsClient(),'WYX deve ser carregada por um LocalScript')
    local w=setmetatable({Theme=table.clone(Royal),scope=Scope.new(),bindings=setmetatable({},{__mode='k'}),tabs={},settings=o.Settings or {},ready=false},Window)
    w.iconAtlas=o.IconAtlas
    w.toggleKey=o.ToggleKey or Enum.KeyCode.RightShift; w.overlayKey=o.OverlayKey or Enum.KeyCode.F8; w.motion=Motion.new(o.AnimationScale); w.scope:Add(w.motion)
    for k,v in pairs(o.Theme or {}) do if w.Theme[k] and typeof(v)=='Color3' then w.Theme[k]=v end end
    w.gui=w.scope:Add(UI.New('ScreenGui',o.Parent or Players.LocalPlayer:WaitForChild('PlayerGui'),{Name='WYX_UI',ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=o.DisplayOrder or 20}))
    w.viewport=UI.New('Frame',w.gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
    w.root=UI.Panel(w,w.viewport,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(680,445),Visible=false,ClipsDescendants=true},'Base'); UI.Stroke(w,w.root)
    local header=UI.Panel(w,w.root,{Size=UDim2.new(1,0,0,44),Active=true},'Base')
    local mark=Mascot.Create(w,header,30); mark.Position=UDim2.fromOffset(9,7)
    local close=UI.Button(w,header,'×',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.fromOffset(25,25),TextSize=17})
    local minimize=UI.Button(w,header,'−',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-34,.5,0),Size=UDim2.fromOffset(25,25),TextSize=17})
    local tag=UI.Text(w,header,'wyx.ui   ●',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-66,.5,0),Size=UDim2.fromOffset(89,24),TextSize=10,TextXAlignment=Enum.TextXAlignment.Right},'Muted')
    w.headerFPS=UI.Text(w,header,'-- fps',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-162,.5,0),Size=UDim2.fromOffset(54,24),TextSize=10,TextXAlignment=Enum.TextXAlignment.Right},'Muted')
    w.nav=UI.New('ScrollingFrame',header,{Position=UDim2.fromOffset(44,5),Size=UDim2.new(1,-270,0,34),BorderSizePixel=0,BackgroundTransparency=1,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ScrollingDirection=Enum.ScrollingDirection.X,ScrollBarThickness=0}); local navLayout=UI.List(w.nav,5); navLayout.FillDirection=Enum.FillDirection.Horizontal
    w.content=UI.New('Frame',w.root,{Position=UDim2.fromOffset(12,50),Size=UDim2.new(1,-24,1,-62),BackgroundTransparency=1,ClipsDescendants=true})
    w.search=UI.Box(w,w.content,'',{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,30),PlaceholderText='Pesquisar nesta aba...'})
    w.pages=UI.New('Frame',w.content,{Position=UDim2.fromOffset(0,38),Size=UDim2.new(1,0,1,-38),BackgroundTransparency=1,ClipsDescendants=true})
    local handle=UI.Button(w,w.root,'◢',{AnchorPoint=Vector2.new(1,1),Position=UDim2.fromScale(1,1),Size=UDim2.fromOffset(16,16),TextSize=12,ZIndex=5})
    local restore=UI.Button(w,w.viewport,'WYX  +',{AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,12,1,-12),Size=UDim2.fromOffset(88,34),Visible=false},nil,'Accent')
    w.restore=restore
    local desired=o.Size or Vector2.new(680,445); local position=Vector2.new(.5,.5); local actual
    local function fit()
        local screen=w.viewport.AbsoluteSize; if screen.X<1 or screen.Y<1 then return end
        local stacked=w.overlay and w.overlay.Visible and screen.Y>=180 and screen.X < desired.X+550
        local top=stacked and 92 or 0
        local availableHeight=screen.Y-top
        local x=math.clamp(desired.X,math.min(320,math.max(1,screen.X-12)),math.max(1,screen.X-12)); local y=math.clamp(desired.Y,math.min(240,math.max(1,availableHeight-12)),math.max(1,availableHeight-12))
        actual=Vector2.new(x,y); w.root.Size=UDim2.fromOffset(x,y)
        local cx=math.clamp(position.X*screen.X,x/2,screen.X-x/2); local cy=math.clamp(position.Y*screen.Y,top+y/2,screen.Y-y/2)
        w.root.Position=UDim2.fromOffset(cx,cy); local narrow=x<530
        w.nav.Size=UDim2.new(1,narrow and -112 or -270,0,34); tag.Visible=not narrow; w.headerFPS.Visible=not narrow
    end
    w.scope:Connect(w.viewport:GetPropertyChangedSignal('AbsoluteSize'),fit)
    -- Wait for layout if AbsoluteSize is not yet populated.
    w.scope:Add(task.defer(fit))
    Gesture.Bind(w.scope,header,function() return Vector2.new(w.root.Position.X.Offset,w.root.Position.Y.Offset) end,function(start,delta)
        local screen=w.viewport.AbsoluteSize; if screen.X>0 and screen.Y>0 then local p=start+delta; position=Vector2.new(p.X/screen.X,p.Y/screen.Y); fit() end
    end)
    Gesture.Bind(w.scope,handle,function() return actual or desired end,function(start,delta) desired=start+delta; fit() end)
    w.scope:Connect(close.Activated,function() w:Destroy() end); w.scope:Connect(minimize.Activated,function() w:Minimize(true) end); w.scope:Connect(restore.Activated,function() w:Minimize(false) end)
    w.scope:Connect(w.search:GetPropertyChangedSignal('Text'),function() if w.selected then w.selected:Filter(w.search.Text) end end)
    w.scope:Connect(UIS.InputBegan,function(input,processed) if not processed and not UIS:GetFocusedTextBox() and not w.capturingKey and w.ready and input.KeyCode==w.toggleKey then w:Minimize(w.root.Visible) elseif not processed and not UIS:GetFocusedTextBox() and not w.capturingKey and w.ready and input.KeyCode==w.overlayKey then w:SetOverlay(not w.overlay.Visible) end end)
    w.toasts=UI.New('Frame',w.viewport,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-12,1,-12),Size=UDim2.new(.86,0,0,260),BackgroundTransparency=1,ZIndex=10}); UI.New('UISizeConstraint',w.toasts,{MaxSize=Vector2.new(300,260)}); local layout=UI.List(w.toasts,6); layout.VerticalAlignment=Enum.VerticalAlignment.Bottom
    Overlay.Attach(w,o)
    w.scope:Connect(w.overlay:GetPropertyChangedSignal('Visible'),fit)
    local function ready() if w.scope.closed then return end; w.ready=true; w.root.Visible=true; w.overlay.Visible=w.overlayEnabled; fit(); local scale=UI.New('UIScale',w.root,{Scale=.96}); w.motion:Play(scale,{Scale=1},.26); UI.Call(w,o.OnReady,w) end
    if o.Startup==false then ready() else Startup.Show(w,o,ready) end
    return w
end
function Window:Minimize(state) if not self.ready or self.scope.closed then return end; self.root.Visible=not state; self.restore.Visible=state==true end
function Window:SetOverlay(state) self.overlayEnabled=state==true; self.overlay.Visible=self.ready and self.overlayEnabled; self:SetSetting('Overlay',self.overlayEnabled) end
function Window:SetMenuSync(state) self.menuSync=state==true; self:SetSetting('MenuSync',self.menuSync) end
function Window:SetToggleKey(key) assert(typeof(key)=='EnumItem' and key.EnumType==Enum.KeyCode); self.toggleKey=key end
function Window:SetOverlayKey(key) assert(typeof(key)=='EnumItem' and key.EnumType==Enum.KeyCode); self.overlayKey=key end
function Window:CreateDashboard(o) local t=self:CreateTab({Name='Home',Icon='home',Dashboard=true}); Dashboard.Build(self,t,o or {}); return t end
function Window:SetTheme(theme)
    for k,v in pairs(theme) do if self.Theme[k] and typeof(v)=='Color3' then self.Theme[k]=v end end
    for obj,props in pairs(self.bindings) do if obj.Parent then if props.BackgroundColor3 then self.motion:Cancel(obj) end; for prop,key in pairs(props) do obj[prop]=self.Theme[key] end end end
end
function Window:SetAnimationScale(value) self.motion.scale=math.max(0,tonumber(value) or 1) end
function Window:SetSetting(key,value) self.settings[key]=value end
function Window:GetSetting(key,default) local v=self.settings[key]; if v==nil then return default end; return v end
function Window:Destroy() if self.scope.closed then return end; self.scope:Destroy(); table.clear(self.tabs); table.clear(self.bindings) end
function Window:Tooltip(target,content,scope)
    local tip=UI.Text(self,target,content,{AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,8,0,-3),Size=UDim2.new(1,-16,0,26),TextSize=11,TextXAlignment=Enum.TextXAlignment.Center,TextTruncate=Enum.TextTruncate.AtEnd,BackgroundTransparency=0,Visible=false,ZIndex=8}); UI.Bind(self,tip,'BackgroundColor3','Base'); UI.Round(tip,5)
    scope:Connect(target.MouseEnter,function() tip.Visible=true end); scope:Connect(target.MouseLeave,function() tip.Visible=false end)
end
function Window:CreateNotification(o)
    o=o or {}; assert(not self.scope.closed,'Janela encerrada'); local w=self; local scope=Scope.new(); w.scope:Add(scope)
    local n=scope:Add(UI.New('CanvasGroup',w.toasts,{Size=UDim2.new(1,0,0,76),GroupTransparency=1,ZIndex=10})); UI.Bind(w,n,'BackgroundColor3','Panel'); UI.Round(n); UI.Stroke(w,n)
    local inset=12
    if o.Player then Portrait.Create(w,n,o.Player,44,10,16); inset=65 end
    UI.Text(w,n,o.Title or 'WYX',{Position=UDim2.fromOffset(inset,7),Size=UDim2.new(1,-inset-36,0,22),TextSize=14},'AccentLight')
    UI.Text(w,n,o.Content or '',{Position=UDim2.fromOffset(inset,30),Size=UDim2.new(1,-inset-12,0,39),TextWrapped=true,TextSize=12},'Muted')
    local x=UI.Button(w,n,'×',{Position=UDim2.new(1,-34,0,6),Size=UDim2.fromOffset(26,24)},scope)
    local closing=false; local function dismiss() if closing or scope.closed then return end; closing=true; w.motion:Play(n,{GroupTransparency=1},.18); scope:Add(task.delay(.2*w.motion.scale,function() scope:Destroy() end)) end
    scope:Connect(x.Activated,dismiss); w.motion:Play(n,{GroupTransparency=0},.22); scope:Add(task.delay(math.max(.5,tonumber(o.Duration) or 4),dismiss)); return {Destroy=dismiss}
end
function Window:CreateTab(o)
    o=type(o)=='string' and {Name=o} or o or {}; local w=self; local t=setmetatable({window=w,rows={},rowFilters={},sections={},name=o.Name or 'Aba',icon=o.Icon or 'sliders',dashboard=o.Dashboard==true},Tab)
    t.button=UI.Button(w,w.nav,Icon.Has(t.icon) and '' or t.icon,{Size=UDim2.fromOffset(33,30),TextSize=16,TextTruncate=Enum.TextTruncate.AtEnd},w.scope,'Base')
    if Icon.Has(t.icon) then
        t.graphic=Icon.Draw(w,t.button,t.icon,18,UDim2.fromOffset(8,6),'Muted')
        t.caption=UI.Text(w,t.button,t.name,{Position=UDim2.fromOffset(32,0),Size=UDim2.new(1,-35,1,0),TextSize=12,Visible=false,TextTruncate=Enum.TextTruncate.AtEnd},'AccentLight')
    end
    t.page=UI.New('ScrollingFrame',w.pages,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,Visible=false,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3}); UI.List(t.page,9); UI.New('UIPadding',t.page,{PaddingRight=UDim.new(0,5)})
    w:Tooltip(t.button,t.name,w.scope); w.tabs[#w.tabs+1]=t; w.scope:Connect(t.button.Activated,function() t:Select() end); if not w.selected then t:Select() end; return t
end
function Tab:Select()
    local w=self.window
    local function selectTab(tab, selected)
        tab.page.Visible=selected
        tab.button.Size=UDim2.fromOffset(selected and math.max(78,#tab.name*8+39) or 33,30)
        UI.Bind(w,tab.button,'BackgroundColor3', selected and 'Selected' or 'Base')
        if tab.graphic then
            tab.caption.Visible=selected
            Icon.Tint(w,tab.graphic,selected and 'AccentLight' or 'Muted')
        else
            tab.button.Text=selected and (tab.icon..'  '..tab.name) or tab.icon
            tab.button.TextSize=selected and 12 or 16
        end
    end
    if w.selected then selectTab(w.selected,false) end
    w.selected=self
    selectTab(self,true)
    w.search.Visible=not self.dashboard; w.pages.Position=UDim2.fromOffset(0,self.dashboard and 0 or 38); w.pages.Size=UDim2.new(1,0,1,self.dashboard and 0 or -38)
    w.search.Text=''; self:Filter(''); self.page.Position=UDim2.fromOffset(8,0); w.motion:Play(self.page,{Position=UDim2.fromOffset(0,0)},.19)
end
function Tab:Register(row,name,scope)
    self.rows[row]=string.lower(name); scope:Add(function() self.rows[row]=nil end); self:Filter(self.window.search.Text)
end
function Tab:Filter(query)
    query=string.lower(query or ''); for row,name in pairs(self.rows) do local match=query=='' or string.find(name,query,1,true)~=nil; if self.rowFilters[row] then row.Visible=self.rowFilters[row](query,match) else row.Visible=match end end
    for _,s in ipairs(self.sections) do local visible=query==''; if not visible then for _,row in ipairs(s.body:GetChildren()) do if self.rows[row] and row.Visible then visible=true; break end end end; s.body.Visible=visible end
end
function Tab:CreateSection(o)
    o=type(o)=='string' and {Name=o} or o or {}; local w=self.window
    local body=UI.New('Frame',self.page,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1}); UI.List(body,7)
    UI.Text(w,body,string.upper(o.Name or 'SEÇÃO'),{Size=UDim2.new(1,0,0,24),TextSize=11},'Muted')
    local s=setmetatable({window=w,tab=self,body=body},Section); self.sections[#self.sections+1]=s; return s
end
return Window
