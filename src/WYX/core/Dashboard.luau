local UI=require(script.Parent.Parent.utils.UI)
local Mascot=require(script.Parent.Mascot)
local Overlay=require(script.Parent.Overlay)
local Players=game:GetService('Players')
local Dashboard={}
function Dashboard.Build(w,t,o)
 local p=Players.LocalPlayer
 local body=UI.New('Frame',t.page,{Size=UDim2.new(1,0,0,354),BackgroundTransparency=1})
 local function card(x,y,sx,h) local f=UI.Panel(w,body,{Position=UDim2.new(x,0,0,y),Size=UDim2.new(sx,-6,0,h),ClipsDescendants=true},'Surface'); UI.Stroke(w,f); return f end
 local function label(f,txt,x,y,h,size,key) return UI.Text(w,f,txt,{Position=UDim2.fromOffset(x,y),Size=UDim2.new(1,-x-6,0,h),TextSize=size,TextTruncate=Enum.TextTruncate.AtEnd},key) end
 local hero=card(0,0,1,132); UI.Bind(w,hero,'BackgroundColor3','Panel'); local watermark,pieces=Mascot.Create(w,hero,170); watermark.AnchorPoint=Vector2.new(1,.5); watermark.Position=UDim2.new(1,-15,.5,0); for _,f in ipairs(pieces) do f.BackgroundTransparency=.91 end
 Overlay.Avatar(w,hero,49,14,16); label(hero,'Olá, '..(o.Name or p.DisplayName),76,15,28,19); label(hero,'@'..p.Name,76,44,20,11,'Muted'); label(hero,'●  '..(game:IsLoaded() and 'Jogo carregado' or 'Carregando jogo...'),14,77,20,12,'Muted'); local status=label(hero,(w.compatible==nil and '○  Verificação local' or (w.compatible and '✓  Roblox compatível' or '!  Verifique recursos'))..'     •  Interface local',14,103,20,11,'AccentLight'); w.homeStatus=status
 local a=card(0,142,.25,64); local b=card(.25,142,.25,64); local c=card(.5,142,.25,64); local d=card(.75,142,.25,64)
 label(a,'Sessão',10,7,15,10,'Muted'); label(a,'Ativa',10,26,24,17,'AccentLight'); label(b,'Jogadores',10,7,15,10,'Muted'); local count=label(b,tostring(#Players:GetPlayers())..' online',10,26,24,15); local function refresh() if count.Parent then count.Text=tostring(#Players:GetPlayers())..' online' end end
 w.scope:Connect(Players.PlayerAdded,refresh); w.scope:Connect(Players.PlayerRemoving,function() w.scope:Add(task.defer(refresh)) end)
 label(c,'Ambiente',10,7,15,10,'Muted'); label(c,game:GetService('RunService'):IsStudio() and 'Studio' or 'Roblox',10,26,24,14); label(d,'Interface',10,7,15,10,'Muted'); label(d,'WYX 0.3',10,26,24,14)
 local account=card(0,216,.59,100); local info=card(.59,216,.41,100)
 label(account,'Conta Roblox',12,7,20,11,'Muted'); label(account,p.DisplayName..'  @'..p.Name,12,28,24,15); label(account,'ID '..p.UserId..'  •  '..p.AccountAge..' dias de conta',12,59,22,11,'Muted')
 label(info,'Comunidade',12,7,20,11,'Muted'); label(info,'◈  WYX Studio',12,29,22,14); label(info,'⌘  Interface Library',12,56,22,11,'Muted')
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
