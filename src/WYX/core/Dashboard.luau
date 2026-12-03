local UI=require(script.Parent.Parent.utils.UI)
local Mascot=require(script.Parent.Mascot)
local Portrait=require(script.Parent.Parent.components.Portrait)
local Icon=require(script.Parent.Parent.components.Icon)
local Overlay=require(script.Parent.Overlay)
local Players=game:GetService('Players')
local Dashboard={}
function Dashboard.Build(w,t,o)
 local p=Players.LocalPlayer
 local body=UI.New('Frame',t.page,{Size=UDim2.new(1,0,0,354),BackgroundTransparency=1})
 local function card(x,y,sx,h) local f=UI.Panel(w,body,{Position=UDim2.new(x,0,0,y),Size=UDim2.new(sx,-6,0,h),ClipsDescendants=true},'Surface'); UI.Stroke(w,f); return f end
 local function label(f,txt,x,y,h,size,key) return UI.Text(w,f,txt,{Position=UDim2.fromOffset(x,y),Size=UDim2.new(1,-x-6,0,h),TextSize=size,TextTruncate=Enum.TextTruncate.AtEnd},key) end
 local hero=card(0,0,1,132); UI.Bind(w,hero,'BackgroundColor3','Panel'); local sheen=UI.New('Frame',hero,{Size=UDim2.fromScale(1,1),BorderSizePixel=0,BackgroundTransparency=.76})
 UI.Bind(w,sheen,'BackgroundColor3','Selected')
 UI.Round(sheen)
 UI.New('UIGradient',sheen,{Rotation=14,Transparency=NumberSequence.new(1,0)})
 local watermark,pieces=Mascot.Create(w,hero,170); watermark.AnchorPoint=Vector2.new(1,.5); watermark.Position=UDim2.new(1,-15,.5,0); for _,f in ipairs(pieces) do f.BackgroundTransparency=.91 end
 Overlay.Avatar(w,hero,49,14,16); label(hero,'Olá, '..(o.Name or p.DisplayName),76,15,28,19); label(hero,'@'..p.Name,76,44,20,11,'Muted'); label(hero,'●  '..(game:IsLoaded() and 'Jogo carregado' or 'Carregando jogo...'),14,77,20,12,'Muted')
 local function chip(x,width,value,key)
  local pill=UI.Panel(w,hero,{Position=UDim2.fromOffset(x,102),Size=UDim2.fromOffset(width,21),BorderSizePixel=0},'Base')
  UI.Stroke(w,pill)
  return UI.Text(w,pill,value,{TextSize=10,TextXAlignment=Enum.TextXAlignment.Center},key)
 end
 w.homeStatus=chip(14,133,w.compatible==nil and 'Verificação local' or (w.compatible and 'Roblox compatível' or 'Verifique recursos'),'AccentLight')
 chip(154,91,'Interface local','Muted')
 local a=card(0,142,.25,64); local b=card(.25,142,.25,64); local c=card(.5,142,.25,64); local d=card(.75,142,.25,64)
 for _,entry in ipairs({{a,'home'},{b,'players'},{c,'sliders'},{d,'settings'}}) do
  Icon.Draw(w,entry[1],entry[2],14,UDim2.new(1,-23,0,10),'Muted')
 end
 label(a,'Sessão',10,7,15,10,'Muted'); label(a,'Ativa',10,26,24,17,'AccentLight'); label(b,'Jogadores',10,7,15,10,'Muted'); local count=label(b,'',10,26,24,16)
 local faces={}
 local function refresh(leaving)
  local members={}
  for _,player in ipairs(Players:GetPlayers()) do
   if player~=leaving then table.insert(members,player) end
  end
  table.sort(members,function(lhs,rhs)
   if lhs==rhs then return false end
   if lhs==p or rhs==p then return lhs==p end
   return lhs.UserId<rhs.UserId
  end)
  count.Text=tostring(#members)
  local slots=math.min(#members, b.AbsoluteSize.X>=125 and 3 or 2)
  for i=1,3 do
   local member=i<=slots and members[i] or nil
   if faces[i] and faces[i].player~=member then faces[i].frame:Destroy(); faces[i]=nil end
   if member and not faces[i] then faces[i]={player=member,frame=Portrait.Create(w,b,member,23,0,0)} end
   if member then faces[i].frame.Position=UDim2.new(1,-32-(slots-i)*16,0,31); faces[i].frame.ZIndex=i+1 end
  end
 end
 w.scope:Connect(Players.PlayerAdded,function() refresh() end)
 w.scope:Connect(Players.PlayerRemoving,refresh)
 w.scope:Connect(b:GetPropertyChangedSignal('AbsoluteSize'),function() refresh() end)
 refresh()
 label(c,'Ambiente',10,7,15,10,'Muted'); label(c,game:GetService('RunService'):IsStudio() and 'Studio' or 'Roblox',10,26,24,14); label(d,'Interface',10,7,15,10,'Muted'); label(d,'WYX 0.4',10,26,24,14)
 local account=card(0,216,.59,100); local info=card(.59,216,.41,100)
 label(account,'Conta Roblox',12,7,20,11,'Muted'); label(account,p.DisplayName..'  @'..p.Name,12,28,24,15); label(account,'ID '..p.UserId..'  •  '..p.AccountAge..' dias de conta',12,59,22,11,'Muted')
 label(info,'Comunidade',12,7,20,11,'Muted'); Icon.Draw(w,info,'players',16,UDim2.fromOffset(12,34),'AccentLight'); label(info,'WYX Studio',37,29,22,14); Icon.Draw(w,info,'sliders',14,UDim2.fromOffset(13,61),'Muted'); label(info,'Interface Library',37,56,22,11,'Muted')
 local function arrange()
  local narrow=t.page.AbsoluteSize.X<500
  for index,tile in ipairs({a,b,c,d}) do
   local cols=narrow and 2 or 4
   tile.Position=UDim2.new(((index-1)%cols)/cols,0,0,142+math.floor((index-1)/cols)*72)
   tile.Size=UDim2.new(1/cols,-6,0,64)
  end
  local y=narrow and 286 or 216
  account.Position=UDim2.fromOffset(0,y); account.Size=UDim2.new(narrow and 1 or .59,-6,0,100)
  info.Position=UDim2.new(narrow and 0 or .59,0,0,narrow and y+108 or y)
  info.Size=UDim2.new(narrow and 1 or .41,-6,0,100)
  body.Size=UDim2.new(1,0,0,narrow and y+210 or y+102)
 end
 w.scope:Connect(t.page:GetPropertyChangedSignal('AbsoluteSize'),arrange)
 arrange()
end
return Dashboard
