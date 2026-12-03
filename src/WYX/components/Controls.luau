local UI=require(script.Parent.Parent.utils.UI)
local Portrait=require(script.Parent.Portrait)
local Gesture=require(script.Parent.Parent.utils.Gesture)
local Scope=require(script.Parent.Parent.utils.Scope)
local UIS=game:GetService('UserInputService')
local Players=game:GetService('Players')
local C={}
local function base(s,o,height)
    o=o or {}; local w=s.window
    local r=UI.Panel(w,s.body,{Size=UDim2.new(1,0,0,height or 48)},'Surface'); UI.Stroke(w,r)
    local name=tostring(o.Name or 'Componente'); local label=UI.Text(w,r,name,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(.48,-12,1,0),TextTruncate=Enum.TextTruncate.AtEnd})
    local scope=Scope.new(); w.scope:Add(scope); scope:Add(r)
    local h={Instance=r,Scope=scope,Name=name}; function h:Destroy() scope:Destroy() end
    s.tab:Register(r,name..' '..tostring(o.Tooltip or ''),scope)
    if o.Tooltip then w:Tooltip(r,tostring(o.Tooltip),scope) end
    return w,r,label,h,scope
end
local function action(w,r,text,scope,key)
    return UI.Button(w,r,text,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.new(.46,-8,0,32),TextTruncate=Enum.TextTruncate.AtEnd},scope,key)
end
function C.CreateButton(s,o)
    o=o or {}; local w,r,_,h,scope=base(s,o); local b=action(w,r,o.ButtonText or 'Executar',scope,'Accent')
    scope:Connect(b.Activated,function() UI.Call(w,o.Callback) end); return h
end
function C.CreateToggle(s,o)
    o=o or {}; local w,r,_,h,scope=base(s,o); local b=action(w,r,'',scope); local value=false
    function h:Get() return value end
    function h:Set(v,silent) value=v==true; b.Text=value and '●  Ativado' or '○  Desativado'; UI.Bind(w,b,'TextColor3',value and 'AccentLight' or 'Muted'); if not silent then UI.Call(w,o.Callback,value) end end
    scope:Connect(b.Activated,function() h:Set(not value) end); h:Set(o.Default,true); return h
