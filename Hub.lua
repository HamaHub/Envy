  -- ENVY HUB - Fully Reconstructed from Logged Environment Calls
  -- Game: Da Hood | Executor: Delta iOS
  
  local Players = game:GetService("Players")
  local RunService = game:GetService("RunService")
  local UserInputService = game:GetService("UserInputService")
  local TweenService = game:GetService("TweenService")
  local HttpService = game:GetService("HttpService")
  local Lighting = game:GetService("Lighting")
  local CoreGui = game:GetService("CoreGui")
  local LocalPlayer = Players.LocalPlayer
  
  -- ========================
  -- STATE
  -- ========================
  local cfg = {
      normalSpeed     = 60,
      carrySpeed      = 30,
      laggerSpeed     = 15,
      laggerCarrySpeed= 24.5,
      grabRadius      = 8,
      stealDuration   = 0.2,
      tpDownHeight    = 20,
      currentMode     = "Normal",   -- Normal | Carry
      laggerMode      = false,
      speedEnabled    = true,
      autoBat         = false,
      autoGrab        = false,
      infiniteJump    = false,
      antiRagdoll     = false,
      unwalk          = false,
      medusaCounter   = false,
      batCounter      = false,
      desync          = false,
      autoLeft        = false,
      autoRight       = false,
      autoTPDown      = false,
      antiLag         = false,
      stretchRez      = false,
      removeAccess    = false,
      darkMode        = false,
      lockUI          = false,
      hideKey         = Enum.KeyCode.LeftControl,
      autoLeftKey     = Enum.KeyCode.Z,
      autoRightKey    = Enum.KeyCode.C,
      dropKey         = Enum.KeyCode.X,
      tpDownKey       = Enum.KeyCode.F,
      autoBatKey      = Enum.KeyCode.E,
      laggerKey       = Enum.KeyCode.R,
      modeKey         = Enum.KeyCode.Q,
  }
  
  -- ========================
  -- HELPERS
  -- ========================
  local function getChar()   return LocalPlayer.Character end
  local function getHRP()    local c=getChar() return c and c:FindFirstChild("HumanoidRootPart") end
  local function getHum()    local c=getChar() return c and c:FindFirstChildOfClass("Humanoid") end
  
  local function getTargetSpeed()
      if cfg.laggerMode then
          return (cfg.currentMode=="Carry") and cfg.laggerCarrySpeed or cfg.laggerSpeed
      else
          return (cfg.currentMode=="Carry") and cfg.carrySpeed or cfg.normalSpeed
      end
  end
  
  local function tpDown()
      local hrp = getHRP()
      if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0,-cfg.tpDownHeight,0) end
  end
  
  local function doDrop()
      pcall(function()
          game:GetService("VirtualInputManager"):SendKeyEvent(true,  Enum.KeyCode.G, false, game)
          task.wait(0.05)
          game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.G, false, game)
      end)
  end
  
  local function applyAntiLag()
      pcall(function() setfflag("S2PhysicsSenderRate","15000") end)
  end
  
  local function applyDarkMode(on)
      if on then
          Lighting.Brightness=0; Lighting.ClockTime=0
          Lighting.OutdoorAmbient=Color3.fromRGB(0,0,0)
      else
          Lighting.Brightness=2; Lighting.ClockTime=14
          Lighting.OutdoorAmbient=Color3.fromRGB(128,128,128)
      end
  end
  
  local function removeAccessories()
      local c=getChar() if not c then return end
      for _,v in pairs(c:GetChildren()) do if v:IsA("Accessory") then v:Destroy() end end
  end
  
  -- Desync part
  local desyncPart
  local function setupDesync()
      local char=getChar() if not char then return end
      if desyncPart then pcall(function() desyncPart:Destroy() end) end
      desyncPart=nil
      if not cfg.desync then return end
      local p=Instance.new("Part")
      p.Name="DarkHub_DesyncFollower"; p.Size=Vector3.new(2,1,2)
      p.Transparency=1; p.CanCollide=false; p.Anchored=false; p.Massless=true
      p.Parent=char; desyncPart=p
      local att=Instance.new("Attachment"); att.Name="DH_DesyncDrive"; att.Parent=p
      local lv=Instance.new("LinearVelocity"); lv.Name="DH_DesyncLinearVelocity"
      lv.Attachment0=att; lv.MaxForce=1e6
      lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector
      lv.VectorVelocity=Vector3.new(0,0,0); lv.Parent=p
  end
  
  -- ========================
  -- DESTROY OLD GUI
  -- ========================
  pcall(function()
      if CoreGui:FindFirstChild("EnvyHubGUI") then CoreGui.EnvyHubGUI:Destroy() end
  end)
  
  -- ========================
  -- SCREEN GUI
  -- ========================
  local SG = Instance.new("ScreenGui")
  SG.Name="EnvyHubGUI"; SG.ResetOnSpawn=false
  SG.DisplayOrder=10; SG.IgnoreGuiInset=true; SG.Parent=CoreGui
  
  -- ========================
  -- MAIN FRAME
  -- ========================
  local Main=Instance.new("Frame")
  Main.Name="Main"; Main.Size=UDim2.new(0,490,0,460)
  Main.Position=UDim2.new(0,50,0,50); Main.BackgroundColor3=Color3.new(0,0,0)
  Main.BorderSizePixel=0; Main.Active=true; Main.ClipsDescendants=true; Main.Parent=SG
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,12); c.Parent=Main end
  do local s=Instance.new("UIStroke"); s.Color=Color3.new(0,0,0); s.Thickness=1; s.Parent=Main end
  local UIScaleInst=Instance.new("UIScale"); UIScaleInst.Scale=1; UIScaleInst.Parent=Main
  
  -- ========================
  -- TOP BAR
  -- ========================
  local TopBar=Instance.new("Frame")
  TopBar.Size=UDim2.new(1,0,0,44); TopBar.BackgroundColor3=Color3.new(0.0313726,0.0313726,0.0313726)
  TopBar.BorderSizePixel=0; TopBar.ZIndex=10; TopBar.Parent=Main
  
  do -- bottom gradient strip
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,12)
      f.Position=UDim2.new(0,0,1,-12); f.BackgroundColor3=Color3.new(0.0313726,0.0313726,0.0313726)
      f.BorderSizePixel=0; f.ZIndex=9; f.Parent=TopBar
  end
  do -- 1px line
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,1)
      f.Position=UDim2.new(0,0,1,-1); f.BackgroundColor3=Color3.new(0.156863,0.156863,0.156863)
      f.BorderSizePixel=0; f.ZIndex=11; f.Parent=TopBar
  end
  
  local TitleLbl=Instance.new("TextLabel")
  TitleLbl.Size=UDim2.new(0,160,1,0); TitleLbl.Position=UDim2.new(0,14,0,0)
  TitleLbl.BackgroundTransparency=1; TitleLbl.Text="ENVY HUB"
  TitleLbl.TextColor3=Color3.new(1,1,1); TitleLbl.Font=Enum.Font.GothamBlack
  TitleLbl.TextSize=13; TitleLbl.TextXAlignment=Enum.TextXAlignment.Left
  TitleLbl.ZIndex=12; TitleLbl.Parent=TopBar
  
  local DiscordLbl=Instance.new("TextLabel")
  DiscordLbl.Size=UDim2.new(0,130,1,0); DiscordLbl.Position=UDim2.new(0,100,0,0)
  DiscordLbl.BackgroundTransparency=1; DiscordLbl.Text="discord.gg/envyhub"
  DiscordLbl.TextColor3=Color3.new(0.627451,0.627451,0.627451); DiscordLbl.Font=Enum.Font.Gotham
  DiscordLbl.TextSize=9; DiscordLbl.ZIndex=12; DiscordLbl.Parent=TopBar
  
  local MinBtn=Instance.new("TextButton")
  MinBtn.Size=UDim2.new(0,26,0,26); MinBtn.Position=UDim2.new(1,-36,0.5,-13)
  MinBtn.BackgroundColor3=Color3.new(0.0705882,0.0705882,0.0705882); MinBtn.BorderSizePixel=0
  MinBtn.Text="–"; MinBtn.TextColor3=Color3.new(1,1,1); MinBtn.Font=Enum.Font.GothamBlack
  MinBtn.TextSize=16; MinBtn.ZIndex=13; MinBtn.Parent=TopBar
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=MinBtn end
  do local s=Instance.new("UIStroke"); s.Color=Color3.new(0.156863,0.156863,0.156863); s.Parent=MinBtn end
  
  -- Drag Main
  local dragging,dragInput,dragStart,dragStartPos
  TopBar.InputBegan:Connect(function(inp)
      if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
          dragging=true; dragStart=inp.Position; dragStartPos=Main.Position
          inp.Changed:Connect(function() if inp.UserInputState==Enum.UserInputState.End then dragging=false end end)
      end
  end)
  TopBar.InputChanged:Connect(function(inp)
      if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
          dragInput=inp
      end
  end)
  UserInputService.InputChanged:Connect(function(inp)
      if inp==dragInput and dragging and not cfg.lockUI then
          local d=inp.Position-dragStart
          Main.Position=UDim2.new(dragStartPos.X.Scale,dragStartPos.X.Offset+d.X,dragStartPos.Y.Scale,dragStartPos.Y.Offset+d.Y)
      end
  end)
  
  MinBtn.MouseEnter:Connect(function() MinBtn.BackgroundColor3=Color3.new(0.15,0.15,0.15) end)
  MinBtn.MouseLeave:Connect(function() MinBtn.BackgroundColor3=Color3.new(0.0705882,0.0705882,0.0705882) end)
  
  -- ========================
  -- SIDEBAR
  -- ========================
  local Sidebar=Instance.new("Frame")
  Sidebar.Size=UDim2.new(0,160,1,-44); Sidebar.Position=UDim2.new(0,0,0,44)
  Sidebar.BackgroundColor3=Color3.new(0.0235294,0.0235294,0.0235294); Sidebar.BorderSizePixel=0
  Sidebar.ZIndex=3; Sidebar.Parent=Main
  
  local SideImgFrame=Instance.new("Frame")
  SideImgFrame.Size=UDim2.new(1,0,1,0); SideImgFrame.BackgroundTransparency=1; SideImgFrame.ZIndex=3; SideImgFrame.Parent=Sidebar
  local SideImg=Instance.new("ImageLabel")
  SideImg.Size=UDim2.new(1,0,0.5,0); SideImg.BackgroundTransparency=1
  SideImg.Image="rbxassetid://105044056375613"; SideImg.ScaleType=Enum.ScaleType.Crop
  SideImg.ZIndex=3; SideImg.Parent=SideImgFrame
  
  do -- gradient fade
      local gf=Instance.new("Frame"); gf.Size=UDim2.new(1,0,0.3,0); gf.Position=UDim2.new(0,0,0.7,0)
      gf.BackgroundTransparency=1; gf.ZIndex=4; gf.Parent=SideImgFrame
      local ug=Instance.new("UIGradient")
      ug.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})
      ug.Rotation=90; ug.Parent=gf
  end
  
  local PlayerNameLbl=Instance.new("TextLabel")
  PlayerNameLbl.Size=UDim2.new(1,-8,0,22); PlayerNameLbl.Position=UDim2.new(0,8,1,-52)
  PlayerNameLbl.BackgroundTransparency=1; PlayerNameLbl.Text=LocalPlayer.Name
  PlayerNameLbl.TextColor3=Color3.new(1,1,1); PlayerNameLbl.Font=Enum.Font.GothamBold
  PlayerNameLbl.TextSize=12; PlayerNameLbl.TextXAlignment=Enum.TextXAlignment.Left
  PlayerNameLbl.ZIndex=6; PlayerNameLbl.Parent=Sidebar
  
  local NameLine=Instance.new("Frame")
  NameLine.Size=UDim2.new(0.7,0,0,1); NameLine.Position=UDim2.new(0,8,1,-30)
  NameLine.BackgroundColor3=Color3.new(1,1,1); NameLine.BorderSizePixel=0; NameLine.ZIndex=6; NameLine.Parent=Sidebar
  
  local SubLbl=Instance.new("TextLabel")
  SubLbl.Size=UDim2.new(1,-8,0,14); SubLbl.Position=UDim2.new(0,8,1,-26)
  SubLbl.BackgroundTransparency=1; SubLbl.Text="Envy Hub"
  SubLbl.TextColor3=Color3.new(0.627451,0.627451,0.627451); SubLbl.Font=Enum.Font.Gotham
  SubLbl.TextSize=9; SubLbl.TextXAlignment=Enum.TextXAlignment.Left; SubLbl.ZIndex=6; SubLbl.Parent=Sidebar
  
  -- sidebar right divider
  local SBDiv=Instance.new("Frame"); SBDiv.Size=UDim2.new(0,1,1,-44); SBDiv.Position=UDim2.new(0,160,0,44)
  SBDiv.BackgroundColor3=Color3.new(0.156863,0.156863,0.156863); SBDiv.BorderSizePixel=0; SBDiv.ZIndex=5; SBDiv.Parent=Main
  
  -- ========================
  -- TAB STRIP (161-251)
  -- ========================
  local TabStrip=Instance.new("Frame")
  TabStrip.Size=UDim2.new(0,90,1,-44); TabStrip.Position=UDim2.new(0,161,0,44)
  TabStrip.BackgroundColor3=Color3.new(0.0235294,0.0235294,0.0235294); TabStrip.BorderSizePixel=0
  TabStrip.ClipsDescendants=true; TabStrip.ZIndex=3; TabStrip.Parent=Main
  
  local TSInner=Instance.new("Frame"); TSInner.Size=UDim2.new(1,0,1,0); TSInner.BackgroundTransparency=1; TSInner.Parent=TabStrip
  do local l=Instance.new("UIListLayout"); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Padding=UDim.new(0,2); l.Parent=TSInner end
  do local p=Instance.new("UIPadding"); p.PaddingTop=UDim.new(0,10); p.PaddingLeft=UDim.new(0,6); p.PaddingRight=UDim.new(0,6); p.Parent=TSInner end
  
  local TSDiv=Instance.new("Frame"); TSDiv.Size=UDim2.new(0,1,1,0); TSDiv.Position=UDim2.new(1,-1,0,0)
  TSDiv.BackgroundColor3=Color3.new(0.156863,0.156863,0.156863); TSDiv.BorderSizePixel=0; TSDiv.ZIndex=5; TSDiv.Parent=TabStrip
  
  -- ========================
  -- CONTENT AREA
  -- ========================
  local ContentArea=Instance.new("Frame")
  ContentArea.Name="ContentArea"; ContentArea.Size=UDim2.new(1,-252,1,-56)
  ContentArea.Position=UDim2.new(0,252,0,44); ContentArea.BackgroundColor3=Color3.new(0,0,0)
  ContentArea.BackgroundTransparency=0; ContentArea.BorderSizePixel=0; ContentArea.ZIndex=2; ContentArea.Parent=Main
  
  -- ========================
  -- ENVY MINI
  -- ========================
  local EnvyMini=Instance.new("TextButton")
  EnvyMini.Name="EnvyMini"; EnvyMini.Size=UDim2.new(0,160,0,30); EnvyMini.Position=UDim2.new(0,50,0,50)
  EnvyMini.BackgroundColor3=Color3.new(0.0313726,0.0313726,0.0313726); EnvyMini.BorderSizePixel=0
  EnvyMini.Text="ENVY HUB"; EnvyMini.TextColor3=Color3.new(1,1,1); EnvyMini.Font=Enum.Font.GothamBold
  EnvyMini.TextSize=11; EnvyMini.ZIndex=20; EnvyMini.Visible=false; EnvyMini.Parent=SG
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=EnvyMini end
  
  do -- drag EnvyMini
      local md,mi,ms,mp
      EnvyMini.InputBegan:Connect(function(inp)
          if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
              md=true; ms=inp.Position; mp=EnvyMini.Position
              inp.Changed:Connect(function() if inp.UserInputState==Enum.UserInputState.End then md=false end end)
          end
      end)
      EnvyMini.InputChanged:Connect(function(inp)
          if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then mi=inp end
      end)
      UserInputService.InputChanged:Connect(function(inp)
          if inp==mi and md and not cfg.lockUI then
              local d=inp.Position-ms
              EnvyMini.Position=UDim2.new(mp.X.Scale,mp.X.Offset+d.X,mp.Y.Scale,mp.Y.Offset+d.Y)
          end
      end)
  end
  
  MinBtn.MouseButton1Click:Connect(function() Main.Visible=false; EnvyMini.Visible=true end)
  EnvyMini.MouseButton1Click:Connect(function() Main.Visible=true; EnvyMini.Visible=false end)
  EnvyMini.MouseEnter:Connect(function() EnvyMini.BackgroundColor3=Color3.new(0.1,0.1,0.1) end)
  EnvyMini.MouseLeave:Connect(function() EnvyMini.BackgroundColor3=Color3.new(0.0313726,0.0313726,0.0313726) end)
  
  -- ========================
  -- AIMBOT RADIUS SLIDER
  -- ========================
  local AimbotPanel=Instance.new("Frame")
  AimbotPanel.Size=UDim2.new(0,240,0,38); AimbotPanel.Position=UDim2.new(0.5,-120,1,-58)
  AimbotPanel.BackgroundColor3=Color3.new(0.0352941,0.0352941,0.0509804); AimbotPanel.BorderSizePixel=0
  AimbotPanel.ZIndex=5; AimbotPanel.Parent=SG
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,10); c.Parent=AimbotPanel end
  
  local APctLbl=Instance.new("TextLabel"); APctLbl.Size=UDim2.new(1,-20,0,16); APctLbl.Position=UDim2.new(0,10,0,6)
  APctLbl.BackgroundTransparency=1; APctLbl.Text="0%"; APctLbl.TextColor3=Color3.new(1,1,1)
  APctLbl.Font=Enum.Font.Gotham; APctLbl.TextSize=11; APctLbl.ZIndex=5; APctLbl.Parent=AimbotPanel
  
  local ARadLbl=Instance.new("TextLabel"); ARadLbl.Size=UDim2.new(0,110,0,16); ARadLbl.Position=UDim2.new(1,-120,0,6)
  ARadLbl.BackgroundTransparency=1; ARadLbl.Text="Radius: 8"; ARadLbl.TextColor3=Color3.new(1,1,1)
  ARadLbl.Font=Enum.Font.Gotham; ARadLbl.TextSize=11; ARadLbl.TextXAlignment=Enum.TextXAlignment.Right
  ARadLbl.ZIndex=5; ARadLbl.Parent=AimbotPanel
  
  local ASliderBg=Instance.new("Frame"); ASliderBg.Size=UDim2.new(1,-20,0,8); ASliderBg.Position=UDim2.new(0,10,0,22)
  ASliderBg.BackgroundColor3=Color3.new(0.0705882,0.0705882,0.0941176); ASliderBg.BorderSizePixel=0; ASliderBg.ZIndex=5; ASliderBg.Parent=AimbotPanel
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,5); c.Parent=ASliderBg end
  local ASliderFill=Instance.new("Frame"); ASliderFill.Size=UDim2.new(0,0,1,0)
  ASliderFill.BackgroundColor3=Color3.new(0.4,0.4,1); ASliderFill.BorderSizePixel=0; ASliderFill.ZIndex=6; ASliderFill.Parent=ASliderBg
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,5); c.Parent=ASliderFill end
  
  do -- slider input
      local sd=false
      ASliderBg.InputBegan:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then sd=true end end)
      UserInputService.InputEnded:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then sd=false end end)
      UserInputService.InputChanged:Connect(function(inp)
          if sd and (inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch) then
              local rel=math.clamp((inp.Position.X-ASliderBg.AbsolutePosition.X)/ASliderBg.AbsoluteSize.X,0,1)
              ASliderFill.Size=UDim2.new(rel,0,1,0)
              local r=math.floor(rel*100); cfg.grabRadius=r
              ARadLbl.Text="Radius: "..r; APctLbl.Text=r.."%"
          end
      end)
  end
  
  -- drag aimbot panel
  do
      local ad,ai,as,ap
      AimbotPanel.InputBegan:Connect(function(inp)
          if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
              ad=true; as=inp.Position; ap=AimbotPanel.Position
              inp.Changed:Connect(function() if inp.UserInputState==Enum.UserInputState.End then ad=false end end)
          end
      end)
      AimbotPanel.InputChanged:Connect(function(inp)
          if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then ai=inp end
      end)
      UserInputService.InputChanged:Connect(function(inp)
          if inp==ai and ad then
              local d=inp.Position-as
              AimbotPanel.Position=UDim2.new(ap.X.Scale,ap.X.Offset+d.X,ap.Y.Scale,ap.Y.Offset+d.Y)
          end
      end)
  end
  
  -- ========================
  -- ROW BUILDER HELPERS
  -- ========================
  local function hoverRow(f)
      f.MouseEnter:Connect(function() f.BackgroundColor3=Color3.new(0.08,0.08,0.08) end)
      f.MouseLeave:Connect(function() f.BackgroundColor3=Color3.new(0.054902,0.054902,0.054902) end)
  end
  
  local function makeHeader(parent, text, order)
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,18); f.BackgroundTransparency=1; f.LayoutOrder=order; f.Parent=parent
      local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,0,1,0); l.BackgroundTransparency=1
      l.Text=text; l.TextColor3=Color3.new(0.5,0.5,0.5); l.Font=Enum.Font.GothamBold; l.TextSize=8; l.TextXAlignment=Enum.TextXAlignment.Center; l.Parent=f
  end
  
  local function makeToggle(parent, text, order, cb)
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,38); f.BackgroundColor3=Color3.new(0.054902,0.054902,0.054902); f.BorderSizePixel=0; f.LayoutOrder=order; f.Parent=parent
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=f end
      local lbl=Instance.new("TextLabel"); lbl.Size=UDim2.new(1,-60,1,0); lbl.Position=UDim2.new(0,10,0,0)
      lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Color3.new(1,1,1); lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=10; lbl.Parent=f
      local bg=Instance.new("Frame"); bg.Size=UDim2.new(0,36,0,19); bg.Position=UDim2.new(1,-46,0.5,-9)
      bg.BackgroundColor3=Color3.new(0.0627451,0.0627451,0.0627451); bg.BorderSizePixel=0; bg.ZIndex=8; bg.Parent=f
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=bg end
      local dot=Instance.new("Frame"); dot.Size=UDim2.new(0,13,0,13); dot.Position=UDim2.new(0,2,0.5,-6)
      dot.BackgroundColor3=Color3.new(0.176471,0.176471,0.176471); dot.BorderSizePixel=0; dot.ZIndex=9; dot.Parent=bg
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,4); c.Parent=dot end
      local btn=Instance.new("TextButton"); btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""; btn.ZIndex=11; btn.Parent=bg
      local on=false
      local function upd()
          if on then bg.BackgroundColor3=Color3.new(0.2,0.6,1); dot.Position=UDim2.new(1,-15,0.5,-6); dot.BackgroundColor3=Color3.new(1,1,1)
          else bg.BackgroundColor3=Color3.new(0.0627451,0.0627451,0.0627451); dot.Position=UDim2.new(0,2,0.5,-6); dot.BackgroundColor3=Color3.new(0.176471,0.176471,0.176471) end
      end
      btn.Activated:Connect(function() on=not on; upd(); if cb then cb(on) end end)
      hoverRow(f)
      return f, function(v) on=v; upd() end
  end
  
  local function makeInput(parent, text, def, order, cb)
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,38); f.BackgroundColor3=Color3.new(0.054902,0.054902,0.054902); f.BorderSizePixel=0; f.LayoutOrder=order; f.Parent=parent
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=f end
      local lbl=Instance.new("TextLabel"); lbl.Size=UDim2.new(1,-84,1,0); lbl.Position=UDim2.new(0,10,0,0)
      lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Color3.new(1,1,1); lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=10; lbl.Parent=f
      local box=Instance.new("TextBox"); box.Size=UDim2.new(0,64,0,24); box.Position=UDim2.new(1,-74,0.5,-12)
      box.BackgroundColor3=Color3.new(0.0392157,0.0392157,0.0392157); box.BorderSizePixel=0; box.Text=tostring(def)
      box.TextColor3=Color3.new(1,1,1); box.Font=Enum.Font.GothamBold; box.TextSize=11; box.ClearTextOnFocus=false; box.ZIndex=11; box.Parent=f
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,5); c.Parent=box end
      do local s=Instance.new("UIStroke"); s.Color=Color3.new(0.27451,0.27451,0.27451); s.ZIndex=12; s.Parent=box end
      box.FocusLost:Connect(function() local v=tonumber(box.Text); if v and cb then cb(v) end end)
      hoverRow(f); return f, box
  end
  
  local function makeKeybind(parent, text, key, order, cb)
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,38); f.BackgroundColor3=Color3.new(0.054902,0.054902,0.054902); f.BorderSizePixel=0; f.LayoutOrder=order; f.Parent=parent
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=f end
      local lbl=Instance.new("TextLabel"); lbl.Size=UDim2.new(0,120,1,0); lbl.Position=UDim2.new(0,10,0,0)
      lbl.BackgroundTransparency=1; lbl.Text=text; lbl.TextColor3=Color3.new(1,1,1); lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=10; lbl.Parent=f
      local kb=Instance.new("TextButton"); kb.Size=UDim2.new(0,44,0,20); kb.Position=UDim2.new(1,-54,0.5,-10)
      kb.BackgroundColor3=Color3.new(0.0392157,0.0392157,0.0392157); kb.BorderSizePixel=0; kb.Text=key
      kb.TextColor3=Color3.new(1,1,1); kb.Font=Enum.Font.GothamBold; kb.TextSize=8; kb.ZIndex=11; kb.Parent=f
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,4); c.Parent=kb end
      local rowBtn=Instance.new("TextButton"); rowBtn.Size=UDim2.new(0.65,0,1,0); rowBtn.BackgroundTransparency=1; rowBtn.Text=""; rowBtn.ZIndex=6; rowBtn.Active=true; rowBtn.Parent=f
      rowBtn.Activated:Connect(function() if cb then cb() end end)
      hoverRow(f); return f, kb
  end
  
  -- ========================
  -- BUILD TABS
  -- ========================
  local tabNames={"Speed","Bat Aimbot","Mechanics","Movement","Performance","Settings"}
  local tabBtns={}; local tabSFs={}; local activeTab=nil
  
  local function setTab(name)
      activeTab=name
      for n,b in pairs(tabBtns) do b.BackgroundColor3=(n==name) and Color3.new(0.12,0.12,0.12) or Color3.new(0.0627451,0.0627451,0.0627451) end
      for n,s in pairs(tabSFs)  do s.Visible=(n==name) end
  end
  
  for i,name in ipairs(tabNames) do
      local btn=Instance.new("TextButton"); btn.Size=UDim2.new(1,0,0,34)
      btn.BackgroundColor3=Color3.new(0.0627451,0.0627451,0.0627451); btn.BorderSizePixel=0
      btn.Text=""; btn.ZIndex=7; btn.LayoutOrder=i; btn.Parent=TSInner
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=btn end
      local bl=Instance.new("TextLabel"); bl.Size=UDim2.new(1,0,1,0); bl.BackgroundTransparency=1
      bl.Text=name; bl.TextColor3=Color3.new(1,1,1); bl.Font=Enum.Font.GothamBold; bl.TextSize=9
      bl.TextXAlignment=Enum.TextXAlignment.Center; bl.TextWrapped=true; bl.ZIndex=9; bl.Parent=btn
      tabBtns[name]=btn
  
      local sf=Instance.new("ScrollingFrame"); sf.Size=UDim2.new(1,0,1,0)
      sf.BackgroundColor3=Color3.new(0,0,0); sf.BackgroundTransparency=0; sf.BorderSizePixel=0
      sf.ScrollBarThickness=2; sf.ScrollBarImageColor3=Color3.new(0.27451,0.27451,0.27451)
      sf.AutomaticCanvasSize=Enum.AutomaticSize.Y; sf.CanvasSize=UDim2.new(0,0,0,0)
      sf.Visible=false; sf.ZIndex=3; sf.Parent=ContentArea
      do local l=Instance.new("UIListLayout"); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Padding=UDim.new(0,4); l.Parent=sf end
      do local p=Instance.new("UIPadding"); p.PaddingLeft=UDim.new(0,8); p.PaddingRight=UDim.new(0,8); p.PaddingTop=UDim.new(0,8); p.PaddingBottom=UDim.new(0,10); p.Parent=sf end
      tabSFs[name]=sf
  
      btn.Activated:Connect(function() setTab(name) end)
      btn.MouseEnter:Connect(function() if activeTab~=name then btn.BackgroundColor3=Color3.new(0.09,0.09,0.09) end end)
      btn.MouseLeave:Connect(function() if activeTab~=name then btn.BackgroundColor3=Color3.new(0.0627451,0.0627451,0.0627451) end end)
  end
  
  -- ========================
  -- SPEED TAB
  -- ========================
  local spSF=tabSFs["Speed"]
  makeHeader(spSF,"SPEED CONFIGURATION",1)
  makeInput(spSF,"Normal Speed",    60,   2,function(v) cfg.normalSpeed=v end)
  makeInput(spSF,"Carry Speed",     30,   3,function(v) cfg.carrySpeed=v end)
  makeInput(spSF,"Lagger Speed",    15,   4,function(v) cfg.laggerSpeed=v end)
  makeInput(spSF,"Lagger Carry Speed",24.5,5,function(v) cfg.laggerCarrySpeed=v end)
  
  -- Mode row
  do
      local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,38); f.BackgroundColor3=Color3.new(0.054902,0.054902,0.054902); f.BorderSizePixel=0; f.LayoutOrder=6; f.Parent=spSF
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=f end
      local l=Instance.new("TextLabel"); l.Size=UDim2.new(0,80,1,0); l.Position=UDim2.new(0,10,0,0); l.BackgroundTransparency=1
      l.Text="Mode"; l.TextColor3=Color3.new(1,1,1); l.Font=Enum.Font.GothamBold; l.TextSize=11; l.TextXAlignment=Enum.TextXAlignment.Left; l.ZIndex=10; l.Parent=f
      local ml=Instance.new("TextLabel"); ml.Size=UDim2.new(0,80,1,0); ml.Position=UDim2.new(0,88,0,0); ml.BackgroundTransparency=1
      ml.Text="Normal"; ml.TextColor3=Color3.new(0.627451,0.627451,0.627451); ml.Font=Enum.Font.Gotham; ml.TextSize=10; ml.ZIndex=10; ml.Parent=f
      local kb=Instance.new("TextButton"); kb.Size=UDim2.new(0,44,0,20); kb.Position=UDim2.new(1,-54,0.5,-10)
      kb.BackgroundColor3=Color3.new(0.0392157,0.0392157,0.0392157); kb.BorderSizePixel=0; kb.Text="Q"
      kb.TextColor3=Color3.new(1,1,1); kb.Font=Enum.Font.GothamBold; kb.TextSize=8; kb.ZIndex=11; kb.Parent=f
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,4); c.Parent=kb end
      local rb=Instance.new("TextButton"); rb.Size=UDim2.new(0.65,0,1,0); rb.BackgroundTransparency=1; rb.Text=""; rb.ZIndex=6; rb.Parent=f
      local modes={"Normal","Carry"}; local mi=1
      rb.Activated:Connect(function() mi=mi%#modes+1; cfg.currentMode=modes[mi]; ml.Text=modes[mi] end)
      hoverRow(f)
  end
  
  -- Lagger Mode row
  makeKeybind(spSF,"Lagger Mode","R",7,function() cfg.laggerMode=not cfg.laggerMode end)
  
  -- ========================
  -- BAT AIMBOT TAB
  -- ========================
  local batSF=tabSFs["Bat Aimbot"]
  makeHeader(batSF,"BAT COMBAT",1)
  makeKeybind(batSF,"Auto Bat","E",2,function() cfg.autoBat=not cfg.autoBat end)
  
  -- ========================
  -- MECHANICS TAB
  -- ========================
  local mechSF=tabSFs["Mechanics"]
  makeHeader(mechSF,"GAME MECHANICS",1)
  makeToggle(mechSF,"Auto Grab",2,function(v) cfg.autoGrab=v end)
  makeInput(mechSF,"Grab Radius",8,3,function(v) cfg.grabRadius=v; ARadLbl.Text="Radius: "..v end)
  makeInput(mechSF,"Steal Duration",0.2,4,function(v) cfg.stealDuration=v end)
  makeToggle(mechSF,"Infinite Jump",5,function(v) cfg.infiniteJump=v end)
  makeToggle(mechSF,"Anti Ragdoll",6,function(v)
      cfg.antiRagdoll=v
      if v then local c=getChar(); if c then for _,d in pairs(c:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("BallSocketConstraint") then d.Enabled=true end end end end
  end)
  makeToggle(mechSF,"Unwalk",7,function(v)
      cfg.unwalk=v; local hum=getHum()
      if hum then hum.WalkSpeed=v and 0 or cfg.normalSpeed end
  end)
  makeToggle(mechSF,"Medusa Counter",8,function(v) cfg.medusaCounter=v end)
  makeToggle(mechSF,"Bat Counter",9,function(v) cfg.batCounter=v end)
  makeToggle(mechSF,"Desync",10,function(v) cfg.desync=v; setupDesync() end)
  
  -- ========================
  -- MOVEMENT TAB
  -- ========================
  local movSF=tabSFs["Movement"]
  makeHeader(movSF,"MOVEMENT & TELEPORT",1)
  makeKeybind(movSF,"Auto Left","Z",2,function() cfg.autoLeft=not cfg.autoLeft; cfg.autoRight=false end)
  makeKeybind(movSF,"Auto Right","C",3,function() cfg.autoRight=not cfg.autoRight; cfg.autoLeft=false end)
  makeKeybind(movSF,"Drop","X",4,function() doDrop() end)
  makeKeybind(movSF,"TP Down","F",5,function() tpDown() end)
  makeToggle(movSF,"Auto TP Down",6,function(v) cfg.autoTPDown=v end)
  makeInput(movSF,"TP Down Height",20,7,function(v) cfg.tpDownHeight=v end)
  
  -- ========================
  -- PERFORMANCE TAB
  -- ========================
  local perfSF=tabSFs["Performance"]
  makeHeader(perfSF,"PERFORMANCE",1)
  makeToggle(perfSF,"Anti Lag",2,function(v) cfg.antiLag=v; if v then applyAntiLag() end end)
  makeToggle(perfSF,"Stretch Rez",3,function(v) cfg.stretchRez=v end)
  makeToggle(perfSF,"Remove Accessories",4,function(v) cfg.removeAccess=v; if v then removeAccessories() end end)
  makeToggle(perfSF,"Dark Mode",5,function(v) cfg.darkMode=v; applyDarkMode(v) end)
  
  -- ========================
  -- SETTINGS TAB
  -- ========================
  local setsSF=tabSFs["Settings"]
  makeHeader(setsSF,"INTERFACE & BINDS",1)
  makeInput(setsSF,"UI Scale",100,2,function(v) UIScaleInst.Scale=v/100 end)
  makeKeybind(setsSF,"Hide / Show GUI","LeftControl",3,nil)
  makeToggle(setsSF,"Lock UI",4,function(v) cfg.lockUI=v end)
  
  local saveBtn=Instance.new("TextButton"); saveBtn.Size=UDim2.new(1,0,0,36)
  saveBtn.BackgroundColor3=Color3.new(1,1,1); saveBtn.BorderSizePixel=0; saveBtn.Text="Save Config"
  saveBtn.TextColor3=Color3.new(0,0,0); saveBtn.Font=Enum.Font.GothamBold; saveBtn.TextSize=11
  saveBtn.ZIndex=5; saveBtn.LayoutOrder=5; saveBtn.Parent=setsSF
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=saveBtn end
  saveBtn.MouseButton1Click:Connect(function()
      pcall(function()
          writefile("EnvyHub_Config.json", HttpService:JSONEncode({
              normalSpeed=cfg.normalSpeed, carrySpeed=cfg.carrySpeed,
              laggerSpeed=cfg.laggerSpeed, laggerCarrySpeed=cfg.laggerCarrySpeed,
          }))
      end)
      saveBtn.Text="Saved!"; task.delay(1.5,function() saveBtn.Text="Save Config" end)
  end)
  saveBtn.MouseEnter:Connect(function() saveBtn.BackgroundColor3=Color3.new(0.85,0.85,0.85) end)
  saveBtn.MouseLeave:Connect(function() saveBtn.BackgroundColor3=Color3.new(1,1,1) end)
  
  local resetBtn=Instance.new("TextButton"); resetBtn.Size=UDim2.new(1,0,0,36)
  resetBtn.BackgroundColor3=Color3.new(0.054902,0.054902,0.054902); resetBtn.BorderSizePixel=0
  resetBtn.Text="Reset Mobile Buttons"; resetBtn.TextColor3=Color3.new(1,1,1); resetBtn.Font=Enum.Font.GothamBold
  resetBtn.TextSize=11; resetBtn.ZIndex=5; resetBtn.LayoutOrder=6; resetBtn.Parent=setsSF
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=resetBtn end
  resetBtn.MouseButton1Click:Connect(function()
      if SG:FindFirstChild("MobileButtonsPanel") then SG.MobileButtonsPanel.Position=UDim2.new(1,-162,1,-306) end
  end)
  
  -- ========================
  -- MOBILE PANEL
  -- ========================
  local MobPanel=Instance.new("Frame"); MobPanel.Name="MobileButtonsPanel"
  MobPanel.Size=UDim2.new(0,142,0,286); MobPanel.Position=UDim2.new(1,-162,1,-306)
  MobPanel.BackgroundColor3=Color3.new(0.0313726,0.0313726,0.0313726); MobPanel.BackgroundTransparency=0.3
  MobPanel.BorderSizePixel=0; MobPanel.ZIndex=95; MobPanel.Parent=SG
  do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,10); c.Parent=MobPanel end
  
  do -- drag mobile panel
      local md,ms,mp
      MobPanel.InputBegan:Connect(function(inp)
          if inp.UserInputType==Enum.UserInputType.Touch then
              md=true; ms=inp.Position; mp=MobPanel.Position
              inp.Changed:Connect(function() if inp.UserInputState==Enum.UserInputState.End then md=false end end)
          end
      end)
      MobPanel.InputEnded:Connect(function() md=false end)
      UserInputService.InputChanged:Connect(function(inp)
          if md and inp.UserInputType==Enum.UserInputType.Touch then
              local d=inp.Position-ms
              MobPanel.Position=UDim2.new(mp.X.Scale,mp.X.Offset+d.X,mp.Y.Scale,mp.Y.Offset+d.Y)
          end
      end)
  end
  
  local function makeMobBtn(name,pos,txt,cb)
      local b=Instance.new("TextButton"); b.Name=name; b.Size=UDim2.new(0,58,0,58); b.Position=pos
      b.BackgroundColor3=Color3.new(0,0,0); b.BackgroundTransparency=0.4; b.Text=txt
      b.TextColor3=Color3.new(1,1,1); b.Font=Enum.Font.GothamBold; b.TextSize=9
      b.TextScaled=false; b.TextWrapped=true; b.LineHeight=1.2; b.AutoButtonColor=false; b.ZIndex=99; b.Parent=MobPanel
      do local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=b end
      do local s=Instance.new("UIStroke"); s.Color=Color3.new(0.3,0.3,0.3); s.Parent=b end
      b.Activated:Connect(cb); return b
  end
  
  makeMobBtn("Btn_Drop",        UDim2.new(0,6, 0,6),   "DROP\nBR",       function() doDrop() end)
  makeMobBtn("Btn_AutoLeft",    UDim2.new(0,78,0,6),   "AUTO\nLEFT",     function() cfg.autoLeft=not cfg.autoLeft; cfg.autoRight=false end)
  makeMobBtn("Btn_AutoBat",     UDim2.new(0,6, 0,78),  "BAT\nAIMBOT",    function() cfg.autoBat=not cfg.autoBat end)
  makeMobBtn("Btn_AutoRight",   UDim2.new(0,78,0,78),  "AUTO\nRIGHT",    function() cfg.autoRight=not cfg.autoRight; cfg.autoLeft=false end)
  makeMobBtn("Btn_TPDown",      UDim2.new(0,6, 0,150), "TP\nDOWN",       function() tpDown() end)
  makeMobBtn("Btn_Speed",       UDim2.new(0,78,0,150), "CARRY\nSPD",     function() cfg.currentMode=cfg.currentMode=="Carry" and "Normal" or "Carry" end)
  makeMobBtn("Btn_Lagger",      UDim2.new(0,78,0,222), "LAGGER\nMODE",   function() cfg.laggerMode=not cfg.laggerMode end)
  makeMobBtn("Btn_LaggerCarry", UDim2.new(0,6, 0,222), "LAGGER\nCARRY",  function() cfg.currentMode=cfg.currentMode=="LaggerCarry" and "Normal" or "LaggerCarry" end)
  
  -- ========================
  -- BILLBOARD GUI
  -- ========================
  local BB=Instance.new("BillboardGui"); BB.Name="EnvyMobileBB"
  BB.Size=UDim2.new(0,160,0,52); BB.StudsOffset=Vector3.new(0,3,0); BB.AlwaysOnTop=true
  
  local SpeedLbl=Instance.new("TextLabel"); SpeedLbl.Name="SpeedBillLbl"
  SpeedLbl.Size=UDim2.new(1,0,0,24); SpeedLbl.Position=UDim2.new(0,0,0,0); SpeedLbl.BackgroundTransparency=1
  SpeedLbl.Text="0.0"; SpeedLbl.TextColor3=Color3.new(1,1,1); SpeedLbl.Font=Enum.Font.GothamBold
  SpeedLbl.TextScaled=true; SpeedLbl.TextStrokeTransparency=0; SpeedLbl.TextStrokeColor3=Color3.new(0,0,0); SpeedLbl.Parent=BB
  
  local ModeLbl=Instance.new("TextLabel"); ModeLbl.Size=UDim2.new(1,0,0,28); ModeLbl.Position=UDim2.new(0,0,0,26)
  ModeLbl.BackgroundTransparency=1; ModeLbl.Text="Normal"; ModeLbl.TextColor3=Color3.new(0.7,0.7,0.7)
  ModeLbl.Font=Enum.Font.Gotham; ModeLbl.TextScaled=true; ModeLbl.TextStrokeTransparency=0.1
  ModeLbl.TextStrokeColor3=Color3.new(0,0,0); ModeLbl.Parent=BB
  
  -- ========================
  -- CHARACTER INIT
  -- ========================
  local function onChar(char)
      local hrp=char:WaitForChild("HumanoidRootPart",10); if not hrp then return end
      BB.Adornee=hrp; BB.Parent=char
      if cfg.desync then task.wait(1); setupDesync() end
      if cfg.removeAccess then removeAccessories() end
      char.DescendantAdded:Connect(function(d)
          if cfg.antiRagdoll and (d:IsA("Motor6D") or d:IsA("BallSocketConstraint")) then d.Enabled=true end
      end)
  end
  
  if LocalPlayer.Character then task.spawn(onChar,LocalPlayer.Character) end
  LocalPlayer.CharacterAdded:Connect(onChar)
  
  -- ========================
  -- KEYBOARD INPUT
  -- ========================
  UserInputService.InputBegan:Connect(function(inp,gpe)
      if gpe then return end
      if inp.KeyCode==cfg.hideKey then
          Main.Visible=not Main.Visible; EnvyMini.Visible=not Main.Visible
      elseif inp.KeyCode==cfg.autoLeftKey  then cfg.autoLeft=not cfg.autoLeft; cfg.autoRight=false
      elseif inp.KeyCode==cfg.autoRightKey then cfg.autoRight=not cfg.autoRight; cfg.autoLeft=false
      elseif inp.KeyCode==cfg.dropKey      then doDrop()
      elseif inp.KeyCode==cfg.tpDownKey    then tpDown()
      elseif inp.KeyCode==cfg.autoBatKey   then cfg.autoBat=not cfg.autoBat
      elseif inp.KeyCode==cfg.laggerKey    then cfg.laggerMode=not cfg.laggerMode
      elseif inp.KeyCode==cfg.modeKey      then cfg.currentMode=cfg.currentMode=="Normal" and "Carry" or "Normal"
      end
  end)
  
  UserInputService.JumpRequest:Connect(function()
      if cfg.infiniteJump then local hum=getHum(); if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end end
  end)
  
  -- ========================
  -- MAIN LOOP
  -- ========================
  RunService.Stepped:Connect(function()
      local char=getChar(); if not char then return end
      local hrp=char:FindFirstChild("HumanoidRootPart"); local hum=char:FindFirstChildOfClass("Humanoid")
      if not hrp or not hum then return end
      local spd=getTargetSpeed()
      local mv=hum.MoveDirection
      if mv.Magnitude>0 then
          hrp.Velocity=Vector3.new(mv.X*spd, hrp.Velocity.Y, mv.Z*spd)
      end
      if cfg.autoLeft then
          local cf=hrp.CFrame
          hrp.Velocity=Vector3.new(-cf.LookVector.Z*spd, hrp.Velocity.Y, cf.LookVector.X*spd)
      elseif cfg.autoRight then
          local cf=hrp.CFrame
          hrp.Velocity=Vector3.new(cf.LookVector.Z*spd, hrp.Velocity.Y, -cf.LookVector.X*spd)
      end
      if cfg.autoTPDown then hrp.CFrame=hrp.CFrame+Vector3.new(0,-cfg.tpDownHeight,0) end
      local realSpd=Vector3.new(hrp.Velocity.X,0,hrp.Velocity.Z).Magnitude
      SpeedLbl.Text=string.format("%.1f",realSpd)
      ModeLbl.Text=cfg.currentMode..(cfg.laggerMode and " [L]" or "")
  end)
  
  RunService.Heartbeat:Connect(function()
      -- Anti Ragdoll
      if cfg.antiRagdoll then
          local char=getChar(); if char then
              for _,v in pairs(char:GetDescendants()) do
                  if (v:IsA("Motor6D") or v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint")) and not v.Enabled then v.Enabled=true end
              end
          end
      end
      -- Medusa / Bat counter
      if cfg.medusaCounter or cfg.batCounter then
          local hum=getHum(); if hum then
              pcall(function()
                  local st=hum:GetState()
                  if st==Enum.HumanoidStateType.FallingDown or st==Enum.HumanoidStateType.Ragdoll then
                      hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                  end
              end)
          end
      end
      -- Lagger mode: freeze nearby targets
      if cfg.laggerMode then
          local myHRP=getHRP(); if not myHRP then return end
          for _,plr in ipairs(Players:GetPlayers()) do
              if plr~=LocalPlayer then
                  local char=plr.Character; if char then
                      local hrp=char:FindFirstChild("HumanoidRootPart")
                      local hum=char:FindFirstChildOfClass("Humanoid")
                      if hrp and hum and hum.Health>0 then
                          if (hrp.Position-myHRP.Position).Magnitude<60 then
                              pcall(function()
                                  hrp.AssemblyLinearVelocity=hrp.AssemblyLinearVelocity
                              end)
                          end
                      end
                  end
              end
          end
      end
      -- Auto Bat
      if cfg.autoBat then
          local char=getChar(); if char then
              local tool=char:FindFirstChildOfClass("Tool")
              if tool then pcall(function() tool:Activate() end) end
          end
      end
      -- Auto Grab
      if cfg.autoGrab then
          local myHRP=getHRP(); if myHRP then
              for _,plr in ipairs(Players:GetPlayers()) do
                  if plr~=LocalPlayer then
                      local char=plr.Character; if char then
                          local hrp=char:FindFirstChild("HumanoidRootPart")
                          local hum=char:FindFirstChildOfClass("Humanoid")
                          if hrp and hum and hum.Health>0 and (hrp.Position-myHRP.Position).Magnitude<=cfg.grabRadius then
                              pcall(function()
                                  local rem=game.ReplicatedStorage:FindFirstChild("Grab",true)
                                  if rem then rem:FireServer(plr) end
                              end)
                          end
                      end
                  end
              end
          end
      end
  end)
