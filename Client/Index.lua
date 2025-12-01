

Package.Require("Sh_Funcs.lua")
Package.Require("Config.lua")


Events.SubscribeRemote("LoadMapConfig", function(MAP_CONFIG)
    for k, v in pairs(MAP_CONFIG) do
        _ENV[k] = v
    end
    Package.Require("cl_Main.lua")
end)