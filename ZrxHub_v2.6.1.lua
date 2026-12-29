local _U,_C,_D,_V2,_V3=UDim2.new,Color3.fromRGB,UDim.new,Vector2.new,Vector3.new
local _FB,_FM,_FK,_FR,_XL,_EB,_EQ=Enum.Font.GothamBold,Enum.Font.GothamMedium,Enum.Font.GothamBlack,Enum.Font.Gotham,Enum.TextXAlignment.Left,Enum.EasingStyle.Back,Enum.EasingStyle.Quint
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local HttpService=game:GetService("HttpService")
local LP=Players.LocalPlayer
do
local g=(type(getgenv)=="function" and getgenv()) or _G
if type(g.ZrxCleanup)=="function" then pcall(g.ZrxCleanup) end
end

local T={
Bg=_C(8,11,20),Side=_C(12,17,30),Card=_C(17,24,42),Card2=_C(26,36,60),Stroke=_C(36,50,82),
Accent=_C(0,224,160),Accent2=_C(0,170,255),Text=_C(238,244,255),Muted=_C(126,144,178),
Green=_C(0,224,160),Red=_C(255,92,108),Blue=_C(64,140,255),Orange=_C(255,166,77),Purple=_C(176,132,255),
}

local SAVE_FILE="ZrxHub_Config.json"
local Cfg={vals={},tog={},scale=100,opt={},binds={},profiles={},collapsed={},locs={},favs={},rb={},rbOn={}}
do
if type(isfile)=="function" and type(readfile)=="function" then
local ok,raw=pcall(function() if isfile(SAVE_FILE) then return readfile(SAVE_FILE) end end)
if ok and raw then
local dok,data=pcall(function() return HttpService:JSONDecode(raw) end)
if dok and type(data)=="table" then
Cfg.vals=type(data.vals)=="table" and data.vals or {}
Cfg.tog=type(data.tog)=="table" and data.tog or {}
Cfg.scale=tonumber(data.scale or data.scalePercent) or 100
Cfg.theme=tonumber(data.theme)
Cfg.scaleSaved=(data.scale~=nil or data.scalePercent~=nil)
Cfg.btn=type(data.btn)=="table" and data.btn or nil
Cfg.opt=type(data.opt)=="table" and data.opt or {}
Cfg.binds=type(data.binds)=="table" and data.binds or {}
Cfg.profiles=type(data.profiles)=="table" and data.profiles or {}
Cfg.collapsed=type(data.collapsed)=="table" and data.collapsed or {}
Cfg.locs=type(data.locs)=="table" and data.locs or {}
Cfg.favs=type(data.favs)=="table" and data.favs or {}
Cfg.rb=type(data.rb)=="table" and data.rb or {}
Cfg.rbOn=type(data.rbOn)=="table" and data.rbOn or {}
end
end
end
end

local saveQueued=false
local function SaveCfg()
if saveQueued or type(writefile)~="function" then return end
saveQueued=true
task.delay(1,function()
saveQueued=false
pcall(function() writefile(SAVE_FILE,HttpService:JSONEncode(Cfg)) end)
end)
end

local function LoadScale() return math.clamp(Cfg.scale,60,130) / 100 end
local function SaveScale(v)
Cfg.scale=math.clamp(math.floor(v * 100 + 0.5),60,130)
Cfg.scaleSaved=true
if type(writefile)~="function" then return false end
SaveCfg()
return true
end

local NOSAVE={["Fly"]=true,["Havada Durma"]=true,["No Clip"]=true,["GRAVITY"]=true,["GÜN SAATİ"]=true,["MENÜ BOYUTU (%)"]=true,["Sis Kaldır"]=true,["Click TP (Dokun-Işınlan)"]=true,["TEMA R"]=true,["TEMA G"]=true,["TEMA B"]=true,["Favori Modu"]=true}
local THEMES={
{_C(0,224,160),_C(0,170,255)},{_C(167,139,250),_C(236,112,222)},{_C(255,138,76),_C(255,82,140)},
{_C(56,189,248),_C(99,102,241)},{_C(250,204,21),_C(249,115,22)},
}
do
local ca=Cfg.opt.ca
local r,g,b=255,64,129
if type(ca)=="table" then r,g,b=tonumber(ca[1]) or r,tonumber(ca[2]) or g,tonumber(ca[3]) or b end
local c=_C(math.clamp(r,0,255),math.clamp(g,0,255),math.clamp(b,0,255))
local h,sa,v=c:ToHSV()
THEMES[6]={c,Color3.fromHSV((h + 0.1) % 1,sa,v)}
end
local themeIdx=math.clamp(math.floor(tonumber(Cfg.theme) or 1),1,#THEMES)
T.Accent,T.Accent2=THEMES[themeIdx][1],THEMES[themeIdx][2]
T.Green=T.Accent
local function rgbStr(c) return string.format("rgb(%d,%d,%d)",math.floor(c.R * 255 + 0.5),math.floor(c.G * 255 + 0.5),math.floor(c.B * 255 + 0.5)) end
local ACC,ACC2=rgbStr(T.Accent),rgbStr(T.Accent2)
local UIFx={alive=true,conns={},cleanups={},themed={},toggles={},sliders={},binds={},curSec={},touch=UserInputService.TouchEnabled,
sinfo={},sviews={},tviews={},runners={},items={},chips={},sheetOK={},log={},favs={},favIdx={},favOverlays={},rbtns={},
noFav={["Favori Modu"]=true,["Yuvarlak Tuşlar"]=true,["Etiketleri Gizle"]=true},
tb=function(e) return tostring(e) .. "\n" .. string.sub(debug.traceback("",2),1,260) end}
for _,n in ipairs(type(Cfg.favs)=="table" and Cfg.favs or {}) do if type(n)=="string" then table.insert(UIFx.favs,n) end end
Cfg.favs=UIFx.favs
UIFx.onSlider=function(name,v)
for _,t in pairs(UIFx.sviews) do
local fn=t[name]
if fn then fn(v) end
end
end
local function On(sig,fn)
local c=sig:Connect(function(...)
local ok,e=xpcall(fn,UIFx.tb,...)
if not ok and UIFx.err then UIFx.err("Hata",e) end
end)
table.insert(UIFx.conns,c)
return c
end
UIFx.Themed=function(o,p) table.insert(UIFx.themed,function(old,new) if o[p]==old then o[p]=new end end) end
UIFx.menuKey=Enum.KeyCode.RightShift
do
local ok,kc=pcall(function() return Enum.KeyCode[Cfg.opt.key] end)
if ok and kc then UIFx.menuKey=kc end
end
UIFx.btnPos=function()
local b=Cfg.btn
if type(b)=="table" and tonumber(b[1]) and tonumber(b[2]) and tonumber(b[3]) and tonumber(b[4]) then
return _U(math.clamp(b[1],0,1),b[2],math.clamp(b[3],0,1),b[4])
end
return _U(0,15,0.5,-25)
end
UIFx.autoScale=function()
local cam=workspace.CurrentCamera
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
return math.clamp(math.floor(math.min((vp.X - 24) / 480,(vp.Y - 24) / 340,1) * 100 + 0.5),60,130) / 100
end
On(UserInputService.InputChanged,function(i)
local d=UIFx.drag
if d and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then d.move(i.Position.X) end
end)
On(UserInputService.InputEnded,function(i)
local d=UIFx.drag
if d and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then UIFx.drag=nil d.stop(i.Position.X) end
end)

local function New(class,props,parent)
local o=Instance.new(class)
for k,v in pairs(props or {}) do o[k]=v end
if parent then o.Parent=parent end
return o
end
local function Corner(o,r) return New("UICorner",{CornerRadius=_D(0,r)},o) end
local function Stroke(o,c,t,tr) return New("UIStroke",{Color=c,Thickness=t or 1,Transparency=tr or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o) end
local function Tween(o,t,props,style,dir)
local tw=TweenService:Create(o,TweenInfo.new(UIFx.perf and 0 or t,style or Enum.EasingStyle.Quad,dir or Enum.EasingDirection.Out),props)
tw:Play()
return tw
end
local function Hover(btn,base,over)
btn.MouseEnter:Connect(function() Tween(btn,0.12,{BackgroundColor3=over}) end)
btn.MouseLeave:Connect(function() Tween(btn,0.12,{BackgroundColor3=base}) end)
end
local function SetBtn(b,text,color) b.Text=text Tween(b,0.15,{BackgroundColor3=color}) end

for _,getRoot in ipairs({function() return game:GetService("CoreGui") end,function() return LP:FindFirstChildOfClass("PlayerGui") end}) do
pcall(function()
local root=getRoot()
for _,n in ipairs({"Ce4FinalControl","Ce4FPS","ZrxFinalControl","ZrxFPS","main"}) do
local o=root:FindFirstChild(n)
if o then o:Destroy() end
end
end)
end

local ScreenGui=New("ScreenGui",{Name="ZrxFinalControl",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=999})
if not pcall(function() ScreenGui.Parent=game:GetService("CoreGui") end) then ScreenGui.Parent=LP:WaitForChild("PlayerGui") end

local Toasts=New("Frame",{BackgroundTransparency=1,Position=_U(1,-238,0,0),Size=_U(0,226,1,0)},ScreenGui)
New("UIListLayout",{Padding=_D(0,6),VerticalAlignment=Enum.VerticalAlignment.Bottom,SortOrder=Enum.SortOrder.LayoutOrder},Toasts)
New("UIPadding",{PaddingBottom=_D(0,18)},Toasts)
local toastN=0
local function Notify(title,msg,color,force)
if UIFx.noNotify and not force then return end
toastN=toastN + 1
color=color or T.Accent
local holder=New("Frame",{Size=_U(1,0,0,46),BackgroundTransparency=1,LayoutOrder=toastN},Toasts)
local f=New("Frame",{Size=_U(1,0,1,0),Position=_U(1,40,0,0),BackgroundColor3=T.Card,BackgroundTransparency=0.04,ClipsDescendants=true},holder)
Corner(f,9) Stroke(f,color,1,0.5)
Corner(New("Frame",{Position=_U(0,7,0.5,-14),Size=_U(0,3,0,28),BackgroundColor3=color,BorderSizePixel=0},f),2)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,18,0,6),Size=_U(1,-24,0,16),Text=title,TextColor3=T.Text,Font=_FB,TextSize=12,TextXAlignment=_XL},f)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,18,0,23),Size=_U(1,-24,0,16),Text=msg or "",TextColor3=T.Muted,Font=_FR,TextSize=11,TextXAlignment=_XL},f)
local prog=New("Frame",{Position=_U(0,0,1,-2),Size=_U(1,0,0,2),BackgroundColor3=color,BorderSizePixel=0},f)
Tween(f,0.4,{Position=_U(0,0,0,0)},_EB)
Tween(prog,2.4,{Size=_U(0,0,0,2)},Enum.EasingStyle.Linear)
task.delay(2.4,function()
Tween(f,0.3,{Position=_U(1,40,0,0)},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
task.wait(0.32) holder:Destroy()
end)
end

UIFx.err=function(name,e)
local t=tick()
local msg=tostring(e)
table.insert(UIFx.log,1,os.date("%H:%M:%S") .. "  [" .. tostring(name) .. "]  " .. msg)
while #UIFx.log > 20 do table.remove(UIFx.log) end
if UIFx.refreshLog then UIFx.refreshLog() end
if (UIFx.lastErr or 0) + 2 > t then return end
UIFx.lastErr=t
Notify(name,"Hata: " .. string.sub(msg:match("[^\n]*") or msg,1,60),T.Red,true)
end

local function FindPlayer(text)
text=string.lower(text or "")
if text=="" then Notify("Oyuncu adı boş","Önce bir isim yaz",T.Red) return nil end
for _,v in ipairs(Players:GetPlayers()) do
if v~=LP and (v.Name:lower():find(text,1,true) or v.DisplayName:lower():find(text,1,true)) then return v end
end
Notify("Bulunamadı","Eşleşen oyuncu yok",T.Red)
return nil
end

local ZrxToggle=New("TextButton",{
Name="ZrxToggle",BackgroundColor3=T.Card,Position=UIFx.btnPos(),Size=_U(0,50,0,50),
Text="ZRX",TextColor3=T.Accent,Font=_FK,TextSize=14,AutoButtonColor=false,Active=true,Draggable=true
},ScreenGui)
Corner(ZrxToggle,25)
local toggleStroke=Stroke(ZrxToggle,T.Accent,2,0.15)
local btnScale=New("UIScale",{Scale=0},ZrxToggle)
Tween(btnScale,0.6,{Scale=1},_EB)
ZrxToggle.MouseButton1Down:Connect(function() UIFx.downPos=ZrxToggle.AbsolutePosition Tween(btnScale,0.1,{Scale=0.88}) end)
ZrxToggle.MouseButton1Up:Connect(function() Tween(btnScale,0.3,{Scale=1},_EB) end)
ZrxToggle.InputEnded:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
local dp=UIFx.downPos
if dp and (ZrxToggle.AbsolutePosition - dp).Magnitude > 6 then
local p=ZrxToggle.Position
Cfg.btn={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset} SaveCfg()
end
end
end)

local userScale=UIFx.touch and math.min(LoadScale(),UIFx.autoScale()) or LoadScale()
local MainFrame=New("Frame",{
Name="MainFrame",BackgroundColor3=T.Bg,AnchorPoint=_V2(0.5,0.5),
Position=_U(0.5,0,0.5,0),Size=_U(0,480,0,340),Visible=false,Active=true,BorderSizePixel=0
},ScreenGui)
Corner(MainFrame,16)
UIFx.main=Stroke(MainFrame,Color3.new(1,1,1),1.6,0.2)
UIFx.mainGrad=New("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,T.Accent),ColorSequenceKeypoint.new(0.5,T.Stroke),ColorSequenceKeypoint.new(1,T.Accent2)})},UIFx.main)
New("UIGradient",{Color=ColorSequence.new(_C(255,255,255),_C(208,218,238)),Rotation=90},MainFrame)
local menuScale=New("UIScale",{Scale=userScale},MainFrame)
local menuOpen,menuToken,animating=false,0,false
local restPos=MainFrame.Position

local function setMenu(open)
menuOpen=open menuToken=menuToken + 1
local tk=menuToken
if not animating then restPos=MainFrame.Position end
animating=true
task.delay(0.4,function() if menuToken==tk then animating=false end end)
Tween(toggleStroke,0.25,{Color=open and T.Accent2 or T.Accent})
if open then
if not MainFrame.Visible then MainFrame.Position=restPos + _U(0,0,0,34) menuScale.Scale=userScale * 0.9 MainFrame.Visible=true end
Tween(MainFrame,0.42,{Position=restPos},_EB)
Tween(menuScale,0.42,{Scale=userScale},_EB)
else
Tween(MainFrame,0.2,{Position=restPos + _U(0,0,0,30)},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
Tween(menuScale,0.2,{Scale=userScale * 0.94},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
task.delay(0.22,function() if menuToken==tk then MainFrame.Visible=false MainFrame.Position=restPos menuScale.Scale=userScale end end)
end
end

ZrxToggle.MouseButton1Click:Connect(function()
local dp=UIFx.downPos
if dp and (ZrxToggle.AbsolutePosition - dp).Magnitude > 6 then return end
setMenu(not menuOpen)
end)
On(UserInputService.InputBegan,function(input,gp)
if input.UserInputType~=Enum.UserInputType.Keyboard then return end
if UIFx.bindWait then
local cb=UIFx.bindWait
UIFx.bindWait=nil
cb(input.KeyCode)
return
end
if gp then return end
if input.KeyCode==UIFx.menuKey then setMenu(not menuOpen) return end
for name,kc in pairs(UIFx.binds) do
if kc==input.KeyCode then
local t=UIFx.toggles[name]
if t then t.set(not t.get()) end
end
end
end)

local Header=New("Frame",{Size=_U(1,0,0,48),BackgroundColor3=T.Side,BorderSizePixel=0},MainFrame)
Corner(Header,16)
local glow=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},Header)
Corner(glow,16)
local glowGrad=New("UIGradient",{Color=ColorSequence.new(T.Accent,T.Accent2),Transparency=NumberSequence.new(0.88,1)},glow)
New("Frame",{Position=_U(0,0,1,-16),Size=_U(1,0,0,16),BackgroundColor3=T.Side,BorderSizePixel=0},Header)
local hLine=New("Frame",{Position=_U(0,0,0,48),Size=_U(1,0,0,1.5),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=3},MainFrame)
local hLineGrad=New("UIGradient",{Color=ColorSequence.new(T.Accent,T.Accent2),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.05),NumberSequenceKeypoint.new(0.55,0.65),NumberSequenceKeypoint.new(1,1)})},hLine)

local logo=New("TextLabel",{Position=_U(0,12,0.5,-13),Size=_U(0,40,0,26),BackgroundColor3=Color3.new(1,1,1),Text="ZRX",TextColor3=T.Bg,Font=_FK,TextSize=12},Header)
Corner(logo,9)
local logoGrad=New("UIGradient",{Color=ColorSequence.new(T.Accent,T.Accent2),Rotation=30},logo)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,60,0,7),Size=_U(0,130,0,17),Text="iamzroxt",TextColor3=T.Text,Font=_FB,TextSize=15,TextXAlignment=_XL},Header)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,60,0,25),Size=_U(0,130,0,13),Text="UI v2.6.1  •  lite glass",TextColor3=T.Muted,Font=_FR,TextSize=10,TextXAlignment=_XL},Header)

