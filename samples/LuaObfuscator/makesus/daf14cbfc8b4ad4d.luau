 
                                                                                local repo=            
                                                                                                                         
                                                                                                                                   
                                                                "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/";local   
                                                            Library=loadstring(game:HttpGet(repo   .. "Library.lua" ))();local Options=    
                                                          Library.Options;local Players=game:GetService("Players");local player=Players.     
                                                        LocalPlayer;local Window=Library:CreateWindow({Title="Character Stats",Footer=         
                                                      "Obsidian",NotifySide="Right",ShowCustomCursor=true});local Tabs={Main=Window:AddTab(      
                                                    "Main","user")};local Group=Tabs.Main:AddGroupbox({Side="Left",Name="Character Settings",      
                                                  Description="Adjust walk speed and jump power"});local function getHumanoid() local char=player.   
                                                  Character;return char and char:FindFirstChildOfClass("Humanoid") ;end local function applyStats()    
                                                local h=getHumanoid();if  not h then return;end local walk=tonumber(Options.WalkSpeedInput.Value);local  
                                                 jump=tonumber(Options.JumpPowerInput.Value);if walk then h.WalkSpeed=walk;end if jump then if h.          
                                              UseJumpPower then h.JumpPower=jump;else h.JumpHeight=jump;end end end Group:AddInput("WalkSpeedInput",{Text=   
                                              "Walk Speed",Default="16",Numeric=true,Finished=false,ClearTextOnFocus=false,Placeholder="16",Tooltip=         
                                            "Set your walk speed (e.g. 16)",Callback=function(value) local num=tonumber(value);if num then local h=            
                                            getHumanoid();if h then h.WalkSpeed=num;end end end});Group:AddInput("JumpPowerInput",{Text="Jump Power",Default=    
                                          "50",Numeric=true,Finished=false,ClearTextOnFocus=false,Placeholder="50",Tooltip=                                        
                                          "Set jump power (or jump height for R15)",Callback=function(value) local num=tonumber(value);if num then local h=          
                                          getHumanoid();if h then if h.UseJumpPower then h.JumpPower=num;else h.JumpHeight=num;end end end end});Group:AddButton({     
                                          Text="Apply Now",Func=applyStats,Tooltip="Re-apply the current values immediately"});player.CharacterAdded:Connect(function  
                                        (char) local h=char:WaitForChild("Humanoid",5);if  not h then return;end task.wait(0.1);local walk=tonumber(Options.             
                                        WalkSpeedInput.Value);local jump=tonumber(Options.JumpPowerInput.     --[[==============================]]Value);if walk then h.   
                                        WalkSpeed=walk;end if jump then if h.UseJumpPower then h.   --[[============================================]]JumpPower=jump;else  
                                         h.JumpHeight=jump;end end end);print(                  --[[======================================================]]                 
                                                                                            --[[==========================================================]]                   
                                                                                          --[[==============================================================]]                 
                                                                                          --[[================================================================]]                 
                                                                                          --[[==================================================================]]               
                                                                                          --[[==================================================================]]                   
                                                                                          --[[====================================================================]]               
                    "[Obsidian Stats GUI] Loaded – open the menu to adjust stats.");