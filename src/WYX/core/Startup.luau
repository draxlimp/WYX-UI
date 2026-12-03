local UI=require(script.Parent.Parent.utils.UI)
local Mascot=require(script.Parent.Mascot)
local Scope=require(script.Parent.Parent.utils.Scope)
local Run=game:GetService('RunService')
local ContentProvider=game:GetService('ContentProvider')
local Players=game:GetService('Players')
local Startup={}
function Startup.Show(w,options,done)
 local scope=Scope.new(); w.scope:Add(scope)
 local cover=scope:Add(UI.New('CanvasGroup',w.gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=20}))
 local card=UI.Panel(w,cover,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.90,0,.89,0),ClipsDescendants=true},'Panel'); UI.Stroke(w,card)
 local constraint=UI.New('UISizeConstraint',card,{MaxSize=Vector2.new(340,410)})
 local function center(value,y,h,size,key) return UI.Text(w,card,value,{Position=UDim2.new(.05,0,y,0),Size=UDim2.new(.9,0,0,h),TextSize=size,TextXAlignment=Enum.TextXAlignment.Center},key) end
 local mark=Mascot.Create(w,card,66); mark.AnchorPoint=Vector2.new(.5,.5); mark.Position=UDim2.fromScale(.5,.21)
 local title=center('Welcome back',.33,29,21); local sub=center('Continue com o seu perfil Roblox',.40,20,11,'Muted')
 local name=UI.Box(w,card,Players.LocalPlayer.DisplayName,{Position=UDim2.fromScale(.12,.50),Size=UDim2.fromScale(.76,.09),TextEditable=false})
 local pass=UI.Box(w,card,'',{Position=UDim2.fromScale(.12,.61),Size=UDim2.fromScale(.76,.09),PlaceholderText='@'..Players.LocalPlayer.Name,TextEditable=false})
 local button=UI.Button(w,card,'Continuar',{Position=UDim2.fromScale(.12,.76),Size=UDim2.fromScale(.76,.09)},scope,'Accent')
 UI.New('UIGradient',button,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(135,158,192)),Rotation=12})
 local note=center('WYX  •  Roblox',.88,18,10,'Muted')
 local started=false
 local remember=UI.Button(w,card,'○  Lembrar nesta sessão',{Position=UDim2.fromScale(.12,.705),Size=UDim2.fromScale(.76,.045),TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1},scope)
 local remembered=w:GetSetting('RememberSession',false)
 local function updateRemember() remember.Text=(remembered and '●  ' or '○  ')..'Lembrar nesta sessão' end
 updateRemember()
 scope:Connect(remember.Activated,function() remembered=not remembered; w:SetSetting('RememberSession',remembered); updateRemember() end)
 local function run()
  if started or scope.closed then return end; started=true; button.Text='Connected ✓'
  scope:Add(task.spawn(function()
   local function wait(t) task.wait(math.max(.01,t*w.motion.scale)) end
   wait(.45); if scope.closed then return end
   for _,obj in ipairs({name,pass,button,note,remember,title,sub}) do obj.Visible=false end
   mark.Position=UDim2.fromScale(.5,.5)
   w.motion:Play(mark,{Size=UDim2.fromOffset(116,116)},.32); wait(.58)
   mark.Visible=false; title.Visible=true; sub.Visible=true
   title.Text='Checking Roblox'; sub.Text='Step 1 of 4'
   local logo=UI.New('Frame',card,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.18),Size=UDim2.fromOffset(44,44),BackgroundTransparency=1,Rotation=20})
   for _,v in ipairs({{0,0,1,.34},{0,.66,1,.34},{0,.34,.34,.32},{.66,.34,.34,.32}}) do UI.New('Frame',logo,{Position=UDim2.fromScale(v[1],v[2]),Size=UDim2.fromScale(v[3],v[4]),BorderSizePixel=0,BackgroundColor3=Color3.new(1,1,1)}) end
   local spin=scope:Connect(Run.PreRender,function(dt) if w.motion.scale>0 then logo.Rotation=(logo.Rotation+dt*100)%360 end end)
   local steps=UI.Panel(w,card,{Position=UDim2.fromScale(.10,.50),Size=UDim2.fromScale(.80,.36)},'Base'); UI.Stroke(w,steps)
   local rows={}; local labels={'Client Roblox','PlayerGui disponível','Serviços e recursos','Compatibilidade WYX'}
   for i,v in ipairs(labels) do rows[i]=UI.Text(w,steps,'○   '..v,{Position=UDim2.new(0,12,(i-1)*.25,0),Size=UDim2.new(1,-20,.25,0),TextSize=11},'Muted') end
   local assets=options.PreloadAssets or {}; w.downloadTotal=#assets
   local checks={function() return Run:IsClient() end,function() return w.gui.Parent~=nil end,function()
    for _,asset in ipairs(assets) do
     local success=false; local ok=pcall(function() ContentProvider:PreloadAsync({asset},function(_,status) success=status==Enum.AssetFetchStatus.Success end) end)
     if ok and success then w.downloadDone=w.downloadDone+1 else w.downloadFailed=w.downloadFailed+1 end
    end
    return w.downloadFailed==0
   end,function() return w.motion~=nil and w.pages~=nil end}
   local all=true
   for i,check in ipairs(checks) do
    if scope.closed then return end; sub.Text='Step '..i..' of 4'; rows[i].Text='◉   '..labels[i]; UI.Bind(w,rows[i],'TextColor3','AccentLight'); wait(.60)
    local ok,result=pcall(check); local good=ok and result; all=all and good; rows[i].Text=(good and '✓   ' or '!   ')..labels[i]; UI.Bind(w,rows[i],'TextColor3',good and 'AccentLight' or 'Danger'); wait(.42)
   end
   w.compatible=all; if w.homeStatus then w.homeStatus.Text=(all and '✓  Roblox compatível' or '!  Verifique recursos')..'     •  Interface local' end
   title.Text=all and 'Roblox compatible' or 'Compatibility warning'; sub.Text=all and 'All good, opening interface...' or 'Alguns recursos não carregaram'; wait(.7)
   spin:Disconnect(); logo.Visible=false; steps.Visible=false; title.Visible=false; sub.Visible=false
   local outline,segments=Mascot.Create(w,card,112,true); outline.AnchorPoint=Vector2.new(.5,.5); outline.Position=UDim2.fromScale(.5,.42)
   local stage=center('Validating session',.66,24,13); local percent=center('0%',.73,20,11,'Muted'); local track=UI.Panel(w,card,{Position=UDim2.fromScale(.23,.80),Size=UDim2.fromScale(.54,.012)},'Base'); local fill=UI.Panel(w,track,{Size=UDim2.fromScale(0,1)},'Accent')
   local names={'Validating session','Applying theme','Loading modules','Preparing interface','Ready'}
   for i,line in ipairs(segments) do
    if scope.closed then return end; local fraction=i/#segments; stage.Text=names[math.min(5,math.ceil(fraction*5))]; percent.Text=math.floor(fraction*100)..'%'; line.BackgroundTransparency=0; fill.Size=UDim2.fromScale(fraction,1); wait(5.1/#segments)
   end
   outline.Visible=false; stage.Visible=false; percent.Visible=false; track.Visible=false
   mark.Visible=true; mark.Size=UDim2.fromOffset(118,118); mark.Position=UDim2.fromScale(.5,.5); wait(.45)
   w.motion:Play(constraint,{MaxSize=Vector2.new(680,445)},.42); w.motion:Play(card,{Rotation=20,Size=UDim2.new(.92,0,.86,0)},.38); wait(.38); w.motion:Play(card,{Rotation=0},.38); wait(.38)
   w.motion:Play(cover,{GroupTransparency=1},.25); if not scope.closed then done() end; wait(.28); if not scope.closed then scope:Destroy() end
  end))
 end
 scope:Connect(button.Activated,run); if options.LoginDemo==false or remembered then run() end
end
return Startup