local function HBtn(parent,text,pos,size,hoverColor)
local b=New("TextButton",{Position=pos,Size=size,BackgroundColor3=T.Card2,Text=text,TextColor3=T.Text,Font=_FB,TextSize=12,AutoButtonColor=false},parent)
Corner(b,9) Stroke(b,T.Stroke,1,0.45) Hover(b,T.Card2,hoverColor)
return b
end
local closeBtn=HBtn(Header,"X",_U(1,-38,0.5,-14),_U(0,28,0,28),T.Red)
closeBtn.MouseButton1Click:Connect(function() setMenu(false) end)
local saveBtn=HBtn(Header,"💾",_U(1,-70,0.5,-14),_U(0,28,0,28),T.Blue)

local scaleListeners={}
local function applyScale(newScale,shouldSave)
local pct=math.clamp(math.floor(newScale * 100 + 0.5),60,130)
userScale=pct / 100
Tween(menuScale,0.12,{Scale=userScale})
for _,fn in ipairs(scaleListeners) do fn(pct) end
if shouldSave then
local saved=SaveScale(userScale)
Notify(saved and "Boyut Kaydedildi" or "Kayıt Bilgisi",saved and ("%" .. pct .. " olarak sabitlendi") or ("Executor dosya kaydı desteklemiyor (%" .. pct .. ")"),saved and T.Green or T.Orange)
end
end
saveBtn.MouseButton1Click:Connect(function() applyScale(userScale,true) end)

local fpsLabel=New("TextLabel",{Position=_U(1,-134,0.5,-11),Size=_U(0,58,0,22),BackgroundColor3=T.Card,Text="-- FPS",TextColor3=T.Green,Font=_FB,TextSize=10},Header)
Corner(fpsLabel,9) Stroke(fpsLabel,T.Stroke,1,0.5)
do
local frames,last=0,tick()
On(RunService.RenderStepped,function()
if not menuOpen then frames=0 last=tick() return end
frames=frames + 1
local now=tick()
if now - last>=0.5 then
local fps=math.floor(frames / (now - last))
fpsLabel.Text=fps .. " FPS"
fpsLabel.TextColor3=fps>=45 and T.Green or (fps>=25 and T.Orange or T.Red)
frames=0 last=now
end
end)
end

local pinned=false
do
local dragging,dragStart,startPos=false,nil,nil
Header.InputBegan:Connect(function(i)
if pinned then return end
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
dragging=true dragStart=i.Position startPos=MainFrame.Position
end
end)
On(UserInputService.InputChanged,function(i)
if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
local d=i.Position - dragStart
MainFrame.Position=_U(startPos.X.Scale,startPos.X.Offset + d.X,startPos.Y.Scale,startPos.Y.Offset + d.Y)
end
end)
On(UserInputService.InputEnded,function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)
end

local Side=New("Frame",{Position=_U(0,0,0,49),Size=_U(0,132,1,-49),BackgroundColor3=T.Side,BorderSizePixel=0},MainFrame)
Corner(Side,16)
New("Frame",{Size=_U(1,0,0,16),BackgroundColor3=T.Side,BorderSizePixel=0},Side)
New("Frame",{Position=_U(1,-16,0,0),Size=_U(0,16,1,0),BackgroundColor3=T.Side,BorderSizePixel=0},Side)
New("Frame",{Position=_U(1,-1,0,0),Size=_U(0,1,1,0),BackgroundColor3=T.Stroke,BackgroundTransparency=0.55,BorderSizePixel=0},Side)

local TabList=New("Frame",{Position=_U(0,0,0,8),Size=_U(1,0,1,-54),BackgroundTransparency=1,ZIndex=2},Side)
New("UIListLayout",{Padding=_D(0,2),SortOrder=Enum.SortOrder.LayoutOrder},TabList)
New("UIPadding",{PaddingLeft=_D(0,10),PaddingRight=_D(0,10)},TabList)

local userCard=New("Frame",{AnchorPoint=_V2(0,1),Position=_U(0,10,1,-10),Size=_U(1,-20,0,30),BackgroundColor3=T.Card},Side)
Corner(userCard,10) Stroke(userCard,T.Stroke,1,0.55)
local av=New("ImageLabel",{Position=_U(0,6,0.5,-10),Size=_U(0,20,0,20),BackgroundColor3=T.Card2,BorderSizePixel=0},userCard)
Corner(av,10)
local avDot=New("Frame",{AnchorPoint=_V2(1,1),Position=_U(1,1,1,1),Size=_U(0,7,0,7),BackgroundColor3=T.Accent,BorderSizePixel=0,ZIndex=3},av)
Corner(avDot,4)
task.spawn(function()
local ok,img=pcall(function() return Players:GetUserThumbnailAsync(LP.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size48x48) end)
if ok and img then av.Image=img end
end)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,33,0,0),Size=_U(1,-37,1,0),Text=LP.DisplayName,TextColor3=T.Text,Font=_FM,TextSize=10,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},userCard)

local indicator=New("Frame",{Position=_U(0,10,0,8),Size=_U(1,-20,0,28),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=1},Side)
Corner(indicator,10)
local indGrad=New("UIGradient",{Color=ColorSequence.new(T.Accent,T.Accent2),Transparency=NumberSequence.new(0.75,0.92)},indicator)
local indBar=New("Frame",{AnchorPoint=_V2(0,0.5),Position=_U(0,0,0.5,0),Size=_U(0,3,0,16),BackgroundColor3=T.Accent,BorderSizePixel=0},indicator)
Corner(indBar,2)

local searchBar=New("Frame",{Position=_U(0,142,0,56),Size=_U(1,-152,0,28),BackgroundColor3=T.Card},MainFrame)
Corner(searchBar,9) UIFx.sb=Stroke(searchBar,T.Stroke,1,0.45)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,9,0,0),Size=_U(0,18,1,0),Text="🔍",TextColor3=T.Muted,Font=_FR,TextSize=11},searchBar)
local searchBox=New("TextBox",{
BackgroundTransparency=1,Position=_U(0,28,0,0),Size=_U(1,-52,1,0),
PlaceholderText="Özellik ara...",PlaceholderColor3=T.Muted,Text="",TextColor3=T.Text,Font=_FR,TextSize=11,TextXAlignment=_XL,ClearTextOnFocus=false
},searchBar)
local clearSearch=New("TextButton",{
AnchorPoint=_V2(1,0.5),Position=_U(1,-6,0.5,0),Size=_U(0,18,0,18),
BackgroundColor3=T.Card2,Text="×",TextColor3=T.Muted,Font=_FB,TextSize=12,AutoButtonColor=false,Visible=false
},searchBar)
Corner(clearSearch,6)
searchBox.Focused:Connect(function() Tween(UIFx.sb,0.15,{Color=T.Accent,Transparency=0}) Tween(searchBar,0.15,{BackgroundColor3=T.Card2}) end)
searchBox.FocusLost:Connect(function() Tween(UIFx.sb,0.15,{Color=T.Stroke,Transparency=0.45}) Tween(searchBar,0.15,{BackgroundColor3=T.Card}) end)

local Content=New("Frame",{Position=_U(0,142,0,90),Size=_U(1,-152,1,-98),BackgroundTransparency=1},MainFrame)
local tabDefs={
{"Player","👤",T.Accent,"Karakter ve hareket ayarları"},{"Visual","👁",T.Blue,"Görüş, ESP ve kamera"},
{"Combat","⚔",T.Red,"Uçuş ve ışınlanma"},{"Misc","⚙",T.Purple,"Sistem, sunucu ve menü"},
{"Troll","😈",_C(255,120,200),"Eğlence araçları"},
{"Players","👥",T.Orange,"Oyuncu listesi ve hızlı eylemler"},
{"Favoriler","⭐",_C(255,210,70),"Sık kullandığın özellikler"},
{"Tuşlar","🔘",_C(120,200,255),"Ekranda yuvarlak kısayol tuşları"},
}
local Pages,PageName,ActiveCount,searchableItems={},{},{},{}

