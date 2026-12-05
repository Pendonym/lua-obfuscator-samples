 
                                                                                local repo=            
                                                                                                                         
                                                                                                                                   
                                                                "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/";local   
                                                            Library=loadstring(game:HttpGet(repo   .. "Library.lua" ))();local Options=    
                                                          Library.Options;local Players=game:GetService("Players");local HttpService=game:   
                                                        GetService("HttpService");local player=Players.LocalPlayer;local Window=Library:       
                                                      CreateWindow({Title="Character Settings",Footer="Obsidian",NotifySide="Right",             
                                                    ShowCustomCursor=true});local Settings=Window:AddTab("Settings","settings");local function     
                                                  getHumanoid() local char=player.Character;return char and char:FindFirstChildOfClass("Humanoid")   
                                                  ;end local function safeSet(prop,value) local h=getHumanoid();if  not h then return;end pcall(       
                                                function() h[prop]=value;end);end local function optValue(key,default) if Options[key] then local ok,v=  
                                                pcall(function() return Options[key].Value;end);if (ok and (v~=nil)) then return v;end end return default  
                                              ;end local function notify(title,desc) pcall(function() Library:Notify({Title=title,Description=desc,Time=3})  
                                              ;end);end local function applyAll() local h=getHumanoid();if  not h then notify("No Humanoid",                 
                                            "Spawn in first, then re-apply.");return;end h.WalkSpeed=tonumber(optValue("WalkSpeedInput","16")) or 16 ;h.       
                                            MaxSlopeAngle=tonumber(optValue("MaxSlopeAngleInput","89")) or 89 ;h.AutoRotate=optValue("AutoRotateToggle",true);h  
                                          .AutoJumpEnabled=optValue("AutoJumpToggle",false);local jumpVal=tonumber(optValue("JumpValueInput","50")) or 50 ;if h.   
                                          UseJumpPower then h.JumpPower=jumpVal;else h.JumpHeight=jumpVal;end h.HipHeight=tonumber(optValue("HipHeightInput","0"))   
                                          or 0 ;h.PlatformStand=optValue("PlatformStandToggle",false);h.Sit=optValue("SitToggle",false);h.BreakJointsOnDeath=optValue  
                                          ("BreakJointsToggle",true);local maxHp=tonumber(optValue("MaxHealthInput","100")) or 100 ;h.MaxHealth=maxHp;h.Health=math.   
                                        min(tonumber(optValue("HealthInput",tostring(maxHp))) or maxHp ,maxHp);pcall(function() h.HealthRegenerationRate=tonumber(       
                                        optValue("RegenRateInput","0.01")) or 0.01 ;end);pcall(function() h.  --[[==============================]]HealthRegenerationDelay  
                                        =tonumber(optValue("RegenDelayInput","5")) or 5 ;end);h.    --[[============================================]]CameraOffset=        
                                        Vector3.new(tonumber(optValue("CamOffsetXInput","0"))   --[[======================================================]]or 0 ,tonumber(  
                                      optValue("CamOffsetYInput","0")) or 0 ,tonumber(      --[[==========================================================]]optValue(          
                                      "CamOffsetZInput","0")) or 0 );end local            --[[==============================================================]]PROFILE_DIR=     
                                      "ObsidianProfiles";local SETTING_KEYS={             --[[================================================================]]                 
                                      "WalkSpeedInput","MaxSlopeAngleInput",              --[[==================================================================]]               
                                      "AutoRotateToggle","AutoJumpToggle",                --[[==================================================================]]                   
                                    "JumpValueInput","HipHeightInput",                    --[[====================================================================]]               
                    "PlatformStandToggle","SitToggle","BreakJointsToggle",                --[[====================================================================]]                 
              "MaxHealthInput","HealthInput","RegenRateInput","RegenDelayInput",          --[[======================================================================]]               
            "CamOffsetXInput","CamOffsetYInput","CamOffsetZInput"};local function         --[[======================================================================]]ensureDir()    
          if (isfolder and  not isfolder(PROFILE_DIR)) then pcall(makefolder,PROFILE_DIR) --[[======================================================================]];end end       
        local function listProfiles() local out={};if (isfolder and isfolder(PROFILE_DIR) --[[======================================================================]]) then local   
        ok,files=pcall(listfiles,PROFILE_DIR);if ok then for _,f in ipairs(files) do      --[[======================================================================]]local name=f:  
      match("([^/\\]+)%.json$");if name then table.insert(out,name);end end end end if (  --[[======================================================================]]#out==0) then  
       out={"-- none --"};end return out;end local function saveProfile(name) if ( not name --[[==================================================================]] or (name==""))  
       then notify("Save Failed","Enter a profile name first.");return;end ensureDir();     --[[================================================================]]local data={};for  
     _,key in ipairs(SETTING_KEYS) do if Options[key] then local ok,v=pcall(function()      --[[==============================================================]]return Options[    
    key].Value;end);if ok then data[key]=v;end end end local ok,encoded=pcall(function()      --[[==========================================================]]return HttpService:  
    JSONEncode(data);end);if  not ok then notify("Save Failed","JSON encode error.");return;end --[[====================================================]] local ok2=pcall(        
    writefile,PROFILE_DIR   .. "/"   .. name   .. ".json" ,encoded);if ok2 then notify("Saved",   --[[==============================================]]"Profile '"   .. name      
    .. "' written to disk." );Options.ProfileDropdown:Refresh(listProfiles());else notify(            --[[====================================]]"Save Failed",                 
    "Could not write file.");end end local function loadProfile(name) if ( not name or (name==            --[[========================]]"-- none --")) then return;end local   
    path=PROFILE_DIR   .. "/"   .. name   .. ".json" ;if  not (isfile and isfile(path)) then notify("Load Failed","Profile not found.");return;end local ok,raw=pcall(       
  readfile,path);if  not ok then notify("Load Failed","Could not read file.");return;end local ok2,data=pcall(function() return HttpService:JSONDecode(raw);end);if ( not  
   ok2 or (type(data)~="table")) then notify("Load Failed","Invalid profile format.");return;end for key,val in pairs(data) do if Options[key] then pcall(function()     
  Options[key]:SetValue(val);end);end end applyAll();notify("Loaded","Profile '"   .. name   .. "' applied." );end local function deleteProfile(name) if ( not name or (   
  name=="-- none --")) then return;end local path=PROFILE_DIR   .. "/"   .. name   .. ".json" ;if (isfile and isfile(path)) then pcall(delfile,path);notify("Deleted",     
  "Profile '"   .. name   .. "' removed." );Options.ProfileDropdown:Refresh(listProfiles());end end local MoveGroup=Settings:AddGroupbox({Side="Left",Name="Movement",     
  Description="Walk speed, slope angle, auto-rotate"});MoveGroup:AddInput("WalkSpeedInput",{Text="Walk Speed",Default="16",Numeric=true,Finished=false,ClearTextOnFocus=   
  false,Callback=function(v) local n=tonumber(v);if n then safeSet("WalkSpeed",n);end end});MoveGroup:AddInput("MaxSlopeAngleInput",{Text="Max Slope Angle",Default="89",  
  Numeric=true,Finished=false,ClearTextOnFocus=false,Callback=function(v) local n=tonumber(v);if n then safeSet("MaxSlopeAngle",n);end end});MoveGroup:AddToggle(          
  "AutoRotateToggle",{Text="Auto Rotate",Default=true,Callback=function(v) safeSet("AutoRotate",v);end});MoveGroup:AddToggle("AutoJumpToggle",{Text="Auto Jump (Mobile)",  
  Default=false,Callback=function(v) safeSet("AutoJumpEnabled",v);end});local JumpGroup=Settings:AddGroupbox({Side="Left",Name="Jump",Description=                         
  "Writes JumpPower (R6) or JumpHeight (R15) automatically"});JumpGroup:AddInput("JumpValueInput",{Text="Jump Power / Height",Default="50",Numeric=true,Finished=false,    
  ClearTextOnFocus=false,Callback=function(v) local n=tonumber(v);if  not n then return;end local h=getHumanoid();if  not h then return;end if h.UseJumpPower then h.        
  JumpPower=n;else h.JumpHeight=n;end end});local PhysicsGroup=Settings:AddGroupbox({Side="Left",Name="Physics",Description="HipHeight, PlatformStand, Sit, Joints"});       
  PhysicsGroup:AddInput("HipHeightInput",{Text="Hip Height",Default="0",Numeric=true,Finished=false,ClearTextOnFocus=false,Callback=function(v) local n=tonumber(v);if n     
  then safeSet("HipHeight",n);end end});PhysicsGroup:AddToggle("PlatformStandToggle",{Text="Platform Stand",Default=false,Callback=function(v) safeSet("PlatformStand",v);   
  end});PhysicsGroup:AddToggle("SitToggle",{Text="Sit",Default=false,Callback=function(v) safeSet("Sit",v);end});PhysicsGroup:AddToggle("BreakJointsToggle",{Text=           
  "Break Joints on Death",Default=true,Callback=function(v) safeSet("BreakJointsOnDeath",v);end});local HealthGroup=Settings:AddGroupbox({Side="Right",Name="Health",        
  Description="Max, current, regeneration"});HealthGroup:AddInput("MaxHealthInput",{Text="Max Health",Default="100",Numeric=true,Finished=false,ClearTextOnFocus=false,      
  Callback=function(v) local n=tonumber(v);if n then safeSet("MaxHealth",n);end end});HealthGroup:AddInput("HealthInput",{Text="Current Health",Default="100",Numeric=true,  
  Finished=false,ClearTextOnFocus=false,Callback=function(v) local n=tonumber(v);if  not n then return;end local h=getHumanoid();if h then h.Health=math.min(n,h.MaxHealth)  
  ;end end});HealthGroup:AddInput("RegenRateInput",{Text="Regen Rate",Default="0.01",Numeric=true,Finished=false,ClearTextOnFocus=false,Callback=function(v) local n=        
  tonumber(v);if n then safeSet("HealthRegenerationRate",n);end end});HealthGroup:AddInput("RegenDelayInput",{Text="Regen Delay",Default="5",Numeric=true,Finished=false,    
  ClearTextOnFocus=false,Callback=function(v) local n=tonumber(v);if n then safeSet("HealthRegenerationDelay",n);end end});local CamGroup=Settings:AddGroupbox({Side=        
  "Right",Name="Camera Offset",Description="Shift the camera relative to the character"});local function updateCam() local h=getHumanoid();if  not h then return;end h.      
  CameraOffset=Vector3.new(tonumber(optValue("CamOffsetXInput","0")) or 0 ,tonumber(optValue("CamOffsetYInput","0")) or 0 ,tonumber(optValue("CamOffsetZInput","0")) or 0  
   );end CamGroup:AddInput("CamOffsetXInput",{Text="Offset X",Default="0",Numeric=true,Finished=false,ClearTextOnFocus=false,Callback=function() updateCam();end});        
  CamGroup:AddInput("CamOffsetYInput",{Text="Offset Y",Default="0",Numeric=true,Finished=false,ClearTextOnFocus=false,Callback=function() updateCam();end});CamGroup:      
    AddInput("CamOffsetZInput",{Text="Offset Z",Default="0",Numeric=true,Finished=false,ClearTextOnFocus=false,Callback=function() updateCam();end});local ProfileGroup=   
    Settings:AddGroupbox({Side="Right",Name="Profiles",Description="Save / load whole configurations"});ProfileGroup:AddInput("ProfileNameInput",{Text="Profile Name",     
    Default="",Placeholder="my_loadout",Finished=true,ClearTextOnFocus=false});ProfileGroup:AddDropdown("ProfileDropdown",{Values=listProfiles(),Default="-- none --",     
    Multi=false,Callback=function() end});ProfileGroup:AddButton({Text="Save Profile",Func=function() saveProfile(Options.ProfileNameInput.Value);end});ProfileGroup:      
      AddButton({Text="Load Profile",Func=function() loadProfile(Options.ProfileDropdown.Value);end});ProfileGroup:AddButton({Text="Delete Profile",Func=function()      
      deleteProfile(Options.ProfileDropdown.Value);end});ProfileGroup:AddButton({Text="Refresh List",Func=function() Options.ProfileDropdown:Refresh(listProfiles());    
      end});player.CharacterAdded:Connect(function(char) local h=char:WaitForChild("Humanoid",5);if  not h then return;end task.wait(0.2);applyAll();end);if             
        getHumanoid() then applyAll();end print("[Obsidian Settings] Loaded — everything lives in the Settings tab.");