end
function C.CreateSlider(s,o)
    o=o or {}; local min,max=tonumber(o.Min) or 0,tonumber(o.Max) or 100; assert(max>min,'Slider: Max > Min'); local step=math.max(tonumber(o.Step) or 1,0.000001)
    local w,r,label,h,scope=base(s,o,60); label.Size=UDim2.new(1,-80,0,28)
    local val=UI.Text(w,r,'',{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-10,0,0),Size=UDim2.fromOffset(76,28),TextXAlignment=Enum.TextXAlignment.Right},'AccentLight')
    local track=UI.Panel(w,r,{Position=UDim2.new(0,12,0,31),Size=UDim2.new(1,-24,0,18),Active=true},'Base')
    local fill=UI.Panel(w,track,{Size=UDim2.fromScale(0,1)},'Accent'); local value
    function h:Get() return value end
    function h:Set(v,silent)
        v=math.clamp(tonumber(v) or min,min,max); local nextValue= v==max and max or math.clamp(min+math.floor((v-min)/step+.5)*step,min,max)
        local changed=nextValue~=value; value=nextValue; val.Text=('%g'):format(value); fill.Size=UDim2.fromScale((value-min)/(max-min),1)
        if changed and not silent then UI.Call(w,o.Callback,value) end
    end
    local function at(p) if track.AbsoluteSize.X>0 then h:Set(min+(max-min)*math.clamp((p.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)) end end
    Gesture.Bind(scope,track,function(p) at(p) end,function(_,_,p) at(p) end); h:Set(o.Default or min,true); return h
end
function C.CreateDropdown(s,o)
    o=o or {}; local w,r,label,h,scope=base(s,o); local b=action(w,r,'Selecionar  ▾',scope); local value; local list; local opened=false; local opts=o.Options or {}
    local function close() if list then list:Destroy(); list=nil end; opened=false; r.Size=UDim2.new(1,0,0,48); label.Size=UDim2.new(.48,-12,0,48); b.Position=UDim2.new(1,-10,0,24) end
    function h:Get() return value end
    function h:Set(v,silent) assert(table.find(opts,v)~=nil,'Dropdown: opção inválida'); value=v; b.Text=tostring(v)..'  ▾'; if not silent then UI.Call(w,o.Callback,v) end end
    scope:Connect(b.Activated,function()
        if opened then close(); return end; opened=true; local height=math.min(#opts*32+8,180); r.Size=UDim2.new(1,0,0,52+height); label.Size=UDim2.new(.48,-12,0,48); b.Position=UDim2.new(1,-10,0,24)
        list=UI.New('ScrollingFrame',r,{Position=UDim2.fromOffset(10,48),Size=UDim2.new(1,-20,0,height),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()}); UI.List(list,3)
        for _,v in ipairs(opts) do local item=UI.New('TextButton',list,{Text=tostring(v),Size=UDim2.new(1,-6,0,29),Font=Enum.Font.Gotham,TextSize=13,BackgroundColor3=w.Theme.Base,TextColor3=w.Theme.Text,AutoButtonColor=true}); UI.Round(item); item.Activated:Connect(function() close(); h:Set(v) end) end
    end)
    if o.Default~=nil then h:Set(o.Default,true) end; return h
end
function C.CreateInput(s,o)
    o=o or {}; local w,r,_,h,scope=base(s,o); local box=UI.Box(w,r,tostring(o.Default or ''),{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.new(.46,-8,0,32),PlaceholderText=o.Placeholder or 'Digite aqui'})
    function h:Get() return box.Text end; function h:Set(v,silent) box.Text=tostring(v); if not silent then UI.Call(w,o.Callback,box.Text,false) end end
    scope:Connect(box.FocusLost,function(enter) UI.Call(w,o.Callback,box.Text,enter) end); return h
end
function C.CreateColorPicker(s,o)
    o=o or {}; local w,r,label,h,scope=base(s,o,86); label.Size=UDim2.new(.65,-12,0,32)
    local swatch=UI.Panel(w,r,{Position=UDim2.new(1,-42,0,8),Size=UDim2.fromOffset(30,22)},'Accent'); w.bindings[swatch]=nil
    local box=UI.Box(w,r,'',{Position=UDim2.fromOffset(12,40),Size=UDim2.new(1,-24,0,32),PlaceholderText='#4169E1'}); local value
    function h:Get() return value end
    function h:Set(v,silent) assert(typeof(v)=='Color3','ColorPicker: Color3 esperado'); value=v; swatch.BackgroundColor3=v; box.Text='#'..v:ToHex(); if not silent then UI.Call(w,o.Callback,v) end end
    scope:Connect(box.FocusLost,function() local raw=box.Text:gsub('#',''); if raw:match('^%x%x%x%x%x%x$') then h:Set(Color3.fromHex(raw)) else box.Text='#'..value:ToHex() end end)
    h:Set(o.Default or w.Theme.Accent,true); return h
end
function C.CreateKeybind(s,o)
    o=o or {}; local w,r,_,h,scope=base(s,o); local b=action(w,r,'',scope); local key=o.Default or Enum.KeyCode.K; local capture=false
    function h:Get() return key end; function h:Set(v,silent) assert(typeof(v)=='EnumItem' and v.EnumType==Enum.KeyCode,'Keybind: KeyCode esperado'); key=v; b.Text=key.Name; if not silent then UI.Call(w,o.Changed,key) end end
    h:Set(key,true); scope:Connect(b.Activated,function() capture=not capture; w.capturingKey=capture; b.Text=capture and 'Pressione tecla' or key.Name end)
    scope:Connect(UIS.InputBegan,function(input,processed)
        if processed or UIS:GetFocusedTextBox() or input.UserInputType~=Enum.UserInputType.Keyboard then return end
        if capture then capture=false; w.capturingKey=false; if input.KeyCode~=Enum.KeyCode.Escape then h:Set(input.KeyCode) else b.Text=key.Name end elseif input.KeyCode==key and w.gui.Enabled and (w.root.Visible or o.Global==true) then UI.Call(w,o.Callback,key) end
    end); scope:Add(function() if capture then w.capturingKey=false end end); return h
end
function C.CreateLabel(s,o) o=type(o)=='string' and {Name=o} or o or {}; local _,_,label,h=base(s,o,34); label.Size=UDim2.new(1,-24,1,0); function h:Set(v) label.Text=tostring(v) end; return h end
function C.CreateParagraph(s,o)
    o=o or {}; local w,r,label,h=base(s,o,84); label.Size=UDim2.new(1,-24,0,28)
    local body=UI.Text(w,r,o.Content or '',{Position=UDim2.fromOffset(12,30),Size=UDim2.new(1,-24,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,TextSize=12},'Muted')
    local function resize() r.Size=UDim2.new(1,0,0,math.max(62,body.TextBounds.Y+42)) end; h.Scope:Connect(body:GetPropertyChangedSignal('TextBounds'),resize); resize()
    function h:Set(v) body.Text=tostring(v) end; return h
end
function C.CreateDivider(s,o) local w,r,label,h=base(s,o or {Name=''},2); label.Visible=false; UI.Bind(w,r,'BackgroundColor3','Border'); return h end
function C.CreateSearchBar(s,o)
    o=o or {}; local w,r,_,h,scope=base(s,o); local box=UI.Box(w,r,'',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-10,.5,0),Size=UDim2.new(.46,-8,0,32),PlaceholderText='Pesquisar...'})
    scope:Connect(box:GetPropertyChangedSignal('Text'),function() UI.Call(w,o.Callback,box.Text) end); function h:Get() return box.Text end; function h:Set(v) box.Text=tostring(v) end; return h
end
function C.CreatePlayerList(s, o)
    o = o or {}
    local w, card, title, handle, scope = base(s, o, 302)
    title.Size = UDim2.new(1,-90,0,42)
    local total = UI.Text(w, card, '', {
        AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-12,0,0),
        Size = UDim2.fromOffset(72,42), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
    }, 'AccentLight')
    local scroll = UI.New('ScrollingFrame', card, {
        Position = UDim2.fromOffset(10,43), Size = UDim2.new(1,-20,1,-53),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    })
    UI.List(scroll,5)
    local empty = UI.Text(w, scroll, 'Nenhum jogador encontrado', {
        Size = UDim2.new(1,-6,0,48), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 12,
    }, 'Muted')
    local rows = {}
    local selected
    local function apply(query, titleMatches)
        local visible, count = 0, 0
        for _, item in pairs(rows) do
            count = count + 1
            item.button.Visible = titleMatches or item.search:find(query,1,true) ~= nil
            if item.button.Visible then visible = visible + 1 end
        end
        empty.Visible = visible == 0
        total.Text = count .. ' online'
        return titleMatches or visible > 0
    end
    local tab = s.tab
    tab.rowFilters[card] = apply
    scope:Add(function() tab.rowFilters[card] = nil end)
    local function refilter()
        tab:Filter(tab == w.selected and w.search.Text or '')
    end
    local function mark(item, active)
        UI.Bind(w,item.button,'BackgroundColor3',active and 'Selected' or 'Base')
        item.accent.Visible = active
    end
    local function add(player)
        if rows[player] then return end
        local rowScope = scope:Add(Scope.new())
        local button = rowScope:Add(UI.Button(w,scroll,'',{
            Name = 'Player_' .. player.UserId, Size = UDim2.new(1,-6,0,54),
            LayoutOrder = player == Players.LocalPlayer and -1 or 0,
        },rowScope,'Base'))
        Portrait.Create(w,button,player,38,10,8)
        UI.Text(w,button,player.DisplayName,{
            Position = UDim2.fromOffset(60,6), Size = UDim2.new(1,-120,0,22),
            TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        UI.Text(w,button,'@' .. player.Name,{
            Position = UDim2.fromOffset(60,29), Size = UDim2.new(1,-120,0,16),
            TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
        },'Muted')
        UI.Text(w,button,player == Players.LocalPlayer and 'Você' or 'Online',{
            Position = UDim2.new(1,-67,0,0), Size = UDim2.fromOffset(47,54),
            TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right,
        },'Muted')
        local dot = UI.New('Frame',button,{
            Position = UDim2.new(1,-14,.5,-3), Size = UDim2.fromOffset(6,6), BorderSizePixel = 0,
        })
        UI.Round(dot,3)
        UI.Bind(w,dot,'BackgroundColor3','Success')
        local accent = UI.New('Frame',button,{
            Position = UDim2.fromOffset(0,12), Size = UDim2.fromOffset(2,30),
            BorderSizePixel = 0, Visible = false,
        })
        UI.Bind(w,accent,'BackgroundColor3','AccentLight')
        local item = {button=button, scope=rowScope, accent=accent,
            search=string.lower(player.DisplayName .. ' @' .. player.Name)}
        rows[player] = item
        rowScope:Connect(button.Activated,function()
            if selected and rows[selected] then mark(rows[selected],false) end
            selected = player
            mark(item,true)
            UI.Call(w,o.Callback,player)
        end)
    end
    scope:Connect(Players.PlayerAdded,function(player) add(player); refilter() end)
    scope:Connect(Players.PlayerRemoving,function(player)
        local item = rows[player]
        if item then rows[player] = nil; item.scope:Destroy() end
        if selected == player then selected = nil end
        refilter()
    end)
    for _, player in ipairs(Players:GetPlayers()) do add(player) end
    refilter()
    return handle
end
return C