for _,d in ipairs(tabDefs) do
local f=New("ScrollingFrame",{
Size=_U(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,
ScrollBarThickness=3,ScrollBarImageColor3=T.Accent,CanvasSize=_U(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false
},Content)
New("UIListLayout",{Padding=_D(0,10),HorizontalAlignment=Enum.HorizontalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder},f)
New("UIPadding",{PaddingTop=_D(0,2),PaddingBottom=_D(0,8),PaddingRight=_D(0,5)},f)
Pages[d[1]]=f PageName[f]=d[1] searchableItems[f]={}
end

UIFx.sp=New("ScrollingFrame",{Name="SearchPage",Size=_U(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=T.Accent,CanvasSize=_U(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false},Content)
New("UIListLayout",{Padding=_D(0,10),HorizontalAlignment=Enum.HorizontalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder},UIFx.sp)
New("UIPadding",{PaddingTop=_D(0,2),PaddingBottom=_D(0,8),PaddingRight=_D(0,5)},UIFx.sp)
UIFx.nr=New("TextLabel",{Size=_U(1,0,0,40),BackgroundTransparency=1,Text="Sonuç bulunamadı",TextColor3=T.Muted,Font=_FM,TextSize=12,LayoutOrder=1000000,Visible=false},UIFx.sp)

local function applySearchFilter()
local q=string.lower(searchBox.Text or "")
local searching=(q~="")
clearSearch.Visible=searching
UIFx.searching=searching
local count=0
for ti,d in ipairs(tabDefs) do
local page=Pages[d[1]]
for _,entry in ipairs(searchableItems[page]) do
local h=entry.holder
if searching then
if entry.keyword:find(q,1,true) or string.lower(d[1]):find(q,1,true) then
h.Parent=UIFx.sp h.LayoutOrder=ti * 1000 + entry.order h.Visible=true count=count + 1
else
h.Parent=entry.home h.LayoutOrder=entry.order h.Visible=false
end
else
h.Parent=entry.home h.LayoutOrder=entry.order h.Visible=not (entry.sec and entry.sec.collapsed)
end
end
end
if not searching and UIFx.applyFavOrder then UIFx.applyFavOrder() end
UIFx.sp.Visible=searching
UIFx.nr.Visible=searching and count==0
if searching then
for _,p in pairs(Pages) do p.Visible=false end
UIFx.sp.CanvasPosition=Vector2.zero
elseif UIFx.curTab and Pages[UIFx.curTab] then
Pages[UIFx.curTab].Visible=true
end
end
searchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter)
clearSearch.MouseButton1Click:Connect(function() searchBox.Text="" end)

local TabButtons,tabIndex,CardsOf={},{},{}
local currentTab,PITCH=nil,30
local function SelectTab(name)
local first=(currentTab==nil)
currentTab=name UIFx.curTab=name
if name=="Players" and UIFx.rebuildPlayers then UIFx.rebuildPlayers() end
if name=="Favoriler" and UIFx.rebuildFavs then UIFx.rebuildFavs() end
if searchBox.Text~="" then searchBox.Text="" end
for n,p in pairs(Pages) do p.Visible=(n==name) end
for n,t in pairs(TabButtons) do
local on=(n==name)
Tween(t.label,0.2,{TextColor3=on and T.Text or T.Muted})
Tween(t.chip,0.25,{BackgroundColor3=on and t.color or T.Card2})
end
Tween(indicator,first and 0 or 0.42,{Position=_U(0,10,0,8 + (tabIndex[name] - 1) * PITCH)},_EB)
Tween(indBar,0.3,{BackgroundColor3=TabButtons[name].color})
for i,c in ipairs(UIFx.perf and {} or CardsOf[Pages[name]] or {}) do
c.Position=_U(0,0,0,18)
task.delay(i * 0.03,function() Tween(c,0.35,{Position=_U(0,0,0,0)},_EQ) end)
end
end

for i,d in ipairs(tabDefs) do
tabIndex[d[1]]=i
local btn=New("TextButton",{Size=_U(1,0,0,28),BackgroundTransparency=1,Text="",AutoButtonColor=false,LayoutOrder=i},TabList)
local chip=New("Frame",{Position=_U(0,8,0.5,-11),Size=_U(0,22,0,22),BackgroundColor3=T.Card2},btn)
Corner(chip,7)
New("TextLabel",{BackgroundTransparency=1,Size=_U(1,0,1,0),Text=d[2],TextColor3=T.Text,Font=_FB,TextSize=12},chip)
local label=New("TextLabel",{BackgroundTransparency=1,Position=_U(0,38,0,0),Size=_U(1,-40,1,0),Text=d[1],TextColor3=T.Muted,Font=_FM,TextSize=12,TextXAlignment=_XL},btn)
local dot=New("Frame",{AnchorPoint=_V2(1,0.5),Position=_U(1,-8,0.5,0),Size=_U(0,6,0,6),BackgroundColor3=d[3],BackgroundTransparency=1,BorderSizePixel=0},btn)
Corner(dot,3)
TabButtons[d[1]]={chip=chip,label=label,color=d[3],dot=dot}
btn.MouseEnter:Connect(function() if currentTab~=d[1] then Tween(label,0.15,{TextColor3=_C(190,204,232)}) end end)
btn.MouseLeave:Connect(function() if currentTab~=d[1] then Tween(label,0.15,{TextColor3=T.Muted}) end end)
btn.MouseButton1Click:Connect(function() SelectTab(d[1]) end)
end

local function OthersList()
local list={}
for _,p in ipairs(Players:GetPlayers()) do if p~=LP then table.insert(list,p) end end
table.sort(list,function(x,y) return x.Name < y.Name end)
return list
end

local pickerCb=nil
local Picker=New("TextButton",{Visible=false,Size=_U(1,0,1,0),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.45,Text="",AutoButtonColor=false,ZIndex=20},MainFrame)
Corner(Picker,16)
local PBox=New("Frame",{AnchorPoint=_V2(0.5,0.5),Position=_U(0.5,0,0.5,0),Size=_U(0,264,0,240),BackgroundColor3=T.Card,Active=true},Picker)
Corner(PBox,14) Stroke(PBox,T.Stroke,1.2,0.2)
local pScale=New("UIScale",{},PBox)
UIFx.pTitle=New("TextLabel",{BackgroundTransparency=1,Position=_U(0,14,0,8),Size=_U(1,-60,0,20),Text="Oyuncu Seç",TextColor3=T.Text,Font=_FB,TextSize=14,TextXAlignment=_XL},PBox)
local pClose=New("TextButton",{Position=_U(1,-38,0,6),Size=_U(0,26,0,24),BackgroundColor3=T.Card2,Text="X",TextColor3=T.Text,Font=_FB,TextSize=12,AutoButtonColor=false},PBox)
Corner(pClose,8)
local pList=New("ScrollingFrame",{Position=_U(0,10,0,38),Size=_U(1,-20,1,-48),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=T.Accent,CanvasSize=_U(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},PBox)
New("UIListLayout",{Padding=_D(0,4)},pList)

local function ClosePicker() Tween(pScale,0.15,{Scale=0.9}) task.delay(0.15,function() Picker.Visible=false end) end
pClose.MouseButton1Click:Connect(ClosePicker) Picker.MouseButton1Click:Connect(ClosePicker)

local function OpenPicker(cb)
UIFx.pTitle.Text="Oyuncu Seç"
pickerCb=cb
for _,c in ipairs(pList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
local list=OthersList()
if #list==0 then Notify("Oyuncu","Başka oyuncu yok",T.Red) return end
for _,p in ipairs(list) do
local b=New("TextButton",{Size=_U(1,-4,0,30),BackgroundColor3=T.Card2,Text="  " .. p.DisplayName .. "  (@" .. p.Name .. ")",TextColor3=T.Text,Font=_FM,TextSize=11,TextXAlignment=_XL,AutoButtonColor=false,TextTruncate=Enum.TextTruncate.AtEnd},pList)
Corner(b,8) Hover(b,T.Card2,T.Stroke)
b.MouseButton1Click:Connect(function() ClosePicker() if pickerCb then pickerCb(p) end end)
end
pScale.Scale=0.9 Picker.Visible=true Tween(pScale,0.25,{Scale=1},_EB)
end

local function Holder(parent,h,keyword)
local f=New("Frame",{Size=_U(1,0,0,h),BackgroundTransparency=1,LayoutOrder=#parent:GetChildren()},parent)
local sec=UIFx.curSec[parent]
if sec then table.insert(sec.items,f) f.Visible=not sec.collapsed end
if keyword and searchableItems[parent] then table.insert(searchableItems[parent],{holder=f,keyword=string.lower(keyword),home=parent,order=f.LayoutOrder,sec=sec}) end
return f
end

UIFx.DynList=function(page)
local c=New("Frame",{Size=_U(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=#page:GetChildren()},page)
New("UIListLayout",{Padding=_D(0,7),SortOrder=Enum.SortOrder.LayoutOrder},c)
local sec=UIFx.curSec[page]
if sec then table.insert(sec.items,c) c.Visible=not sec.collapsed end
return c
end

UIFx.RegItem=function(name,kind,page,card)
if UIFx.noFav[name] then return end
local h=card.Parent
UIFx.items[name]={kind=kind,page=page,holder=h,order=h.LayoutOrder}
end
UIFx.isFav=function(name) return UIFx.favIdx[name]~=nil end
UIFx.applyFavOrder=function()
local idx={}
for i,n in ipairs(UIFx.favs) do idx[n]=i end
UIFx.favIdx=idx
if UIFx.searching then return end
for n,it in pairs(UIFx.items) do
local i=idx[n]
it.holder.LayoutOrder=i and (-1000 + i) or it.order
end
end
UIFx.toggleFav=function(name)
local pos
for i,n in ipairs(UIFx.favs) do if n==name then pos=i break end end
if pos then table.remove(UIFx.favs,pos) else table.insert(UIFx.favs,name) end
SaveCfg()
UIFx.applyFavOrder()
for _,e in ipairs(UIFx.favOverlays) do e.paint() end
if UIFx.rebuildFavs then UIFx.rebuildFavs() end
end
UIFx.FavOverlay=function(card,name)
if UIFx.noFav[name] then return end
local ov=New("TextButton",{Size=_U(1,0,1,0),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.55,Text="",AutoButtonColor=false,Visible=UIFx.favMode==true,ZIndex=20},card)
Corner(ov,12)
local star=New("TextLabel",{AnchorPoint=_V2(1,0.5),Position=_U(1,-14,0.5,0),Size=_U(0,30,0,30),BackgroundTransparency=1,Text="",Font=_FB,TextSize=22,ZIndex=21},ov)
local e={ov=ov,name=name}
e.paint=function()
local f=UIFx.isFav(name)
star.Text=f and "★" or "☆"
star.TextColor3=f and _C(255,210,70) or T.Muted
end
e.paint()
table.insert(UIFx.favOverlays,e)
ov.MouseButton1Click:Connect(function() UIFx.toggleFav(name) end)
end
UIFx.MiniSlider=function(parent,name,w,owner)
local info=UIFx.sinfo[name]
if not info then return nil end
local f=New("Frame",{Name="QS",Size=w and _U(0,w,0,30) or _U(1,0,0,30),BackgroundTransparency=1},parent)
New("TextLabel",{BackgroundTransparency=1,Size=_U(1,-34,0,13),Text=name,TextColor3=T.Text,Font=_FM,TextSize=9,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},f)
local val=New("TextLabel",{AnchorPoint=_V2(1,0),Position=_U(1,0,0,0),Size=_U(0,32,0,13),BackgroundTransparency=1,Text="",TextColor3=T.Accent,Font=_FB,TextSize=9,TextXAlignment=Enum.TextXAlignment.Right},f)
local track=New("Frame",{Position=_U(0,0,0,18),Size=_U(1,0,0,7),BackgroundColor3=T.Bg,BorderSizePixel=0},f)
Corner(track,4)
local fill=New("Frame",{Size=_U(0,0,1,0),BackgroundColor3=T.Accent,BorderSizePixel=0},track)
Corner(fill,4)
local hit=New("TextButton",{Position=_U(0,0,0,10),Size=_U(1,0,0,20),BackgroundTransparency=1,Text=""},f)
local function paint(v)
local rel=math.clamp((v - info.min) / (info.max - info.min),0,1)
fill.Size=_U(rel,0,1,0)
val.Text=tostring(v)
end
paint(info.get())
UIFx.sviews[owner]=UIFx.sviews[owner] or {}
UIFx.sviews[owner][name]=paint
local function findScroll(o)
while o do
if o:IsA("ScrollingFrame") then return o end
o=o.Parent
end
end
local function fromX(x,final)
local rel=math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X,1),0,1)
info.set(info.min + rel * (info.max - info.min),final)
end
hit.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
if UIFx.drag then UIFx.drag.stop(nil) end
local sf=findScroll(f)
if sf then sf.ScrollingEnabled=false end
fromX(i.Position.X,false)
UIFx.drag={
move=function(x) fromX(x,false) end,
stop=function(x)
if sf then sf.ScrollingEnabled=true end
if x then fromX(x,true) end
end,
}
end
end)
return f
end

local function Reg(page,c,noDepth)
CardsOf[page]=CardsOf[page] or {}
table.insert(CardsOf[page],c)
end

local function PressFx(btn,host)
local sc=New("UIScale",{},host)
btn.MouseButton1Down:Connect(function() Tween(sc,0.08,{Scale=0.97}) end)
btn.MouseButton1Up:Connect(function() Tween(sc,0.25,{Scale=1},_EB) end)
btn.MouseLeave:Connect(function() Tween(sc,0.2,{Scale=1}) end)
end

local CARD_HOVER=_C(22,31,54)
local ICONS={
{"walk","🏃","footprints"},{"jump","⬆","arrow-up"},{"clip","👻","ghost"},{"havada","☁","cloud"},{"shiftlock","🔒","lock"},{"ragdoll","🛡","shield"},
{"esp","🎯","crosshair"},{"fov","🎥","camera"},{"zoom","🔭","zoom-in"},{"fullbright","💡","sun"},{"kafaya","💺","armchair"},{"izle","📺","tv"},
{"fly","🕊","feather"},{"ışınlan","✨","sparkles"},{"afk","⏱","timer"},{"booster","⚡","zap"},{"fps","📊","gauge"},{"rejoin","🔄","refresh-cw"},
{"hop","🌐","globe"},{"click","📍","mouse-pointer-click"},{"konum","📍","map-pin"},{"gravity","🌍","orbit"},{"void","🕳","circle-dot"},{"sıfırla","💀","skull"},{"saat","🕒","clock"},{"sis","☁","cloud-fog"},{"job","🔑","key"},{"tema","🎨","palette"},{"ayarları sil","❌","trash"},{"boyut","📐","scaling"},{"sabitle","📌","pin"},{"spin","🌀","rotate-cw"},{"etraf","🌀","orbit"},{"profil","💾","save"},{"tuşunu","⌨","keyboard"},{"opak","🪟","contrast"},{"performans","⚡","gauge"},{"bildirim","🔔","bell"},{"sığdır","📱","smartphone"},{"hızlı","🚀","rocket"},{"aktif","📋","list-checks"},{"yenile","🔄","refresh-cw"},{"hata","🐞","bug"},{"favori","⭐","star"},{"tuş","🔘","circle-dot"},{"lucide","✨","sparkles"},
}
local function IconChip(parent,text,x,y)
local ic,ln,l="▪",nil,string.lower(text)
for _,p in ipairs(ICONS) do if l:find(p[1],1,true) then ic=p[2] ln=p[3] break end end
local chip=New("Frame",{Position=_U(0,x,0,y),Size=_U(0,24,0,24),BackgroundColor3=T.Card2},parent)
Corner(chip,8)
local lbl=New("TextLabel",{BackgroundTransparency=1,Size=_U(1,0,1,0),Text=ic,TextColor3=T.Text,Font=_FB,TextSize=12},chip)
local e={chip=chip,lbl=lbl,name=ln}
table.insert(UIFx.chips,e)
if ln and UIFx.iconReg then UIFx.attachIcon(e) end
end

-- Lucide ikon desteği (isteğe bağlı): sadece koordinat VERİSİ okunur, uzaktan kod çalıştırılmaz
UIFx.iconURL="https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"
UIFx.iconCache="ZrxHub_icons.json"
UIFx.attachIcon=function(e)
if e.img or not UIFx.iconReg or not UIFx.sheets then return end
local r=UIFx.iconReg[e.name]
local sheet=r and UIFx.sheets[r[1]]
if not sheet then return end
local img=New("ImageLabel",{BackgroundTransparency=1,AnchorPoint=_V2(0.5,0.5),Position=_U(0.5,0,0.5,0),Size=_U(0,16,0,16),Image=sheet,ImageRectOffset=_V2(r[2],r[3]),ImageRectSize=_V2(24,24),ImageColor3=T.Text,Visible=false},e.chip)
e.img=img
e.sheetIdx=r[1]
if UIFx.lucideOn and UIFx.sheetOK[r[1]] then img.Visible=true e.lbl.Visible=false end
end
UIFx.flipIcons=function()
for _,e in ipairs(UIFx.chips) do
if e.img then
local on=(UIFx.lucideOn==true) and (UIFx.sheetOK[e.sheetIdx]==true)
e.img.Visible=on
e.lbl.Visible=not on
end
end
end
UIFx.ParseIcons=function(src)
local want={}
for _,p in ipairs(ICONS) do if p[3] then want[p[3]]=true end end
local _,b=string.find(src,"local icons = {{",1,true)
if not b then return nil end
local c=string.find(src,"},{if USE_CUSTOM_SPRITES",b,true)
if not c then return nil end
local byIndex,total={},0
for n in string.gmatch(string.sub(src,b,c),'"([^"]+)"') do
total=total + 1
if want[n] then byIndex[total]=n end
end
local d=string.find(src,"[48]={",c,true)
if not d then return nil end
local ids={}
for id in string.gmatch(string.sub(src,c,d),"rbxassetid://(%d+)") do ids[#ids + 1]="rbxassetid://" .. id end
if #ids < 2 then return nil end
local map,count={},0
for sh,x,y in string.gmatch(string.sub(src,d),"{(%d+),{24,24},{(%d+),(%d+)}}") do
count=count + 1
local n=byIndex[count]
if n then map[n]={tonumber(sh),tonumber(x),tonumber(y)} end
end
if count~=total or next(map)==nil then return nil end
return {ids=ids,map=map}
end
UIFx.ApplyIconData=function(data)
UIFx.sheets=data.ids
UIFx.iconReg=data.map
for _,e in ipairs(UIFx.chips) do if e.name then UIFx.attachIcon(e) end end
task.spawn(function()
for idx,url in ipairs(UIFx.sheets) do
local probe=New("ImageLabel",{BackgroundTransparency=1,Size=_U(0,2,0,2),ImageTransparency=0.99,Image=url},ScreenGui)
pcall(function() game:GetService("ContentProvider"):PreloadAsync({probe}) end)
local waited=0
while not probe.IsLoaded and waited < 5 do task.wait(0.25) waited=waited + 0.25 end
UIFx.sheetOK[idx]=probe.IsLoaded
probe:Destroy()
end
UIFx.flipIcons()
end)
end
UIFx.LoadIcons=function()
UIFx.lucideOn=true
if UIFx.iconReg then UIFx.flipIcons() return end
task.spawn(function()
local data
if type(isfile)=="function" and type(readfile)=="function" then
local ok,raw=pcall(function() if isfile(UIFx.iconCache) then return readfile(UIFx.iconCache) end end)
if ok and raw then
local dok,d=pcall(function() return HttpService:JSONDecode(raw) end)
if dok and type(d)=="table" and type(d.ids)=="table" and type(d.map)=="table" then data=d end
end
end
if not data then
local ok,src=pcall(function() return game:HttpGet(UIFx.iconURL) end)
if ok and type(src)=="string" then
data=UIFx.ParseIcons(src)
if data and type(writefile)=="function" then pcall(function() writefile(UIFx.iconCache,HttpService:JSONEncode(data)) end) end
end
end
if not data then
UIFx.lucideOn=false
Notify("Lucide","İkonlar indirilemedi, emoji kullanılıyor",T.Orange,true)
return
end
UIFx.ApplyIconData(data)
end)
end

local sectionUpdaters={}
local function CreateSection(parent,text)
local upperText=string.upper(text)
local key=tostring(PageName[parent]) .. ":" .. text
local sec={items={},collapsed=Cfg.collapsed[key]==true}
UIFx.curSec[parent]=sec
local l=New("TextButton",{
Size=_U(1,0,0,30),BackgroundTransparency=1,RichText=true,AutoButtonColor=false,
Text="",TextColor3=T.Muted,Font=_FB,TextSize=10,TextXAlignment=_XL,LayoutOrder=#parent:GetChildren()
},parent)
local function refresh()
l.Text='<font color="' .. ACC .. '">▍</font> ' .. upperText .. '  <font color="' .. ACC2 .. '">' .. (sec.collapsed and "▸" or "▾") .. '</font>'
end
refresh()
New("UIPadding",{PaddingLeft=_D(0,6),PaddingTop=_D(0,14)},l)
local ln=New("Frame",{Position=_U(0,0,1,-1),Size=_U(1,0,0,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},l)
local lnGrad=New("UIGradient",{Color=ColorSequence.new(T.Accent,T.Accent2),Transparency=NumberSequence.new(0.72,1)},ln)
l.MouseButton1Click:Connect(function()
sec.collapsed=not sec.collapsed
Cfg.collapsed[key]=sec.collapsed or nil
SaveCfg()
refresh()
for _,f in ipairs(sec.items) do f.Visible=not sec.collapsed end
end)
table.insert(sectionUpdaters,function()
refresh()
lnGrad.Color=ColorSequence.new(T.Accent,T.Accent2)
end)
return l
end

local toggleUpdaters={}
local function CreateToggleButton(parent,text,callback)
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(parent,42,text))
Corner(card,12)
local cStroke=Stroke(card,T.Stroke,1,0.55)
Reg(parent,card)
local lamp=New("Frame",{AnchorPoint=_V2(0,0.5),Position=_U(0,0,0.5,0),Size=_U(0,3,0,0),BackgroundColor3=T.Accent,BorderSizePixel=0},card)
Corner(lamp,2) IconChip(card,text,10,9)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,0),Size=_U(1,-110,1,0),Text=text,TextColor3=T.Text,Font=_FM,TextSize=12,TextXAlignment=_XL},card)
local keyLbl=New("TextLabel",{AnchorPoint=_V2(1,0.5),Position=_U(1,-58,0.5,0),Size=_U(0,34,0,14),BackgroundTransparency=1,Text="",TextColor3=T.Muted,Font=_FM,TextSize=9},card)
local track=New("Frame",{AnchorPoint=_V2(1,0.5),Position=_U(1,-12,0.5,0),Size=_U(0,38,0,20),BackgroundColor3=T.Card2},card)
Corner(track,10)
local knob=New("Frame",{AnchorPoint=_V2(0,0.5),Position=_U(0,3,0.5,0),Size=_U(0,14,0,14),BackgroundColor3=T.Muted},track)
Corner(knob,7)
local hit=New("TextButton",{BackgroundTransparency=1,Size=_U(1,0,1,0),Text="",ZIndex=5},card)
PressFx(hit,card)
local active=false
local function base() return active and T.Card:Lerp(T.Accent,0.1) or T.Card end
card.MouseEnter:Connect(function() Tween(card,0.12,{BackgroundColor3=active and T.Card:Lerp(T.Accent,0.17) or CARD_HOVER}) Tween(cStroke,0.12,{Transparency=0.2}) end)
card.MouseLeave:Connect(function() Tween(card,0.12,{BackgroundColor3=base()}) Tween(cStroke,0.12,{Transparency=0.55}) end)
local reverting=false
local function setState(v,quiet)
if v==active then return end
active=v
ActiveCount[parent]=(ActiveCount[parent] or 0) + (v and 1 or -1)
local tb=TabButtons[PageName[parent]]
if tb then Tween(tb.dot,0.25,{BackgroundTransparency=ActiveCount[parent] > 0 and 0 or 1}) end
Tween(track,0.22,{BackgroundColor3=v and T.Accent or T.Card2})
Tween(knob,0.32,{Position=v and _U(1,-17,0.5,0) or _U(0,3,0.5,0),BackgroundColor3=v and T.Bg or T.Muted},_EB)
Tween(lamp,0.3,{Size=_U(0,3,0,v and 18 or 0)},_EB) Tween(cStroke,0.25,{Color=v and T.Accent or T.Stroke}) Tween(card,0.25,{BackgroundColor3=base()})
local ok,err=xpcall(callback,UIFx.tb,v)
if not ok then
UIFx.err(text,err)
if v and not reverting then reverting=true setState(false,true) reverting=false end
return
end
if UIFx.onToggle then UIFx.onToggle(text,v) end
if not NOSAVE[text] then Cfg.tog[text]=v SaveCfg() end
if not quiet then Notify(text,v and "Açıldı" or "Kapandı",v and T.Green or T.Red) end
end
UIFx.toggles[text]={set=setState,get=function() return active end}

local function showKey()
local kc=UIFx.binds[text]
keyLbl.Text=kc and ("[" .. kc.Name .. "]") or ""
end
do
local n=Cfg.binds[text]
if n then
local ok,kc=pcall(function() return Enum.KeyCode[n] end)
if ok and kc then UIFx.binds[text]=kc end
end
showKey()
end
local function startBind()
Notify(text,"Bir tuşa bas (ESC = sil)",T.Blue)
UIFx.bindWait=function(kc)
if kc==Enum.KeyCode.Escape then
UIFx.binds[text]=nil Cfg.binds[text]=nil
else
UIFx.binds[text]=kc Cfg.binds[text]=kc.Name
end
SaveCfg() showKey()
Notify(text,UIFx.binds[text] and ("Kısayol: " .. UIFx.binds[text].Name) or "Kısayol silindi",T.Blue)
end
end
local pressId,longDone=0,false
hit.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton2 then startBind() return end
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
pressId=pressId + 1
local id,y0=pressId,hit.AbsolutePosition.Y
longDone=false
task.delay(0.8,function()
if pressId==id and math.abs(hit.AbsolutePosition.Y - y0) < 6 then longDone=true startBind() end
end)
end
end)
hit.InputEnded:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then pressId=pressId + 1 end
end)
hit.MouseButton1Click:Connect(function()
if longDone then longDone=false return end
setState(not active)
end)
UIFx.RegItem(text,"toggle",parent,card)
UIFx.FavOverlay(card,text)
if Cfg.tog[text] and not NOSAVE[text] then task.defer(setState,true,true) end
table.insert(toggleUpdaters,function() lamp.BackgroundColor3=T.Accent cStroke.Color=active and T.Accent or T.Stroke card.BackgroundColor3=base() if active then track.BackgroundColor3=T.Accent end end)
end

local function CreateButton(parent,text,color,callback)
local card=New("TextButton",{Size=_U(1,0,1,0),BackgroundColor3=T.Card,Text="",AutoButtonColor=false},Holder(parent,42,text))
Corner(card,12)
local cStroke=Stroke(card,T.Stroke,1,0.55)
Reg(parent,card)
local stripe=New("Frame",{AnchorPoint=_V2(0,0.5),Position=_U(0,0,0.5,0),Size=_U(0,3,0,18),BackgroundColor3=color,BorderSizePixel=0},card)
Corner(stripe,2)
if color==T.Green then
UIFx.Themed(stripe,"BackgroundColor3")
table.insert(UIFx.themed,function(o,n) if color==o then color=n end end)
end
IconChip(card,text,10,9)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,0),Size=_U(1,-72,1,0),Text=text,TextColor3=T.Text,Font=_FM,TextSize=12,TextXAlignment=_XL},card)
local arrow=New("TextLabel",{AnchorPoint=_V2(1,0.5),Position=_U(1,-12,0.5,0),Size=_U(0,16,0,16),BackgroundTransparency=1,Text="›",TextColor3=T.Muted,Font=_FB,TextSize=18},card)
card.MouseEnter:Connect(function() Tween(card,0.12,{BackgroundColor3=CARD_HOVER}) Tween(cStroke,0.12,{Transparency=0.2}) Tween(arrow,0.2,{Position=_U(1,-8,0.5,0),TextColor3=color}) end)
card.MouseLeave:Connect(function() Tween(card,0.12,{BackgroundColor3=T.Card}) Tween(cStroke,0.12,{Transparency=0.55}) Tween(arrow,0.2,{Position=_U(1,-12,0.5,0),TextColor3=T.Muted}) end)
PressFx(card,card)
local function run()
Tween(card,0.08,{BackgroundColor3=color})
task.delay(0.1,function() Tween(card,0.25,{BackgroundColor3=T.Card}) end)
local ok,r=xpcall(callback,UIFx.tb)
if not ok then UIFx.err(text,r) elseif r~=false then Notify(text,"Çalıştırıldı",color) end
end
UIFx.runners[text]=run
card.MouseButton1Click:Connect(function() run() end)
UIFx.RegItem(text,"button",parent,card)
UIFx.FavOverlay(card,text)
end

