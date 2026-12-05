--[[
 .____                  ________ ___.    _____                           __                
 |    |    __ _______   \_____  \\_ |___/ ____\_ __  ______ ____ _____ _/  |_  ___________ 
 |    |   |  |  \__  \   /   |   \| __ \   __\  |  \/  ___// ___\\__  \\   __\/  _ \_  __ \
 |    |___|  |  // __ \_/    |    \ \_\ \  | |  |  /\___ \\  \___ / __ \|  | (  <_> )  | \/
 |_______ \____/(____  /\_______  /___  /__| |____//____  >\___  >____  /__|  \____/|__|   
         \/          \/         \/    \/                \/     \/     \/                   
          \_Welcome to LuaObfuscator.com   (Alpha 0.10.9) ~  Much Love, Ferib 

]]--

local v0=(17455 -(191 + 1100)) + (((2985 + 879 + 364101) -274396) -(16922 + 50678)) + ((30032 + 160920) -110638) ;v0=v0 + ((990 -(282 + 595)) -((1663 -(1523 + 114)) + (417 -(87 + 263)))) + (1219 -(107 + 12 + (1421 -424))) ;local v1=882462 + 320994 ;local v2=1231536 -(68 + 997) ;local v3=19698963 -11675482 ;if (v2>v1) then print("true");end if (((1271 -(226 + 1044)) + v3)>v2) then print("obfuscate the conditions!");end print("Clicking [Strings] will completely hide this string!");do function sieve_of_eratosthenes(v5) local v6=0 -0 ;local v7;while true do if ((117 -(32 + 85))==v6) then v7={};for v10=1 + 0 ,v5 do v7[v10]=1~=v10 ;end v6=2 -1 ;end if (v6==1) then for v12=1 + 1 ,math.floor(math.sqrt(v5)) do if v7[v12] then for v13=v12 * v12 ,v5,v12 do v7[v13]=false;end end end return v7;end end end local v4=sieve_of_eratosthenes(306 + 114 );for v8,v9 in pairs(v4) do if v9 then print("Prime found: "   .. v8 );end end end print("How to obfuscate best?");