local UI = {}
function UI.New(class, parent, props)
    local inst = Instance.new(class)
    for k,v in pairs(props or {}) do inst[k] = v end
    inst.Parent = parent; return inst
end
function UI.Round(obj, r) return UI.New('UICorner', obj, {CornerRadius=UDim.new(0,r or 9)}) end
function UI.Bind(w,obj,prop,key)
    obj[prop] = w.Theme[key]; w.bindings[obj] = w.bindings[obj] or {}; w.bindings[obj][prop]=key
end
function UI.Stroke(w,obj)
    local s=UI.New('UIStroke',obj,{Thickness=1,Transparency=.35,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}); UI.Bind(w,s,'Color','Border'); return s
end
function UI.Panel(w,parent,props,key)
    local o=UI.New('Frame',parent,props); UI.Bind(w,o,'BackgroundColor3',key or 'Surface'); UI.Round(o); return o
end
function UI.Text(w,parent,value,props,key)
    local p={BackgroundTransparency=1,Text=tostring(value or ''),Font=Enum.Font.GothamMedium,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.fromScale(1,1)}
    for k,v in pairs(props or {}) do p[k]=v end
    local o=UI.New('TextLabel',parent,p); UI.Bind(w,o,'TextColor3',key or 'Text'); return o
end
function UI.Button(w,parent,value,props,scope,key)
    local p={Text=tostring(value or ''),Font=Enum.Font.GothamMedium,TextSize=13,AutoButtonColor=false,Size=UDim2.fromOffset(100,34)}
    for k,v in pairs(props or {}) do p[k]=v end
    local o=UI.New('TextButton',parent,p); UI.Round(o,7); UI.Bind(w,o,'BackgroundColor3',key or 'Surface'); UI.Bind(w,o,'TextColor3',key=='Accent' and 'White' or 'Text')
    local s=scope or w.scope
    s:Connect(o.MouseEnter,function() w.motion:Play(o,{BackgroundColor3=w.Theme[key=='Accent' and 'AccentLight' or 'Hover']},.13) end)
    s:Connect(o.MouseLeave,function() w.motion:Play(o,{BackgroundColor3=w.Theme[w.bindings[o].BackgroundColor3]},.15) end)
    return o
end
function UI.Box(w,parent,value,props)
    local p={Text=value or '',ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=13,Size=UDim2.fromOffset(150,34),PlaceholderText='Digite aqui'}
    for k,v in pairs(props or {}) do p[k]=v end
    local o=UI.New('TextBox',parent,p); UI.Round(o,7); UI.Bind(w,o,'TextColor3','Text'); UI.Bind(w,o,'PlaceholderColor3','Muted'); UI.Bind(w,o,'BackgroundColor3','Base'); UI.Stroke(w,o); return o
end
function UI.List(parent,gap)
    return UI.New('UIListLayout',parent,{Padding=UDim.new(0,gap or 8),SortOrder=Enum.SortOrder.LayoutOrder})
end
function UI.Padding(parent,n) UI.New('UIPadding',parent,{PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n),PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n)}) end
function UI.Call(w,fn,...)
    if w.scope.closed or type(fn)~='function' then return end
    local ok, err=pcall(fn,...); if not ok then warn('[WYX callback] '..tostring(err)) end
end
return UI