local adjusterUpdaters={}
local function CreateAdjuster(parent,title,default,step,callback,minV,maxV,syncFn)
local mn,mx=minV or 0,maxV or math.max(default * 8,10)
local st,cur=math.max(1,math.floor(step / 5)),default
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(parent,64,title))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(parent,card) IconChip(card,title,10,6)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,8),Size=_U(1,-172,0,18),Text=title,TextColor3=T.Text,Font=_FM,TextSize=12,TextXAlignment=_XL},card)
local function small(txt,x)
local b=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,x,0,UIFx.touch and 6 or 8),Size=_U(0,UIFx.touch and 26 or 20,0,UIFx.touch and 22 or 18),BackgroundColor3=T.Card2,Text=txt,TextColor3=T.Text,Font=_FB,TextSize=12,AutoButtonColor=false},card)
Corner(b,6) Hover(b,T.Card2,T.Stroke) return b
end
local plusB=small("+",-12)
local valLbl=New("TextLabel",{AnchorPoint=_V2(1,0),Position=_U(1,UIFx.touch and -42 or -34,0,8),Size=_U(0,42,0,18),BackgroundColor3=T.Bg,Text=tostring(default),TextColor3=T.Accent,Font=_FB,TextSize=12},card)
Corner(valLbl,6)
local minusB=small("-",UIFx.touch and -88 or -78)
local reset=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,UIFx.touch and -118 or -102,0,UIFx.touch and 6 or 8),Size=_U(0,UIFx.touch and 26 or 20,0,UIFx.touch and 22 or 18),BackgroundColor3=T.Card2,Text="R",TextColor3=T.Accent,Font=_FB,TextSize=11,AutoButtonColor=false},card)
Corner(reset,6)
local track=New("Frame",{Position=_U(0,14,0,41),Size=_U(1,-28,0,8),BackgroundColor3=T.Bg,BorderSizePixel=0},card)
Corner(track,4)
local rel0=math.clamp((default - mn) / (mx - mn),0,1)
local fill=New("Frame",{Size=_U(rel0,0,1,0),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},track)
Corner(fill,4)
local fillGrad=New("UIGradient",{Color=ColorSequence.new(T.Accent,T.Accent2)},fill)
local knob=New("Frame",{AnchorPoint=_V2(0.5,0.5),Position=_U(rel0,0,0.5,0),Size=_U(0,14,0,14),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},track)
Corner(knob,9)
local kStroke=Stroke(knob,T.Accent,2,0.5)
local bubble=New("TextLabel",{AnchorPoint=_V2(0.5,1),Position=_U(rel0,0,0,-6),Size=_U(0,38,0,18),BackgroundColor3=T.Accent,TextColor3=T.Bg,Text=tostring(default),Font=_FB,TextSize=11,Visible=false,ZIndex=5},track)
Corner(bubble,6)
local hit=New("TextButton",{Position=_U(0,0,0,28),Size=_U(1,0,0,34),BackgroundTransparency=1,Text=""},card)

local function apply(v,fire,final)
v=math.clamp(math.floor((math.clamp(v,mn,mx) - mn) / st + 0.5) * st + mn,mn,mx)
v=math.clamp(tonumber(string.format("%.3f",v)),mn,mx)
cur=v valLbl.Text=tostring(v)
local rel=(v - mn) / (mx - mn)
fill.Size=_U(rel,0,1,0) knob.Position=_U(rel,0,0.5,0) bubble.Text=tostring(v) bubble.Position=_U(rel,0,0,-6)
UIFx.onSlider(title,v)
if fire then
local ok,e=xpcall(callback,UIFx.tb,v,final)
if not ok then UIFx.err(title,e) end
if final and not NOSAVE[title] then Cfg.vals[title]=v SaveCfg() end
end
end
local function fromX(x,final) apply(mn + math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X,1),0,1) * (mx - mn),true,final) end
local function lockScroll(v)
local sf=card.Parent and card.Parent.Parent
if sf and sf:IsA("ScrollingFrame") then sf.ScrollingEnabled=v end
end
hit.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
if UIFx.drag then UIFx.drag.stop(nil) end
lockScroll(false) bubble.Visible=true Tween(knob,0.15,{Size=_U(0,19,0,19)},_EB) Tween(kStroke,0.15,{Transparency=0}) fromX(i.Position.X,false)
UIFx.drag={
move=function(x) fromX(x,false) end,
stop=function(x)
lockScroll(true) bubble.Visible=false Tween(knob,0.2,{Size=_U(0,14,0,14)},_EB) Tween(kStroke,0.2,{Transparency=0.5})
if x then fromX(x,true) end
end,
}
end
end)
plusB.MouseButton1Click:Connect(function() apply(cur + step,true,true) end)
minusB.MouseButton1Click:Connect(function() apply(cur - step,true,true) end)
reset.MouseButton1Click:Connect(function() apply(default,true,true) end)
if Cfg.vals[title]~=nil and not NOSAVE[title] then apply(Cfg.vals[title],true,false) end
if not NOSAVE[title] then UIFx.sliders[title]=function(v) apply(v,true,true) end end
UIFx.sinfo[title]={set=function(v,final) apply(v,true,final) end,get=function() return cur end,min=mn,max=mx}
UIFx.RegItem(title,"slider",parent,card)
UIFx.FavOverlay(card,title)
if syncFn then syncFn(function(v) apply(v,false) end) end
table.insert(adjusterUpdaters,function()
valLbl.TextColor3=T.Accent reset.TextColor3=T.Accent kStroke.Color=T.Accent fillGrad.Color=ColorSequence.new(T.Accent,T.Accent2) bubble.BackgroundColor3=T.Accent
end)
end

local function CreatePlayerCard(parent,title,placeholder,specs,extraH)
local n=#specs
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(parent,68 + n * 34 + (extraH or 0),title))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(parent,card) IconChip(card,title,10,4)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,8),Size=_U(1,-56,0,16),Text=title,TextColor3=T.Text,Font=_FB,TextSize=12,TextXAlignment=_XL},card)
local box=New("TextBox",{
Position=_U(0,12,0,30),Size=_U(1,-52,0,28),BackgroundColor3=T.Bg,
PlaceholderText=placeholder,PlaceholderColor3=T.Muted,Text="",TextColor3=T.Text,Font=_FR,TextSize=12,ClearTextOnFocus=false,TextXAlignment=_XL
},card)
Corner(box,8)
local bs=Stroke(box,T.Accent,1,1) UIFx.Themed(bs,"Color")
New("UIPadding",{PaddingLeft=_D(0,10)},box)
local pk=New("TextButton",{Position=_U(1,-36,0,30),Size=_U(0,24,0,28),BackgroundColor3=T.Card2,Text="👥",TextColor3=T.Text,Font=_FB,TextSize=12,AutoButtonColor=false},card)
Corner(pk,8) Hover(pk,T.Card2,T.Stroke)
pk.MouseButton1Click:Connect(function() OpenPicker(function(p) box.Text=p.Name end) end)
box.Focused:Connect(function() Tween(bs,0.15,{Transparency=0}) end)
box.FocusLost:Connect(function() Tween(bs,0.15,{Transparency=1}) end)
local btns={}
for i,s in ipairs(specs) do
local b=New("TextButton",{
Position=_U(0,12,0,66 + (i - 1) * 34),Size=_U(1,-24,0,28),
BackgroundColor3=s.color,Text=s.text,TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=11,AutoButtonColor=false
},card)
Corner(b,8) PressFx(b,b) btns[i]=b
if s.color==T.Green then UIFx.Themed(b,"BackgroundColor3") end
end
return box,btns,card
end

local function Banner(page,d)
local bh=Holder(page,46)
bh.LayoutOrder=-5000
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=Color3.new(1,1,1)},bh)
Corner(card,12) Stroke(card,d[3],1,0.65) Reg(page,card,true)
New("UIGradient",{Color=ColorSequence.new(d[3]:Lerp(T.Card,0.74),T.Card)},card)
local chip=New("Frame",{Position=_U(0,10,0.5,-15),Size=_U(0,30,0,30),BackgroundColor3=d[3]},card)
Corner(chip,10)
New("TextLabel",{BackgroundTransparency=1,Size=_U(1,0,1,0),Text=d[2],TextColor3=T.Text,Font=_FB,TextSize=15},chip)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,50,0,7),Size=_U(1,-60,0,16),Text=d[1],TextColor3=T.Text,Font=_FB,TextSize=13,TextXAlignment=_XL},card)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,50,0,24),Size=_U(1,-60,0,14),Text=d[4],TextColor3=T.Muted,Font=_FR,TextSize=10,TextXAlignment=_XL},card)
end
for _,d in ipairs(tabDefs) do Banner(Pages[d[1]],d) end

local flyMenuUpdater=nil
local function ApplyThemeLive(idx)
local oldG=T.Green
themeIdx=math.clamp(math.floor(tonumber(idx) or 1),1,#THEMES)
T.Accent,T.Accent2=THEMES[themeIdx][1],THEMES[themeIdx][2]
T.Green=T.Accent ACC,ACC2=rgbStr(T.Accent),rgbStr(T.Accent2)
for _,fn in ipairs(UIFx.themed) do fn(oldG,T.Green) end
ZrxToggle.TextColor3=T.Accent toggleStroke.Color=menuOpen and T.Accent2 or T.Accent
glowGrad.Color=ColorSequence.new(T.Accent,T.Accent2) hLineGrad.Color=ColorSequence.new(T.Accent,T.Accent2)
logoGrad.Color=ColorSequence.new(T.Accent,T.Accent2) avDot.BackgroundColor3=T.Accent
UIFx.mainGrad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,T.Accent),ColorSequenceKeypoint.new(0.5,T.Stroke),ColorSequenceKeypoint.new(1,T.Accent2)})
indGrad.Color=ColorSequence.new(T.Accent,T.Accent2)
local pt=TabButtons.Player
if pt then pt.color=T.Accent pt.dot.BackgroundColor3=T.Accent if currentTab=="Player" then pt.chip.BackgroundColor3=T.Accent end end
if currentTab and TabButtons[currentTab] then indBar.BackgroundColor3=TabButtons[currentTab].color end
UIFx.sp.ScrollBarImageColor3=T.Accent
for _,p in pairs(Pages) do p.ScrollBarImageColor3=T.Accent end
pList.ScrollBarImageColor3=T.Accent
for _,fn in ipairs(sectionUpdaters) do fn() end
for _,fn in ipairs(toggleUpdaters) do fn() end
for _,fn in ipairs(adjusterUpdaters) do fn() end
if flyMenuUpdater then flyMenuUpdater() end
if UIFx.refreshQ then UIFx.refreshQ() end
if UIFx.rbRefresh then UIFx.rbRefresh() end
if UIFx.updateHUD then UIFx.updateHUD() end
end

CreateSection(Pages.Player,"Hareket")
local savedWalk,savedJump,flyActive=nil,nil,false
CreateAdjuster(Pages.Player,"WALK SPEED",16,10,function(val)
savedWalk=val
if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.WalkSpeed=val end
end)
CreateAdjuster(Pages.Player,"JUMP POWER",50,10,function(val)
savedJump=val
if LP.Character and LP.Character:FindFirstChild("Humanoid") then
LP.Character.Humanoid.UseJumpPower=true LP.Character.Humanoid.JumpPower=val
end
end)

CreateSection(Pages.Player,"Yetenekler")
local infJumpActive=false
On(UserInputService.JumpRequest,function()
if infJumpActive then
local char=LP.Character
if char and char:FindFirstChildOfClass("Humanoid") then char:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping") end
end
end)
CreateToggleButton(Pages.Player,"Inf Jump",function(s) infJumpActive=s end)

local noclipActive=false
do
local parts,acc,lastChar={},0,nil
On(RunService.Stepped,function(_,dt)
local c=LP.Character
if not (noclipActive and c) then return end
acc=acc + dt
if c~=lastChar or acc > 1 then
acc=0 lastChar=c parts={}
for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then parts[#parts + 1]=p end end
end
for i=1,#parts do local p=parts[i] if p.CanCollide then p.CanCollide=false end end
end)
end
CreateToggleButton(Pages.Player,"No Clip",function(s) noclipActive=s end)

local airActive,airY,airPart,airConn=false,0,nil,nil
local function getAirRoot() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function airFeetOffset()
local c=LP.Character
local h,r=c and c:FindFirstChildOfClass("Humanoid"),getAirRoot()
if not (h and r) then return 3 end
return h.RigType==Enum.HumanoidRigType.R6 and 3 or (h.HipHeight + r.Size.Y / 2)
end
On(UserInputService.JumpRequest,function()
if not airActive then return end
local r=getAirRoot()
if r then airY=airY + 4 r.CFrame=r.CFrame + _V3(0,4,0) end
end)
CreateToggleButton(Pages.Player,"Havada Durma",function(state)
airActive=state
if airConn then airConn:Disconnect() airConn=nil end
if airPart then airPart:Destroy() airPart=nil end
if state then
local r=getAirRoot()
if not r then return end
airY=r.Position.Y - airFeetOffset()
airPart=New("Part",{Name="ZrxAirPlatform",Size=_V3(8,1,8),Anchored=true,CanCollide=true,Transparency=1},workspace)
airConn=On(RunService.Heartbeat,function()
local curR=getAirRoot()
if airPart and curR then airPart.CFrame=CFrame.new(curR.Position.X,airY - 0.5,curR.Position.Z) end
end)
end
end)

table.insert(UIFx.cleanups,function() airActive=false if airConn then airConn:Disconnect() end if airPart then airPart:Destroy() airPart=nil end end)
local shiftConn=nil
CreateToggleButton(Pages.Player,"ShiftLock (Mouse Lock)",function(state)
if shiftConn then shiftConn:Disconnect() shiftConn=nil end
if state then
shiftConn=On(RunService.RenderStepped,function()
local c=LP.Character
local h,r,cam=c and c:FindFirstChildOfClass("Humanoid"),c and c:FindFirstChild("HumanoidRootPart"),workspace.CurrentCamera
if not (h and r and cam) then return end
h.AutoRotate=false h.CameraOffset=_V3(1.75,0,0)
pcall(function() UserInputService.MouseBehavior=menuOpen and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter end)
local look=cam.CFrame.LookVector
if _V3(look.X,0,look.Z).Magnitude > 0.01 then r.CFrame=CFrame.new(r.Position,r.Position + _V3(look.X,0,look.Z)) end
end)
else
local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if h then h.AutoRotate=true h.CameraOffset=_V3(0,0,0) end
pcall(function() UserInputService.MouseBehavior=Enum.MouseBehavior.Default end)
end
end)

table.insert(UIFx.cleanups,function()
if shiftConn then shiftConn:Disconnect() shiftConn=nil end
local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if h then h.AutoRotate=true h.CameraOffset=Vector3.zero end
pcall(function() UserInputService.MouseBehavior=Enum.MouseBehavior.Default end)
end)
local antiRagConn=nil
local ragStates={Enum.HumanoidStateType.Ragdoll,Enum.HumanoidStateType.FallingDown}
CreateToggleButton(Pages.Player,"Anti Ragdoll",function(state)
if antiRagConn then antiRagConn:Disconnect() antiRagConn=nil end
if state then
local acc=0
antiRagConn=On(RunService.Heartbeat,function(dt)
acc=acc + dt
if acc < 0.15 then return end
acc=0
local c=LP.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
if not h or h.Health<=0 then return end
for _,st in ipairs(ragStates) do pcall(function() h:SetStateEnabled(st,false) end) end
local cur=h:GetState()
if not flyActive and (cur==Enum.HumanoidStateType.Ragdoll or cur==Enum.HumanoidStateType.FallingDown) then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
if not flyActive and h.PlatformStand then h.PlatformStand=false end
for _,d in ipairs(c:GetDescendants()) do
if d:IsA("BallSocketConstraint") then d:Destroy() elseif d:IsA("Motor6D") and not d.Enabled then d.Enabled=true end
end
end)
else
local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if h then for _,st in ipairs(ragStates) do pcall(function() h:SetStateEnabled(st,true) end) end end
end
end)

table.insert(UIFx.cleanups,function()
if antiRagConn then antiRagConn:Disconnect() antiRagConn=nil end
local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if h then for _,st in ipairs(ragStates) do pcall(function() h:SetStateEnabled(st,true) end) end end
end)
CreateSection(Pages.Player,"Fizik & Güvenlik")
CreateAdjuster(Pages.Player,"GRAVITY",math.floor(workspace.Gravity + 0.5),20,function(val) workspace.Gravity=val end,0,400)
local voidConn,lastSafe=nil,nil
CreateToggleButton(Pages.Player,"Anti Void",function(state)
if voidConn then voidConn:Disconnect() voidConn=nil end
if not state then return end
local acc=0
voidConn=On(RunService.Heartbeat,function(dt)
acc=acc + dt
if acc < 0.1 then return end
acc=0
local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if not (r and h) then return end
local floorY=workspace.FallenPartsDestroyHeight
if r.Position.Y > floorY + 60 and h.FloorMaterial~=Enum.Material.Air then
lastSafe=r.CFrame
elseif lastSafe and r.Position.Y < floorY + 40 then
r.CFrame=lastSafe + _V3(0,5,0) r.AssemblyLinearVelocity=Vector3.zero
Notify("Anti Void","Güvenli konuma döndün",T.Orange)
end
end)
end)
CreateButton(Pages.Player,"Karakteri Sıfırla",T.Red,function()
local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if h then h.Health=0 end
end)

On(LP.CharacterAdded,function(char)
local h=char:WaitForChild("Humanoid",10)
local r=char:WaitForChild("HumanoidRootPart",10)
if not (h and r) then return end
task.wait(0.3)
local restored=false
if savedWalk then h.WalkSpeed=savedWalk restored=true end
if savedJump then pcall(function() h.UseJumpPower=true end) h.JumpPower=savedJump restored=true end
if airActive then airY=r.Position.Y - airFeetOffset() restored=true end
if noclipActive or shiftConn or antiRagConn or infJumpActive then restored=true end
if restored then Notify("Yeniden Doğuş","Ayarların geri yüklendi",T.Green) end
end)

CreateSection(Pages.Visual,"ESP")
local espActive,nameEsp,tags=false,false,{}
UIFx.espPalette={{_C(255,0,0),"Kırmızı"},{_C(0,224,160),"Yeşil"},{_C(64,140,255),"Mavi"},{_C(250,204,21),"Sarı"},{_C(255,255,255),"Beyaz"},{_C(176,132,255),"Mor"},{_C(255,166,77),"Turuncu"}}
UIFx.espIdx=math.clamp(math.floor(tonumber(Cfg.opt.espc) or 1),1,#UIFx.espPalette)
UIFx.espColor=UIFx.espPalette[UIFx.espIdx][1]
UIFx.espDist=2000
UIFx.espColorFor=function(p)
if UIFx.espTeam and p.Team then return p.TeamColor.Color end
return UIFx.espColor
end
UIFx.espStep=function(cam)
if not cam or not (espActive or nameEsp) then return end
for _,p in ipairs(Players:GetPlayers()) do
local c=p~=LP and p.Character
if c then
local hd=c:FindFirstChild("Head")
if hd then
local d=(hd.Position - cam.CFrame.Position).Magnitude
local within=UIFx.espDist>=2000 or d<=UIFx.espDist
local g=c:FindFirstChild("ZrxGlow")
if g then g.Enabled=within g.FillColor=UIFx.espColorFor(p) end
local tg=hd:FindFirstChild("ZrxTag")
if tg then tg.Enabled=within end
end
end
end
end
local function applyESP(player)
if player==LP or not player.Character then return end
local char=player.Character
local old=char:FindFirstChild("ZrxGlow") if old then old:Destroy() end
tags[player]=nil
local head=char:FindFirstChild("Head")
local oldTag=head and head:FindFirstChild("ZrxTag") if oldTag then oldTag:Destroy() end
if espActive then
New("Highlight",{Name="ZrxGlow",FillColor=UIFx.espColorFor(player),FillTransparency=0.6,OutlineColor=_C(255,255,255),DepthMode=Enum.HighlightDepthMode.AlwaysOnTop},char)
end
if nameEsp and head then
local g=New("BillboardGui",{Name="ZrxTag",Size=_U(0,140,0,34),StudsOffset=_V3(0,2.6,0),AlwaysOnTop=true},head)
New("TextLabel",{BackgroundTransparency=1,Size=_U(1,0,0.5,0),Text=player.DisplayName,TextColor3=T.Accent,TextStrokeTransparency=0.4,Font=_FB,TextSize=13},g)
tags[player]=New("TextLabel",{BackgroundTransparency=1,Position=_U(0,0,0.5,0),Size=_U(1,0,0.5,0),Text="",TextColor3=Color3.new(1,1,1),TextStrokeTransparency=0.4,Font=_FR,TextSize=11},g)
end
end

task.spawn(function()
while UIFx.alive do
task.wait(0.3)
local cam=workspace.CurrentCamera
for p,lbl in pairs(tags) do
local c=p.Character
local h,hd=c and c:FindFirstChildOfClass("Humanoid"),c and c:FindFirstChild("Head")
if cam and h and hd and lbl.Parent then
lbl.Text=string.format("%d m  •  %d HP",(hd.Position - cam.CFrame.Position).Magnitude,h.Health)
else
tags[p]=nil
end
end
UIFx.espStep(cam)
end
end)

local function hookESP(player)
if player==LP then return end
On(player.CharacterAdded,function() task.wait(0.5) applyESP(player) end)
applyESP(player)
end
for _,p in ipairs(Players:GetPlayers()) do hookESP(p) end
On(Players.PlayerAdded,hookESP)

table.insert(UIFx.cleanups,function() espActive,nameEsp=false,false for _,p in ipairs(Players:GetPlayers()) do applyESP(p) end end)
CreateToggleButton(Pages.Visual,"Özel Kırmızı ESP",function(state) espActive=state for _,p in ipairs(Players:GetPlayers()) do applyESP(p) end end)
CreateToggleButton(Pages.Visual,"ESP İsim & Mesafe",function(state) nameEsp=state for _,p in ipairs(Players:GetPlayers()) do applyESP(p) end end)
CreateAdjuster(Pages.Visual,"ESP MESAFE (m)",2000,50,function(val) UIFx.espDist=val end,50,2000)
CreateToggleButton(Pages.Visual,"ESP Takım Rengi",function(state) UIFx.espTeam=state for _,p in ipairs(Players:GetPlayers()) do applyESP(p) end end)
CreateButton(Pages.Visual,"ESP Rengi Değiştir",T.Red,function()
UIFx.espIdx=UIFx.espIdx % #UIFx.espPalette + 1
UIFx.espColor=UIFx.espPalette[UIFx.espIdx][1]
Cfg.opt.espc=UIFx.espIdx SaveCfg()
for _,p in ipairs(Players:GetPlayers()) do applyESP(p) end
Notify("ESP Rengi",UIFx.espPalette[UIFx.espIdx][2],UIFx.espColor)
return false
end)

CreateSection(Pages.Visual,"Kamera & Işık")
CreateAdjuster(Pages.Visual,"KAMERA FOV",70,5,function(val) local cam=workspace.CurrentCamera if cam then cam.FieldOfView=val end end,30,120)
CreateToggleButton(Pages.Visual,"Infinite Zoom",function(state) LP.CameraMaxZoomDistance=state and 100000 or 128 end)
local originalLighting={Ambient=Lighting.Ambient,Brightness=Lighting.Brightness,GlobalShadows=Lighting.GlobalShadows}
CreateToggleButton(Pages.Visual,"FullBright",function(state)
if state then
Lighting.Ambient=_C(255,255,255) Lighting.Brightness=2 Lighting.GlobalShadows=false
else
Lighting.Ambient=originalLighting.Ambient Lighting.Brightness=originalLighting.Brightness Lighting.GlobalShadows=originalLighting.GlobalShadows
end
end)
CreateAdjuster(Pages.Visual,"GÜN SAATİ",math.floor(Lighting.ClockTime + 0.5),2,function(val) Lighting.ClockTime=val end,0,24)
local origFog=Lighting.FogEnd
CreateToggleButton(Pages.Visual,"Sis Kaldır",function(state) Lighting.FogEnd=state and 1e9 or origFog end)

CreateSection(Pages.Visual,"Oyuncu")
local function NavRow(card,y,getCur,pick)
local function step(dir)
local list=OthersList()
if #list==0 then Notify("Oyuncu","Başka oyuncu yok",T.Red) return end
local idx=table.find(list,getCur()) or (dir > 0 and 0 or #list + 1)
for _=1,#list do
idx=(idx - 1 + dir) % #list + 1
if pick(list[idx]) then return end
end
Notify("Oyuncu","Uygun oyuncu yok",T.Red)
end
local function rnd()
local list=OthersList()
for i=#list,2,-1 do local j=math.random(i) list[i],list[j]=list[j],list[i] end
local cur=getCur()
for _,p in ipairs(list) do if p~=cur and pick(p) then return end end
if not (list[1] and pick(list[1])) then Notify("Oyuncu","Uygun oyuncu yok",T.Red) end
end
local function nav(text,pos,size,fn)
local b=New("TextButton",{Position=pos,Size=size,BackgroundColor3=T.Card2,Text=text,TextColor3=T.Text,Font=_FB,TextSize=12,AutoButtonColor=false},card)
Corner(b,8) Hover(b,T.Card2,T.Stroke) b.MouseButton1Click:Connect(fn)
end
nav("<",_U(0,12,0,y),_U(0,46,0,28),function() step(-1) end)
nav("🎲 RASTGELE",_U(0,64,0,y),_U(1,-128,0,28),rnd)
nav(">",_U(1,-58,0,y),_U(0,46,0,28),function() step(1) end)
end

do
local box,btns,card=CreatePlayerCard(Pages.Visual,"KAFAYA OTUR","Kafasına Oturulacak Oyuncu...",{{text="KAFAYA OTUR",color=T.Orange}},34)
local sitBtn,sitting,targetPlayer=btns[1],false,nil
local function sitOn(p)
if not (p and p.Character and p.Character:FindFirstChild("Head")) then return false end
targetPlayer=p sitting=true box.Text=p.Name SetBtn(sitBtn,"BIRAK",T.Red) return true
end
sitBtn.MouseButton1Click:Connect(function()
if not sitting then
local v=FindPlayer(box.Text)
if v and not sitOn(v) then Notify("Kafaya Otur","Karakter bulunamadı",T.Red) end
else
sitting=false targetPlayer=nil SetBtn(sitBtn,"KAFAYA OTUR",T.Orange)
end
end)
NavRow(card,66 + 34,function() return targetPlayer end,sitOn)
On(RunService.Heartbeat,function()
if sitting and targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Head") then
if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame=targetPlayer.Character.Head.CFrame * CFrame.new(0,1.6,0) end
elseif sitting and (not targetPlayer or not targetPlayer.Character) then
sitting=false SetBtn(sitBtn,"KAFAYA OTUR",T.Orange)
end
end)
end

do
local box,btns,card=CreatePlayerCard(Pages.Visual,"İZLE (SPECTATE)","İzlenecek Oyuncu...",{{text="İZLEMEYE BAŞLA",color=T.Green},{text="İZLEMEYİ BIRAK",color=T.Red}},34)
local watching=nil
local function watch(p)
local h=p and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if not h then return false end
watching=p workspace.CurrentCamera.CameraSubject=h box.Text=p.Name return true
end
btns[1].MouseButton1Click:Connect(function() local v=FindPlayer(box.Text) if v and not watch(v) then Notify("İzle","Karakter bulunamadı",T.Red) end end)
btns[2].MouseButton1Click:Connect(function()
watching=nil
if LP.Character and LP.Character:FindFirstChild("Humanoid") then workspace.CurrentCamera.CameraSubject=LP.Character.Humanoid end
end)
NavRow(card,66 + 2 * 34,function() return watching end,watch)
UIFx.watch=watch
UIFx.getWatching=function() return watching end
UIFx.unwatch=function()
watching=nil
if LP.Character and LP.Character:FindFirstChild("Humanoid") then workspace.CurrentCamera.CameraSubject=LP.Character.Humanoid end
end
task.spawn(function()
while UIFx.alive do
task.wait(0.5)
local cam=workspace.CurrentCamera
if watching and cam then
if not watching.Parent then
watching=nil
if LP.Character and LP.Character:FindFirstChild("Humanoid") then cam.CameraSubject=LP.Character.Humanoid end
Notify("İzle","Oyuncu oyundan çıktı",T.Orange)
else
local h=watching.Character and watching.Character:FindFirstChildOfClass("Humanoid")
if h and cam.CameraSubject~=h then cam.CameraSubject=h end
end
end
end
end)
end

CreateSection(Pages.Combat,"Hareket")
local flyStates={
Enum.HumanoidStateType.Climbing,Enum.HumanoidStateType.FallingDown,Enum.HumanoidStateType.Flying,
Enum.HumanoidStateType.Freefall,Enum.HumanoidStateType.GettingUp,Enum.HumanoidStateType.Jumping,
Enum.HumanoidStateType.Landed,Enum.HumanoidStateType.Physics,Enum.HumanoidStateType.PlatformStanding,
Enum.HumanoidStateType.Ragdoll,Enum.HumanoidStateType.Running,Enum.HumanoidStateType.RunningNoPhysics,
Enum.HumanoidStateType.Seated,Enum.HumanoidStateType.StrafingNoPhysics,Enum.HumanoidStateType.Swimming,
}

local flyGui,nowe,speeds,tpwalking,flyLoopToken=nil,false,1,false,0
local speedLabelRef=nil
local restartTpWalkRef=nil

local function stopFlyMovement()
flyActive=false
nowe=false
tpwalking=false
flyLoopToken=flyLoopToken + 1
local char=LP.Character
local hum=char and char:FindFirstChildOfClass("Humanoid")
if hum then
for _,st in ipairs(flyStates) do pcall(function() hum:SetStateEnabled(st,true) end) end
hum.PlatformStand=false
end
if char and char:FindFirstChild("Animate") then char.Animate.Disabled=false end
end

local function closeFlyMenu()
stopFlyMovement()
flyMenuUpdater=nil speedLabelRef=nil restartTpWalkRef=nil
if flyGui then flyGui:Destroy() flyGui=nil end
end

table.insert(UIFx.cleanups,closeFlyMenu)

local function OpenFlyMenu()
closeFlyMenu()
local playerGui=LP:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("main") then playerGui.main:Destroy() end

local main=New("ScreenGui",{Name="main",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=1000},playerGui)
flyGui=main

local Frame=New("Frame",{
BackgroundColor3=T.Bg,BorderSizePixel=0,Position=_U(0.100320168,0,0.379746825,0),Size=_U(0,190,0,57),Active=true,Draggable=true
},main)
Corner(Frame,8)
local fStroke=Stroke(Frame,T.Accent,1.5)

local function FB(cls,name,text,x,y,w,h,color,scaled)
local b=New(cls,{
Name=name,BackgroundColor3=color,Position=_U(0,x,0,y),Size=_U(0,w,0,h),
Font=Enum.Font.GothamBold,Text=text,TextColor3=Color3.new(1,1,1),TextSize=14,
TextScaled=scaled or false,TextWrapped=scaled or false,BorderSizePixel=0
},Frame)
Corner(b,6) return b
end

local up=FB("TextButton","up","UP",0,0,44,28,T.Card2)
local down=FB("TextButton","down","DOWN",0,28,44,28,T.Card2)
local onof=FB("TextButton","onof","fly",134,28,56,28,T.Accent)
local TextLabel=FB("TextLabel","title","ZRX",89,0,100,28,T.Card,true)
TextLabel.TextColor3=T.Accent
local plus=FB("TextButton","plus","+",44,0,45,28,T.Card2,true)
local speed=FB("TextLabel","speed",tostring(speeds),89,28,44,28,T.Card2,true)
local mine=FB("TextButton","mine","-",44,28,45,29,T.Card2,true)
local closebutton=FB("TextButton","Close","X",0,-30,45,28,T.Red,true)
local mini=FB("TextButton","minimize","-",44,-30,45,28,T.Card2,true)
local mini2=FB("TextButton","minimize2","+",44,0,45,28,T.Card2,true)
mini2.Visible=false
speedLabelRef=speed

flyMenuUpdater=function()
if not main.Parent then return end
Frame.BackgroundColor3=T.Bg fStroke.Color=T.Accent up.BackgroundColor3=T.Card2 down.BackgroundColor3=T.Card2
onof.BackgroundColor3=nowe and T.Green or T.Accent TextLabel.BackgroundColor3=T.Card TextLabel.TextColor3=T.Accent
plus.BackgroundColor3=T.Card2 speed.BackgroundColor3=T.Card2 mine.BackgroundColor3=T.Card2
closebutton.BackgroundColor3=T.Red mini.BackgroundColor3=T.Card2 mini2.BackgroundColor3=T.Card2
end

local function startTpWalk() end
restartTpWalkRef=startTpWalk

onof.MouseButton1Down:Connect(function()
local char=LP.Character
local hum=char and char:FindFirstChildOfClass("Humanoid")
local body=char and (char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
if not (char and hum and body) then return end

flyLoopToken=flyLoopToken + 1
local tk=flyLoopToken

if nowe then
nowe=false flyActive=false tpwalking=false
for _,st in ipairs(flyStates) do pcall(function() hum:SetStateEnabled(st,true) end) end
pcall(function() hum:ChangeState(Enum.HumanoidStateType.RunningNoPhysics) end)
hum.PlatformStand=false
if char:FindFirstChild("Animate") then char.Animate.Disabled=false end
onof.BackgroundColor3=T.Accent
return
end

nowe=true flyActive=true onof.BackgroundColor3=T.Green startTpWalk()
if char:FindFirstChild("Animate") then char.Animate.Disabled=true end
local animController=char:FindFirstChildOfClass("Humanoid") or char:FindFirstChildOfClass("AnimationController")
if animController then for _,v in next,animController:GetPlayingAnimationTracks() do v:AdjustSpeed(0) end end
for _,st in ipairs(flyStates) do pcall(function() hum:SetStateEnabled(st,false) end) end
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Swimming) end)
hum.PlatformStand=true

task.spawn(function()
local bg=New("BodyGyro",{P=9e4,maxTorque=_V3(9e9,9e9,9e9),cframe=body.CFrame},body)
local bv=New("BodyVelocity",{velocity=Vector3.zero,maxForce=_V3(9e9,9e9,9e9)},body)
local cur=Vector3.zero

while (nowe or hum.Health==0) and flyLoopToken==tk do
local dt=RunService.RenderStepped:Wait()
local cam=workspace.CurrentCamera
if not cam then break end
local md=hum.MoveDirection
local target=Vector3.zero
if md.Magnitude > 0.01 then
local look=cam.CFrame.LookVector
local flat=Vector3.new(look.X,0,look.Z)
local f=0
if flat.Magnitude > 0.01 then f=md:Dot(flat.Unit) end
local dir=md + Vector3.new(0,look.Y * f,0)
if dir.Magnitude > 0.01 then target=dir.Unit * (speeds * 25) end
end
cur=cur:Lerp(target,math.clamp(dt * 8,0,1))
bv.Velocity=cur
local lean=-math.rad(20 * math.clamp(cur.Magnitude / math.max(speeds * 25,1),0,1))
bg.cframe=cam.CFrame * CFrame.Angles(lean,0,0)
end

bg:Destroy() bv:Destroy() hum.PlatformStand=false
if char:FindFirstChild("Animate") then char.Animate.Disabled=false end
tpwalking=false flyActive=false
end)
end)

local function holdBtn(btn,dy)
local token=0
btn.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
token=token + 1
local tk=token
task.spawn(function()
while token==tk and btn.Parent do
local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if r then r.CFrame=r.CFrame * CFrame.new(0,dy,0) end
task.wait()
end
end)
end
end)
btn.InputEnded:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then token=token + 1 end
end)
btn.MouseLeave:Connect(function() token=token + 1 end)
end
holdBtn(up,1)
holdBtn(down,-1)

plus.MouseButton1Down:Connect(function()
speeds=speeds + 1 speed.Text=tostring(speeds)
if nowe and restartTpWalkRef then restartTpWalkRef() end
end)
mine.MouseButton1Down:Connect(function()
if speeds==1 then
speed.Text="min 1" task.wait(1) speed.Text=tostring(speeds)
else
speeds=speeds - 1 speed.Text=tostring(speeds)
if nowe and restartTpWalkRef then restartTpWalkRef() end
end
end)
closebutton.MouseButton1Click:Connect(function() closeFlyMenu() end)

local function setMini(m)
for _,obj in ipairs({up,down,onof,plus,speed,mine,mini}) do obj.Visible=not m end
mini2.Visible=m Frame.BackgroundTransparency=m and 1 or 0
closebutton.Position=_U(0,0,-1,m and 57 or 27)
end
mini.MouseButton1Click:Connect(function() setMini(true) end)
mini2.MouseButton1Click:Connect(function() setMini(false) end)
end

On(LP.CharacterAdded,function(char)
task.wait(0.7)
stopFlyMovement()
local h=char:FindFirstChildOfClass("Humanoid") if h then h.PlatformStand=false end
if char:FindFirstChild("Animate") then char.Animate.Disabled=false end
end)

CreateAdjuster(Pages.Combat,"FLY HIZI",1,1,function(val)
speeds=math.max(1,math.floor(val))
if speedLabelRef then speedLabelRef.Text=tostring(speeds) end
if nowe and restartTpWalkRef then restartTpWalkRef() end
end,1,20)

CreateToggleButton(Pages.Combat,"Fly",function(state)
if state then
OpenFlyMenu()
else
closeFlyMenu()
end
end)

CreateSection(Pages.Combat,"Işınlanma")
local clickTp,tapStart,tapTime=false,nil,0
local ctpParams=RaycastParams.new() ctpParams.FilterType=Enum.RaycastFilterType.Exclude
local function ClickTeleport(p2)
local cam,r=workspace.CurrentCamera,LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if not (cam and r) then return end
ctpParams.FilterDescendantsInstances={LP.Character}
local ray=cam:ScreenPointToRay(p2.X,p2.Y)
local hit=workspace:Raycast(ray.Origin,ray.Direction * 2000,ctpParams)
if not hit then return end
r.CFrame=CFrame.new(hit.Position + _V3(0,3,0)) * (r.CFrame - r.CFrame.Position)
local fx=New("Part",{Shape=Enum.PartType.Ball,Anchored=true,CanCollide=false,CanQuery=false,Material=Enum.Material.Neon,Color=T.Accent,Transparency=0.2,Size=_V3(1,1,1),Position=hit.Position},workspace)
Tween(fx,0.45,{Size=_V3(7,7,7),Transparency=1})
task.delay(0.5,function() fx:Destroy() end)
end
On(UserInputService.InputBegan,function(input,gp)
if gp or not clickTp then return end
if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then tapStart=_V2(input.Position.X,input.Position.Y) tapTime=tick() end
end)
On(UserInputService.InputEnded,function(input)
if not clickTp or not tapStart then return end
if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
local p2=_V2(input.Position.X,input.Position.Y)
if (p2 - tapStart).Magnitude < 14 and tick() - tapTime < 0.35 then ClickTeleport(p2) end
tapStart=nil
end
end)
CreateToggleButton(Pages.Combat,"Click TP (Dokun-Işınlan)",function(state) clickTp=state tapStart=nil end)

CreateSection(Pages.Combat,"Konumlar")
do
local placeKey=tostring(game.PlaceId)
if type(Cfg.locs[placeKey])~="table" then Cfg.locs[placeKey]={} end
local list=Cfg.locs[placeKey]
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Combat,70,"konum kaydet isim"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Combat,card) IconChip(card,"konum",10,4)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,8),Size=_U(1,-56,0,16),Text="KONUM KAYDET",TextColor3=T.Text,Font=_FB,TextSize=12,TextXAlignment=_XL},card)
local box=New("TextBox",{Position=_U(0,12,0,34),Size=_U(1,-112,0,28),BackgroundColor3=T.Bg,PlaceholderText="Konum adı...",PlaceholderColor3=T.Muted,Text="",TextColor3=T.Text,Font=_FR,TextSize=12,ClearTextOnFocus=false,TextXAlignment=_XL},card)
Corner(box,8) New("UIPadding",{PaddingLeft=_D(0,10)},box)
local saveB=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,-12,0,34),Size=_U(0,88,0,28),BackgroundColor3=T.Green,Text="KAYDET",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=11,AutoButtonColor=false},card)
Corner(saveB,8) PressFx(saveB,saveB) UIFx.Themed(saveB,"BackgroundColor3")
local container=UIFx.DynList(Pages.Combat)
local function rebuild()
for _,c in ipairs(container:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
for i,loc in ipairs(list) do
local row=New("Frame",{Size=_U(1,0,0,34),BackgroundColor3=T.Card,LayoutOrder=i},container)
Corner(row,10) Stroke(row,T.Stroke,1,0.6)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,12,0,0),Size=_U(1,-110,1,0),Text=tostring(loc.n),TextColor3=T.Text,Font=_FM,TextSize=11,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},row)
local go=New("TextButton",{AnchorPoint=_V2(1,0.5),Position=_U(1,-44,0.5,0),Size=_U(0,50,0,24),BackgroundColor3=T.Blue,Text="GİT",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},row)
local del=New("TextButton",{AnchorPoint=_V2(1,0.5),Position=_U(1,-8,0.5,0),Size=_U(0,30,0,24),BackgroundColor3=T.Red,Text="✕",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=11,AutoButtonColor=false},row)
Corner(go,7) Corner(del,7) PressFx(go,go) PressFx(del,del)
go.MouseButton1Click:Connect(function()
local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if r then r.CFrame=CFrame.new(loc.x,loc.y,loc.z) else Notify("Konum","Karakter bulunamadı",T.Red) end
end)
del.MouseButton1Click:Connect(function()
table.remove(list,i) SaveCfg() rebuild()
end)
end
end
saveB.MouseButton1Click:Connect(function()
local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if not r then Notify("Konum","Karakter bulunamadı",T.Red) return end
if #list >= 20 then Notify("Konum","En fazla 20 konum",T.Orange) return end
local name=box.Text~="" and box.Text or ("Konum " .. (#list + 1))
local p=r.Position
table.insert(list,{n=name,x=p.X,y=p.Y + 3,z=p.Z})
box.Text="" SaveCfg() rebuild()
Notify("Konum",name .. " kaydedildi",T.Green)
end)
rebuild()
end
CreateSection(Pages.Combat,"Oyuncuya Işınlan")
do
local box,btns=CreatePlayerCard(Pages.Combat,"OYUNCUYA IŞINLAN","Işınlanılacak Oyuncu...",{{text="YANINA GİT",color=T.Blue}})
btns[1].MouseButton1Click:Connect(function()
local v=FindPlayer(box.Text)
if v and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
LP.Character.HumanoidRootPart.CFrame=v.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
end
end)
end

CreateSection(Pages.Misc,"Sistem")
local antiAfkActive=false
On(LP.Idled,function()
if antiAfkActive then
game:GetService("VirtualUser"):CaptureController()
game:GetService("VirtualUser"):ClickButton2(_V2())
end
end)
CreateToggleButton(Pages.Misc,"Anti-AFK",function(s) antiAfkActive=s end)
CreateButton(Pages.Misc,"FPS BOOSTER",T.Blue,function()
pcall(function() Lighting.GlobalShadows=false Lighting.FogEnd=9e9 end)
pcall(function() settings().Rendering.QualityLevel=Enum.QualityLevel.Level01 end)
task.spawn(function()
local n=0
for _,v in ipairs(game:GetDescendants()) do
pcall(function()
if v:IsA("PostProcessEffect") or v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Sparkles") or v:IsA("Smoke") or v:IsA("Fire") then
v.Enabled=false
elseif v:IsA("Explosion") then v.Visible=false
elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency=1
elseif v:IsA("BasePart") then v.Material=Enum.Material.SmoothPlastic v.Reflectance=0 v.CastShadow=false
end
end)
n=n + 1 if n % 300==0 then task.wait() end
end
Notify("FPS Booster","Tamamlandı",T.Green)
end)
end)

local fpsGui=nil
table.insert(UIFx.cleanups,function() if fpsGui then fpsGui:Destroy() fpsGui=nil end end)
CreateToggleButton(Pages.Misc,"FPS Sayacı (Ekranda)",function(state)
if fpsGui then fpsGui:Destroy() fpsGui=nil end
if not state then return end
local gui=New("ScreenGui",{Name="ZrxFPS",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=998})
if not pcall(function() gui.Parent=game:GetService("CoreGui") end) then gui.Parent=LP:WaitForChild("PlayerGui") end
fpsGui=gui
local lbl=New("TextLabel",{
AnchorPoint=_V2(1,0),Position=_U(1,-10,0,6),Size=_U(0,74,0,24),
BackgroundColor3=T.Bg,BackgroundTransparency=0.25,Text="-- FPS",TextColor3=T.Green,Font=_FB,TextSize=12
},gui)
Corner(lbl,8) Stroke(lbl,T.Stroke,1)
local frames,last=0,tick()
local conn
conn=On(RunService.RenderStepped,function()
if gui~=fpsGui or not gui.Parent then conn:Disconnect() return end
frames=frames + 1
local now=tick()
if now - last>=0.5 then
local fps=math.floor(frames / (now - last) + 0.5)
lbl.Text=fps .. " FPS"
lbl.TextColor3=fps>=45 and T.Green or (fps>=25 and T.Orange or T.Red)
frames=0 last=now
end
end)
end)

CreateSection(Pages.Misc,"Sunucu")
CreateButton(Pages.Misc,"REJOIN SERVER",T.Purple,function()
local ok=pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end)
if not ok then Notify("Rejoin","Başarısız oldu",T.Red) end
end)
CreateButton(Pages.Misc,"SERVER HOP",T.Green,function()
local ok,Servers=pcall(function() return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")) end)
if not (ok and Servers and Servers.data) then Notify("Server Hop","Sunucu listesi alınamadı",T.Red) return false end
local pool={}
for _,sv in ipairs(Servers.data) do
if sv.playing < sv.maxPlayers and sv.id~=game.JobId then table.insert(pool,sv) end
end
if #pool==0 then Notify("Server Hop","Uygun sunucu bulunamadı",T.Red) return false end
local pick=pool[math.random(#pool)]
Notify("Server Hop","Yeni sunucuya geçiliyor...",T.Green)
local tok=pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId,pick.id,LP) end)
if not tok then Notify("Server Hop","Işınlanma başarısız",T.Red) end
return false
end)

CreateSection(Pages.Misc,"Bilgi")
do
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Misc,40,"bilgi ping oyuncu saat"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Misc,card)
local lbl=New("TextLabel",{BackgroundTransparency=1,Position=_U(0,14,0,0),Size=_U(1,-28,1,0),RichText=true,Text="",TextColor3=T.Muted,Font=_FM,TextSize=11,TextXAlignment=_XL},card)
task.spawn(function()
while card.Parent do
if menuOpen and currentTab=="Misc" then
local ping=0
pcall(function() ping=math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) end)
lbl.Text=string.format('<font color="%s">●</font> %d/%d oyuncu    <font color="%s">%d ms</font>    %s',ACC,#Players:GetPlayers(),Players.MaxPlayers,ACC2,ping,os.date("%H:%M"))
end
task.wait(1)
end
end)
end
CreateButton(Pages.Misc,"Job ID Kopyala",T.Blue,function() pcall(function() setclipboard(game.JobId) end) end)

CreateSection(Pages.Misc,"Menü")
CreateAdjuster(Pages.Misc,"MENÜ BOYUTU (%)",math.floor(userScale * 100 + 0.5),10,function(val,final) if final then applyScale(val / 100,true) end end,60,130,function(setDisplay) table.insert(scaleListeners,setDisplay) end)
CreateToggleButton(Pages.Misc,"Menüyü Sabitle",function(state) pinned=state end)
CreateAdjuster(Pages.Misc,"MENÜ OPAKLIK (%)",100,10,function(val)
local t=1 - val / 100
local list=UIFx.opList
if not list then
list={MainFrame}
for _,o in ipairs(MainFrame:GetDescendants()) do
if o:IsA("Frame") and o.BackgroundColor3==T.Side then table.insert(list,o) end
end
UIFx.opList=list
end
for _,o in ipairs(list) do o.BackgroundTransparency=t end
end,50,100)
CreateToggleButton(Pages.Misc,"Performans Modu",function(state) UIFx.perf=state end)
CreateToggleButton(Pages.Misc,"Bildirimleri Kapat",function(state) UIFx.noNotify=state end)
CreateToggleButton(Pages.Misc,"Lucide İkonlar",function(state)
if state then
UIFx.LoadIcons()
else
UIFx.lucideOn=false
UIFx.flipIcons()
end
end)
CreateButton(Pages.Misc,"Ekrana Sığdır (Mobil)",T.Blue,function() applyScale(UIFx.autoScale(),true) return false end)
CreateButton(Pages.Misc,"Menü Tuşunu Değiştir",T.Blue,function()
Notify("Menü Tuşu","Yeni tuşa bas (şu an: " .. UIFx.menuKey.Name .. ")",T.Blue)
UIFx.bindWait=function(kc)
if kc==Enum.KeyCode.Escape then return end
UIFx.menuKey=kc Cfg.opt.key=kc.Name SaveCfg()
Notify("Menü Tuşu",kc.Name .. " olarak ayarlandı",T.Green)
end
return false
end)
do
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Misc,44,"tema renk"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Misc,card) IconChip(card,"tema",10,10)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,0),Size=_U(1,-196,1,0),Text="Tema Rengi",TextColor3=T.Text,Font=_FM,TextSize=12,TextXAlignment=_XL},card)
local rings={} UIFx.rings=rings
for i,th in ipairs(THEMES) do
local b=New("TextButton",{AnchorPoint=_V2(1,0.5),Position=_U(1,-12 - (#THEMES - i) * 28,0.5,0),Size=_U(0,22,0,22),BackgroundColor3=Color3.new(1,1,1),Text="",AutoButtonColor=false},card)
Corner(b,11)
local gr=New("UIGradient",{Color=ColorSequence.new(th[1],th[2]),Rotation=45},b)
if i==6 then UIFx.sw6=gr end
rings[i]=Stroke(b,T.Text,2,themeIdx==i and 0 or 1) PressFx(b,b)
b.MouseButton1Click:Connect(function()
Cfg.theme=i SaveCfg() ApplyThemeLive(i)
for j,r in ipairs(rings) do Tween(r,0.2,{Transparency=j==i and 0 or 1}) end
Notify("Tema","Anında uygulandı",T.Accent)
end)
end
end
do
local ca=Cfg.opt.ca
if type(ca)~="table" then ca={255,64,129} end
local function upd(ch,val,final)
local cur=Cfg.opt.ca
if type(cur)~="table" then cur={ca[1],ca[2],ca[3]} Cfg.opt.ca=cur end
cur[ch]=val
local now=tick()
if not final and now - (UIFx.lastCT or 0) < 0.12 then return end
UIFx.lastCT=now
local c=_C(cur[1],cur[2],cur[3])
local h,sa,v=c:ToHSV()
THEMES[6]={c,Color3.fromHSV((h + 0.1) % 1,sa,v)}
if UIFx.sw6 then UIFx.sw6.Color=ColorSequence.new(THEMES[6][1],THEMES[6][2]) end
ApplyThemeLive(6)
if final then
Cfg.theme=6 SaveCfg()
if UIFx.rings then for j,r in ipairs(UIFx.rings) do Tween(r,0.2,{Transparency=j==6 and 0 or 1}) end end
end
end
CreateAdjuster(Pages.Misc,"TEMA R",ca[1],5,function(v,f) upd(1,v,f) end,0,255)
CreateAdjuster(Pages.Misc,"TEMA G",ca[2],5,function(v,f) upd(2,v,f) end,0,255)
CreateAdjuster(Pages.Misc,"TEMA B",ca[3],5,function(v,f) upd(3,v,f) end,0,255)
end
CreateButton(Pages.Misc,"Kayıtlı Ayarları Sil",T.Red,function() Cfg.vals,Cfg.tog={},{} SaveCfg() end)

CreateSection(Pages.Misc,"Profiller")
local function applyProfile(p)
for name,t in pairs(UIFx.toggles) do
if not NOSAVE[name] then t.set(p.tog and p.tog[name]==true,true) end
end
for title,fn in pairs(UIFx.sliders) do
if p.vals and p.vals[title]~=nil then fn(p.vals[title]) end
end
if p.theme then
local th=math.clamp(math.floor(tonumber(p.theme) or 1),1,#THEMES)
Cfg.theme=th SaveCfg() ApplyThemeLive(th)
if UIFx.rings then for j,r in ipairs(UIFx.rings) do Tween(r,0.2,{Transparency=j==th and 0 or 1}) end end
end
end
do
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Misc,134,"profil preset ayar kaydet yükle"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Misc,card) IconChip(card,"profil",10,4)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,8),Size=_U(1,-56,0,16),Text="AYAR PROFİLLERİ",TextColor3=T.Text,Font=_FB,TextSize=12,TextXAlignment=_XL},card)
local function copy(t) local n={} for k,v in pairs(t) do n[k]=v end return n end
for i=1,3 do
local y=36 + (i - 1) * 32
local key=tostring(i)
local lbl=New("TextLabel",{BackgroundTransparency=1,Position=_U(0,14,0,y),Size=_U(1,-180,0,26),Text="",TextColor3=T.Muted,Font=_FM,TextSize=11,TextXAlignment=_XL},card)
local function refresh() lbl.Text="Profil " .. i .. (Cfg.profiles[key] and "  •  dolu" or "  •  boş") end
refresh()
local sv=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,-84,0,y),Size=_U(0,70,0,26),BackgroundColor3=T.Blue,Text="KAYDET",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},card)
local ld=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,-10,0,y),Size=_U(0,70,0,26),BackgroundColor3=T.Green,Text="YÜKLE",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},card)
Corner(sv,8) Corner(ld,8) PressFx(sv,sv) PressFx(ld,ld) UIFx.Themed(ld,"BackgroundColor3")
sv.MouseButton1Click:Connect(function()
Cfg.profiles[key]={vals=copy(Cfg.vals),tog=copy(Cfg.tog),theme=themeIdx}
SaveCfg() refresh()
Notify("Profil " .. i,"Kaydedildi",T.Green)
end)
ld.MouseButton1Click:Connect(function()
local p=Cfg.profiles[key]
if not p then Notify("Profil " .. i,"Profil boş",T.Red) return end
applyProfile(p)
Notify("Profil " .. i,"Yüklendi",T.Green)
end)
end
end
do
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Misc,78,"dışa içe aktar paylaş ayar json kod"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Misc,card)
local box=New("TextBox",{Position=_U(0,12,0,8),Size=_U(1,-24,0,28),BackgroundColor3=T.Bg,PlaceholderText="Ayar kodu yapıştır...",PlaceholderColor3=T.Muted,Text="",TextColor3=T.Text,Font=_FR,TextSize=11,ClearTextOnFocus=false,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},card)
Corner(box,8) New("UIPadding",{PaddingLeft=_D(0,10),PaddingRight=_D(0,10)},box)
local ex=New("TextButton",{Position=_U(0,12,0,42),Size=_U(0.5,-18,0,28),BackgroundColor3=T.Blue,Text="DIŞA AKTAR",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},card)
local im=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,-12,0,42),Size=_U(0.5,-18,0,28),BackgroundColor3=T.Green,Text="İÇE AKTAR",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},card)
Corner(ex,8) Corner(im,8) PressFx(ex,ex) PressFx(im,im) UIFx.Themed(im,"BackgroundColor3")
ex.MouseButton1Click:Connect(function()
local ok,json=pcall(function() return HttpService:JSONEncode({v=1,vals=Cfg.vals,tog=Cfg.tog,theme=themeIdx}) end)
if not ok then Notify("Dışa Aktar","Kod oluşturulamadı",T.Red) return end
if type(setclipboard)=="function" and pcall(setclipboard,json) then
Notify("Dışa Aktar","Panoya kopyalandı",T.Green)
else
box.Text=json
Notify("Dışa Aktar","Kutuya yazıldı, elle kopyala",T.Orange)
end
end)
im.MouseButton1Click:Connect(function()
if box.Text=="" then Notify("İçe Aktar","Önce kodu yapıştır",T.Red) return end
local ok,p=pcall(function() return HttpService:JSONDecode(box.Text) end)
if not ok or type(p)~="table" or (type(p.vals)~="table" and type(p.tog)~="table") then
Notify("İçe Aktar","Geçersiz kod",T.Red)
return
end
applyProfile(p)
Notify("İçe Aktar","Ayarlar uygulandı",T.Green)
end)
end

CreateSection(Pages.Misc,"Araçlar")
do
local qpos=Cfg.opt.qpos
local hasPos=type(qpos)=="table" and tonumber(qpos[1]) and tonumber(qpos[2]) and tonumber(qpos[3]) and tonumber(qpos[4])
local qbar=New("Frame",{Name="ZrxQuick",BackgroundColor3=T.Bg,BackgroundTransparency=0.12,AutomaticSize=Enum.AutomaticSize.XY,Size=_U(0,0,0,0),Active=true,Draggable=true,Visible=false,Position=hasPos and _U(qpos[1],qpos[2],qpos[3],qpos[4]) or _U(0,15,0.5,40)},ScreenGui)
Corner(qbar,10) Stroke(qbar,T.Stroke,1,0.3)
New("UIPadding",{PaddingTop=_D(0,6),PaddingBottom=_D(0,6),PaddingLeft=_D(0,6),PaddingRight=_D(0,6)},qbar)
New("UIListLayout",{Padding=_D(0,5),SortOrder=Enum.SortOrder.LayoutOrder},qbar)
New("TextLabel",{Size=_U(0,112,0,14),BackgroundTransparency=1,Text="⠿ HIZLI BAR",TextColor3=T.Muted,Font=_FB,TextSize=9,LayoutOrder=1},qbar)
local qdown
qbar.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then qdown=qbar.AbsolutePosition end
end)
qbar.InputEnded:Connect(function(i)
if (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) and qdown and (qbar.AbsolutePosition - qdown).Magnitude > 6 then
local p=qbar.Position
Cfg.opt.qpos={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset} SaveCfg()
end
end)
UIFx.pins={}
local pl=Cfg.opt.pins
if type(pl)~="table" then pl={"Fly","No Clip","Inf Jump"} end
for _,n in ipairs(pl) do UIFx.pins[n]=true end
UIFx.savePins=function()
local l={}
for n in pairs(UIFx.pins) do table.insert(l,n) end
table.sort(l)
Cfg.opt.pins=l SaveCfg()
end
UIFx.qbtns={}
local function paint(b,on)
b.BackgroundColor3=on and T.Accent or T.Card2
b.TextColor3=on and T.Bg or T.Text
end
UIFx.rebuildQBar=function()
for _,c in ipairs(qbar:GetChildren()) do
if c:IsA("TextButton") or (c:IsA("Frame") and c.Name=="QS") then c:Destroy() end
end
UIFx.qbtns={}
UIFx.sviews.q={}
local names={}
for n in pairs(UIFx.pins) do
if UIFx.toggles[n] or UIFx.sinfo[n] then table.insert(names,n) end
end
table.sort(names)
for i,n in ipairs(names) do
local t=UIFx.toggles[n]
if t then
local b=New("TextButton",{Size=_U(0,112,0,26),Text=n,Font=_FB,TextSize=10,AutoButtonColor=false,LayoutOrder=i + 1,TextTruncate=Enum.TextTruncate.AtEnd},qbar)
Corner(b,8) paint(b,t.get())
b.MouseButton1Click:Connect(function() t.set(not t.get(),true) end)
UIFx.qbtns[n]=b
else
local f=UIFx.MiniSlider(qbar,n,112,"q")
if f then f.LayoutOrder=i + 1 end
end
end
qbar.Visible=(UIFx.qbarOn==true) and #names > 0
end
UIFx.refreshQ=function()
for n,b in pairs(UIFx.qbtns) do
local t=UIFx.toggles[n]
if t then paint(b,t.get()) end
end
end
UIFx.hud=New("Frame",{Name="ZrxHUD",BackgroundColor3=T.Bg,BackgroundTransparency=0.25,AutomaticSize=Enum.AutomaticSize.XY,Size=_U(0,0,0,0),Position=_U(0,10,0,10),Visible=false},ScreenGui)
Corner(UIFx.hud,8) Stroke(UIFx.hud,T.Stroke,1,0.5)
New("UIPadding",{PaddingTop=_D(0,5),PaddingBottom=_D(0,5),PaddingLeft=_D(0,8),PaddingRight=_D(0,8)},UIFx.hud)
UIFx.hudLbl=New("TextLabel",{AutomaticSize=Enum.AutomaticSize.XY,Size=_U(0,0,0,0),BackgroundTransparency=1,RichText=true,Text="",TextColor3=T.Text,Font=_FM,TextSize=11,TextXAlignment=_XL},UIFx.hud)
UIFx.updateHUD=function()
if not UIFx.hudOn then UIFx.hud.Visible=false return end
local names={}
for n,t in pairs(UIFx.toggles) do
if n~="Aktif Liste (HUD)" and t.get() then table.insert(names,n) end
end
table.sort(names)
if #names==0 then UIFx.hud.Visible=false return end
local lines={}
for i,n in ipairs(names) do
if i > 12 then lines[#lines + 1]="…" break end
lines[#lines + 1]='<font color="' .. ACC .. '">●</font> ' .. n
end
UIFx.hudLbl.Text=table.concat(lines,"\n")
UIFx.hud.Visible=true
end
UIFx.onToggle=function(name,v)
local b=UIFx.qbtns[name]
if b then paint(b,v) end
for _,t in pairs(UIFx.tviews) do
local fn=t[name]
if fn then fn(v) end
end
UIFx.updateHUD()
end
UIFx.OpenPins=function()
UIFx.pTitle.Text="Hızlı Bar Butonları"
for _,c in ipairs(pList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
local names={}
for n in pairs(UIFx.toggles) do table.insert(names,n) end
for n in pairs(UIFx.sinfo) do table.insert(names,n) end
table.sort(names)
for _,n in ipairs(names) do
local b=New("TextButton",{Size=_U(1,-4,0,30),BackgroundColor3=T.Card2,Text="",TextColor3=T.Text,Font=_FM,TextSize=11,TextXAlignment=_XL,AutoButtonColor=false,TextTruncate=Enum.TextTruncate.AtEnd},pList)
local function label() b.Text="  " .. (UIFx.pins[n] and "✓  " or "☐  ") .. n end
label()
Corner(b,8) Hover(b,T.Card2,T.Stroke)
b.MouseButton1Click:Connect(function()
UIFx.pins[n]=(not UIFx.pins[n]) or nil
label() UIFx.savePins() UIFx.rebuildQBar()
end)
end
pScale.Scale=0.9 Picker.Visible=true Tween(pScale,0.25,{Scale=1},_EB)
end
end
CreateToggleButton(Pages.Misc,"Hızlı Bar",function(state) UIFx.qbarOn=state UIFx.rebuildQBar() end)
CreateButton(Pages.Misc,"Hızlı Bar Düzenle",T.Blue,function() UIFx.OpenPins() return false end)
CreateToggleButton(Pages.Misc,"Aktif Liste (HUD)",function(state) UIFx.hudOn=state UIFx.updateHUD() end)
CreateToggleButton(Pages.Misc,"Auto Rejoin",function(state)
if UIFx.arConn then UIFx.arConn:Disconnect() UIFx.arConn=nil end
if not state then return end
task.spawn(function()
local ok,overlay=pcall(function()
return game:GetService("CoreGui"):WaitForChild("RobloxPromptGui",5):WaitForChild("promptOverlay",5)
end)
if not (ok and overlay) then Notify("Auto Rejoin","Bu executor desteklemiyor",T.Orange,true) return end
UIFx.arConn=On(overlay.ChildAdded,function(c)
if c.Name~="ErrorPrompt" then return end
task.wait(1)
local ts=game:GetService("TeleportService")
local tok=pcall(function() ts:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end)
if not tok then pcall(function() ts:Teleport(game.PlaceId,LP) end) end
end)
end)
end)

CreateSection(Pages.Players,"Oyuncu Listesi")
do
CreateButton(Pages.Players,"Listeyi Yenile",T.Blue,function() UIFx.rebuildPlayers() return false end)
local container=UIFx.DynList(Pages.Players)
local function rebuild()
for _,c in ipairs(container:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
local list=OthersList()
if #list==0 then
New("TextLabel",{Size=_U(1,0,0,34),BackgroundTransparency=1,Text="Başka oyuncu yok",TextColor3=T.Muted,Font=_FM,TextSize=12},container)
return
end
for i,p in ipairs(list) do
local row=New("Frame",{Size=_U(1,0,0,36),BackgroundColor3=T.Card,LayoutOrder=i},container)
Corner(row,10) Stroke(row,T.Stroke,1,0.6)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,12,0,0),Size=_U(1,-100,1,0),Text=p.DisplayName .. "  @" .. p.Name,TextColor3=T.Text,Font=_FM,TextSize=11,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},row)
local tp=New("TextButton",{AnchorPoint=_V2(1,0.5),Position=_U(1,-46,0.5,0),Size=_U(0,34,0,26),BackgroundColor3=T.Blue,Text="TP",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=11,AutoButtonColor=false},row)
local sp=New("TextButton",{AnchorPoint=_V2(1,0.5),Position=_U(1,-8,0.5,0),Size=_U(0,32,0,26),BackgroundColor3=T.Orange,Text="👁",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=12,AutoButtonColor=false},row)
Corner(tp,8) Corner(sp,8) PressFx(tp,tp) PressFx(sp,sp)
tp.MouseButton1Click:Connect(function()
local tr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
local mr=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if tr and mr then mr.CFrame=tr.CFrame * CFrame.new(0,0,3) else Notify("Oyuncu","Karakter bulunamadı",T.Red) end
end)
sp.MouseButton1Click:Connect(function()
if UIFx.getWatching and UIFx.getWatching()==p then
UIFx.unwatch() Notify("İzle","İzleme bırakıldı",T.Red)
elseif UIFx.watch and UIFx.watch(p) then
Notify("İzle",p.DisplayName,T.Green)
else
Notify("İzle","Karakter bulunamadı",T.Red)
end
end)
end
end
UIFx.rebuildPlayers=rebuild
local function soft() task.delay(0.4,function() if UIFx.alive and UIFx.curTab=="Players" and menuOpen then rebuild() end end) end
On(Players.PlayerAdded,soft)
On(Players.PlayerRemoving,soft)
rebuild()
end

CreateSection(Pages.Troll,"Spin Bot")
do
local box,btns=CreatePlayerCard(Pages.Troll,"SPİN BOT","Fırlatılacak Oyuncu Adı...",{{text="SPİN BOT BAŞLAT",color=T.Red}})
local spinBtn,spinning,targetPlayer,originalPosition=btns[1],false,nil,nil
local function clearSpin()
if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
local bAV=LP.Character.HumanoidRootPart:FindFirstChild("ZrxTrollSpin") if bAV then bAV:Destroy() end
end
end
spinBtn.MouseButton1Click:Connect(function()
if not spinning then
local v=FindPlayer(box.Text)
if v and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
targetPlayer=v originalPosition=LP.Character.HumanoidRootPart.CFrame spinning=true SetBtn(spinBtn,"DURDUR",T.Green)
end
else
spinning=false clearSpin()
if originalPosition and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame=originalPosition end
targetPlayer=nil SetBtn(spinBtn,"SPİN BOT BAŞLAT",T.Red)
end
end)
On(RunService.Heartbeat,function()
if spinning and targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
local tRoot,myRoot=targetPlayer.Character.HumanoidRootPart,LP.Character.HumanoidRootPart
myRoot.CFrame=tRoot.CFrame * CFrame.new(0,-0.5,0)
local bAV=myRoot:FindFirstChild("ZrxTrollSpin") or New("BodyAngularVelocity",{Name="ZrxTrollSpin",MaxTorque=_V3(0,math.huge,0),AngularVelocity=_V3(0,90,0)},myRoot)
tRoot.CFrame=tRoot.CFrame * CFrame.new(0,-5,0)
end
elseif spinning and (not targetPlayer or not targetPlayer.Character) then
spinning=false
if originalPosition and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then LP.Character.HumanoidRootPart.CFrame=originalPosition end
SetBtn(spinBtn,"SPİN BOT BAŞLAT",T.Red) clearSpin()
end
end)
end

CreateSection(Pages.Troll,"Orbit & Follow")
do
local box,btns=CreatePlayerCard(Pages.Troll,"ETRAFINDA DÖN / TAKİP","Hedef Oyuncu Adı...",{
{text="ETRAFINDA DÖN (ORBIT)",color=T.Purple},{text="ARKASINDA KAL (FOLLOW)",color=T.Blue},{text="DURDUR",color=T.Red},
})
local mode,targetPlayer,angle=nil,nil,0
local function stopMode() mode=nil targetPlayer=nil end
btns[1].MouseButton1Click:Connect(function() local v=FindPlayer(box.Text) if v then targetPlayer=v mode="orbit" Notify("Orbit",v.DisplayName .. " etrafında dönülüyor",T.Purple) end end)
btns[2].MouseButton1Click:Connect(function() local v=FindPlayer(box.Text) if v then targetPlayer=v mode="follow" Notify("Follow",v.DisplayName .. " takip ediliyor",T.Blue) end end)
btns[3].MouseButton1Click:Connect(function() stopMode() Notify("Orbit / Follow","Durduruldu",T.Red) end)
On(RunService.Heartbeat,function(dt)
if not mode then return end
if not (targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")) then stopMode() return end
local myRoot=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if not myRoot then return end
local tRoot=targetPlayer.Character.HumanoidRootPart
if mode=="orbit" then
angle=(angle + dt * 4) % (math.pi * 2)
local pos=tRoot.Position + _V3(math.cos(angle) * 6,0,math.sin(angle) * 6)
myRoot.CFrame=CFrame.lookAt(pos,_V3(tRoot.Position.X,pos.Y,tRoot.Position.Z))
elseif mode=="follow" then
local behindPos=(tRoot.CFrame * CFrame.new(0,0,4)).Position
myRoot.CFrame=CFrame.lookAt(behindPos,_V3(tRoot.Position.X,behindPos.Y,tRoot.Position.Z))
end
end)
end

CreateSection(Pages.Misc,"Hata Günlüğü")
do
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Misc,176,"hata günlüğü log kopyala temizle"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Misc,card) IconChip(card,"hata",10,4)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,42,0,8),Size=_U(1,-56,0,16),Text="SON HATALAR",TextColor3=T.Text,Font=_FB,TextSize=12,TextXAlignment=_XL},card)
local sf=New("ScrollingFrame",{Position=_U(0,12,0,34),Size=_U(1,-24,0,96),BackgroundColor3=T.Bg,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=T.Accent,CanvasSize=_U(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y},card)
Corner(sf,8)
New("UIPadding",{PaddingTop=_D(0,6),PaddingBottom=_D(0,6),PaddingLeft=_D(0,8),PaddingRight=_D(0,8)},sf)
local lbl=New("TextLabel",{Size=_U(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text="Hata yok",TextColor3=T.Muted,Font=_FR,TextSize=10,TextWrapped=true,TextXAlignment=_XL,TextYAlignment=Enum.TextYAlignment.Top},sf)
local cp=New("TextButton",{Position=_U(0,12,0,138),Size=_U(0.5,-18,0,28),BackgroundColor3=T.Blue,Text="KOPYALA",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},card)
local cl=New("TextButton",{AnchorPoint=_V2(1,0),Position=_U(1,-12,0,138),Size=_U(0.5,-18,0,28),BackgroundColor3=T.Red,Text="TEMİZLE",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},card)
Corner(cp,8) Corner(cl,8) PressFx(cp,cp) PressFx(cl,cl)
UIFx.refreshLog=function()
if #UIFx.log==0 then
lbl.Text="Hata yok" lbl.TextColor3=T.Muted
else
lbl.Text=table.concat(UIFx.log,"\n\n") lbl.TextColor3=T.Text
end
end
cp.MouseButton1Click:Connect(function()
if #UIFx.log==0 then Notify("Hata Günlüğü","Kopyalanacak hata yok",T.Orange) return end
if type(setclipboard)=="function" and pcall(setclipboard,table.concat(UIFx.log,"\n\n")) then
Notify("Hata Günlüğü","Panoya kopyalandı",T.Green)
else
Notify("Hata Günlüğü","Executor panoyu desteklemiyor",T.Orange)
end
end)
cl.MouseButton1Click:Connect(function() UIFx.log={} UIFx.refreshLog() end)
UIFx.refreshLog()
end

-- ===== Favoriler sekmesi =====
CreateSection(Pages.Favoriler,"Favori Modu")
CreateToggleButton(Pages.Favoriler,"Favori Modu",function(state)
UIFx.favMode=state
for _,e in ipairs(UIFx.favOverlays) do
e.ov.Visible=state
e.paint()
end
end)
do
local card=New("Frame",{Size=_U(1,0,1,0),BackgroundColor3=T.Card},Holder(Pages.Favoriler,58,"favori modu açıklama yıldız"))
Corner(card,12) Stroke(card,T.Stroke,1,0.55) Reg(Pages.Favoriler,card)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,12,0,0),Size=_U(1,-24,1,0),Text="Favori Modu'nu aç, istediğin karta dokun (★). Favoriler hem burada hem kendi sekmesinin en üstünde durur.",TextColor3=T.Muted,Font=_FR,TextSize=10,TextWrapped=true,TextXAlignment=_XL},card)
end
CreateSection(Pages.Favoriler,"Favorilerim")
UIFx.favBox=UIFx.DynList(Pages.Favoriler)
UIFx.rebuildFavs=function()
for _,c in ipairs(UIFx.favBox:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
UIFx.sviews.f={}
UIFx.tviews.f={}
local shown=0
local function move(i,d)
local j=i + d
if j < 1 or j > #UIFx.favs then return end
UIFx.favs[i],UIFx.favs[j]=UIFx.favs[j],UIFx.favs[i]
SaveCfg()
UIFx.applyFavOrder()
UIFx.rebuildFavs()
end
for i,name in ipairs(UIFx.favs) do
local it=UIFx.items[name]
if it then
shown=shown + 1
local h=it.kind=="slider" and 54 or 38
local row=New("Frame",{Size=_U(1,0,0,h),BackgroundColor3=T.Card,LayoutOrder=i},UIFx.favBox)
Corner(row,12) Stroke(row,T.Stroke,1,0.55)
local up=New("TextButton",{Position=_U(0,6,0,h / 2 - 17),Size=_U(0,20,0,16),BackgroundColor3=T.Card2,Text="▲",TextColor3=T.Text,Font=_FB,TextSize=9,AutoButtonColor=false},row)
local dn=New("TextButton",{Position=_U(0,6,0,h / 2 + 1),Size=_U(0,20,0,16),BackgroundColor3=T.Card2,Text="▼",TextColor3=T.Text,Font=_FB,TextSize=9,AutoButtonColor=false},row)
Corner(up,5) Corner(dn,5)
up.MouseButton1Click:Connect(function() move(i,-1) end)
dn.MouseButton1Click:Connect(function() move(i,1) end)
if it.kind=="toggle" then
local t=UIFx.toggles[name]
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,36,0,0),Size=_U(1,-100,1,0),Text=name,TextColor3=T.Text,Font=_FM,TextSize=12,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},row)
local track=New("Frame",{AnchorPoint=_V2(1,0.5),Position=_U(1,-12,0.5,0),Size=_U(0,38,0,20),BackgroundColor3=T.Card2},row)
Corner(track,10)
local knob=New("Frame",{AnchorPoint=_V2(0,0.5),Position=_U(0,3,0.5,0),Size=_U(0,14,0,14),BackgroundColor3=T.Muted},track)
Corner(knob,7)
local function paint(v)
track.BackgroundColor3=v and T.Accent or T.Card2
knob.Position=v and _U(1,-17,0.5,0) or _U(0,3,0.5,0)
knob.BackgroundColor3=v and T.Bg or T.Muted
end
paint(t and t.get() or false)
UIFx.tviews.f[name]=paint
local hit=New("TextButton",{Position=_U(0,34,0,0),Size=_U(1,-34,1,0),BackgroundTransparency=1,Text=""},row)
hit.MouseButton1Click:Connect(function() if t then t.set(not t.get(),true) end end)
elseif it.kind=="button" then
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,36,0,0),Size=_U(1,-120,1,0),Text=name,TextColor3=T.Text,Font=_FM,TextSize=12,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},row)
local go=New("TextButton",{AnchorPoint=_V2(1,0.5),Position=_U(1,-10,0.5,0),Size=_U(0,74,0,26),BackgroundColor3=T.Blue,Text="ÇALIŞTIR",TextColor3=Color3.new(1,1,1),Font=_FB,TextSize=10,AutoButtonColor=false},row)
Corner(go,8) PressFx(go,go)
go.MouseButton1Click:Connect(function() local r=UIFx.runners[name] if r then r() end end)
else
local f=UIFx.MiniSlider(row,name,nil,"f")
if f then
f.Position=_U(0,36,0,12)
f.Size=_U(1,-48,0,30)
end
end
end
end
if shown==0 then
New("TextLabel",{Size=_U(1,0,0,40),BackgroundTransparency=1,Text="Henüz favori yok",TextColor3=T.Muted,Font=_FM,TextSize=12},UIFx.favBox)
end
end
UIFx.applyFavOrder()
UIFx.rebuildFavs()

-- ===== Tuşlar sekmesi (ekranda yuvarlak kısayol tuşları) =====
do
local RB=Pages["Tuşlar"]
UIFx.rbSize=48
UIFx.rbLabel=true
UIFx.rbAll=false
UIFx.rbSkip={["Favori Modu"]=true,["Yuvarlak Tuşlar"]=true,["Etiketleri Gizle"]=true,["Kayıtlı Ayarları Sil"]=true,["Menü Tuşunu Değiştir"]=true,["Hızlı Bar Düzenle"]=true,["Listeyi Yenile"]=true,["Ekrana Sığdır (Mobil)"]=true}
UIFx.iconFor=function(name)
local l=string.lower(name)
for _,p in ipairs(ICONS) do if l:find(p[1],1,true) then return p[2] end end
return "●"
end
UIFx.rbPaint=function(name)
local b=UIFx.rbtns[name]
if not b then return end
local t=UIFx.toggles[name]
local on=t and t.get() or false
b.BackgroundColor3=on and T.Accent or T.Card
b.TextColor3=on and T.Bg or T.Text
local st=b:FindFirstChildOfClass("UIStroke")
if st then st.Color=on and T.Accent2 or T.Accent end
end
UIFx.rbRefresh=function()
for n in pairs(UIFx.rbtns) do UIFx.rbPaint(n) end
end
UIFx.rbCreate=function(name)
if UIFx.rbtns[name] then return end
local n=0
for _ in pairs(UIFx.rbtns) do n=n + 1 end
local sz=UIFx.rbSize
local pos=_U(1,-(sz + 14),0,86 + n * (sz + 24))
local sv=Cfg.rb[name]
if type(sv)=="table" and tonumber(sv[1]) and tonumber(sv[2]) and tonumber(sv[3]) and tonumber(sv[4]) then
pos=_U(sv[1],sv[2],sv[3],sv[4])
end
local b=New("TextButton",{Name="ZrxRB",Size=_U(0,sz,0,sz),Position=pos,BackgroundColor3=T.Card,AutoButtonColor=false,Text=UIFx.iconFor(name),TextColor3=T.Text,Font=_FB,TextSize=math.floor(sz * 0.42),Active=true,Draggable=true,Visible=UIFx.rbAll},ScreenGui)
Corner(b,100)
Stroke(b,T.Accent,2,0.25)
New("TextLabel",{Name="Lbl",AnchorPoint=_V2(0.5,0),Position=_U(0.5,0,1,3),Size=_U(1.7,0,0,12),BackgroundTransparency=1,Text=name,TextColor3=T.Text,TextStrokeTransparency=0.4,Font=_FM,TextSize=9,TextTruncate=Enum.TextTruncate.AtEnd,Visible=UIFx.rbLabel},b)
local down
b.InputBegan:Connect(function(i)
if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then down=b.AbsolutePosition end
end)
b.InputEnded:Connect(function(i)
if (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) and down and (b.AbsolutePosition - down).Magnitude > 6 then
local p=b.Position
Cfg.rb[name]={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset} SaveCfg()
end
end)
b.MouseButton1Click:Connect(function()
if down and (b.AbsolutePosition - down).Magnitude > 6 then return end
local t=UIFx.toggles[name]
if t then
t.set(not t.get(),true)
elseif UIFx.runners[name] then
UIFx.runners[name]()
end
end)
UIFx.rbtns[name]=b
UIFx.tviews.r=UIFx.tviews.r or {}
UIFx.tviews.r[name]=function() UIFx.rbPaint(name) end
UIFx.rbPaint(name)
end
UIFx.rbSync=function()
for name,b in pairs(UIFx.rbtns) do
if not Cfg.rbOn[name] then
b:Destroy()
UIFx.rbtns[name]=nil
if UIFx.tviews.r then UIFx.tviews.r[name]=nil end
end
end
local names={}
for name in pairs(Cfg.rbOn) do
if UIFx.toggles[name] or UIFx.runners[name] then table.insert(names,name) end
end
table.sort(names)
for _,name in ipairs(names) do UIFx.rbCreate(name) end
for _,b in pairs(UIFx.rbtns) do b.Visible=UIFx.rbAll end
end
UIFx.rbResize=function()
local sz=UIFx.rbSize
for _,b in pairs(UIFx.rbtns) do
b.Size=_U(0,sz,0,sz)
b.TextSize=math.floor(sz * 0.42)
end
end

CreateSection(RB,"Yuvarlak Tuşlar")
CreateToggleButton(RB,"Yuvarlak Tuşlar",function(state) UIFx.rbAll=state UIFx.rbSync() end)
CreateAdjuster(RB,"TUŞ BOYUTU",48,6,function(v) UIFx.rbSize=v UIFx.rbResize() end,32,80)
CreateToggleButton(RB,"Etiketleri Gizle",function(state)
UIFx.rbLabel=not state
for _,b in pairs(UIFx.rbtns) do
local l=b:FindFirstChild("Lbl")
if l then l.Visible=UIFx.rbLabel end
end
end)
CreateButton(RB,"Tuş Konumlarını Sıfırla",T.Orange,function()
Cfg.rb={} SaveCfg()
for _,b in pairs(UIFx.rbtns) do b:Destroy() end
UIFx.rbtns={}
UIFx.tviews.r={}
UIFx.rbSync()
end)
local function addRows(box,names)
for i,name in ipairs(names) do
local row=New("TextButton",{Size=_U(1,0,0,34),BackgroundColor3=T.Card,AutoButtonColor=false,Text="",LayoutOrder=i},box)
Corner(row,10) Stroke(row,T.Stroke,1,0.6)
New("TextLabel",{BackgroundTransparency=1,Position=_U(0,12,0,0),Size=_U(1,-70,1,0),Text=UIFx.iconFor(name) .. "  " .. name,TextColor3=T.Text,Font=_FM,TextSize=11,TextXAlignment=_XL,TextTruncate=Enum.TextTruncate.AtEnd},row)
local track=New("Frame",{AnchorPoint=_V2(1,0.5),Position=_U(1,-10,0.5,0),Size=_U(0,34,0,18),BackgroundColor3=T.Card2},row)
Corner(track,9)
local knob=New("Frame",{AnchorPoint=_V2(0,0.5),Position=_U(0,2,0.5,0),Size=_U(0,14,0,14),BackgroundColor3=T.Muted},track)
Corner(knob,7)
local function paint(anim)
local on=Cfg.rbOn[name]==true
if anim then
Tween(track,0.15,{BackgroundColor3=on and T.Accent or T.Card2})
Tween(knob,0.2,{Position=on and _U(1,-16,0.5,0) or _U(0,2,0.5,0),BackgroundColor3=on and T.Bg or T.Muted},_EB)
else
track.BackgroundColor3=on and T.Accent or T.Card2
knob.Position=on and _U(1,-16,0.5,0) or _U(0,2,0.5,0)
knob.BackgroundColor3=on and T.Bg or T.Muted
end
end
paint(false)
row.MouseButton1Click:Connect(function()
Cfg.rbOn[name]=(not Cfg.rbOn[name]) or nil
SaveCfg() paint(true) UIFx.rbSync()
end)
end
end
local tNames,aNames={},{}
for n in pairs(UIFx.toggles) do if not UIFx.rbSkip[n] then table.insert(tNames,n) end end
for n in pairs(UIFx.runners) do if not UIFx.rbSkip[n] then table.insert(aNames,n) end end
table.sort(tNames) table.sort(aNames)
CreateSection(RB,"Özellikler (aç/kapat tuşu)")
addRows(UIFx.DynList(RB),tNames)
CreateSection(RB,"Eylemler (tek dokunuş)")
addRows(UIFx.DynList(RB),aNames)
UIFx.rbSync()
end

UIFx.rebuildQBar()
UIFx.updateHUD()
SelectTab("Player")
Notify("iamzroxt","Yüklendi • ZRX tuşuna bas",T.Accent)
do
local sp=New("TextLabel",{AnchorPoint=_V2(0.5,0.5),Position=_U(0.5,0,0.42,0),Size=_U(0,220,0,60),BackgroundTransparency=1,Text="ZRX",TextColor3=T.Accent,Font=_FK,TextSize=46},ScreenGui)
local sc=New("UIScale",{Scale=0.3},sp)
Tween(sc,0.5,{Scale=1},_EB)
task.delay(0.9,function()
Tween(sp,0.4,{TextTransparency=1,Position=_U(0.5,0,0.36,0)})
task.wait(0.45) sp:Destroy()
end)
end

do
local g=(type(getgenv)=="function" and getgenv()) or _G
g.ZrxCleanup=function()
UIFx.alive=false
for _,fn in ipairs(UIFx.cleanups) do pcall(fn) end
for _,c in ipairs(UIFx.conns) do pcall(function() c:Disconnect() end) end
pcall(function() ScreenGui:Destroy() end)
end
end
