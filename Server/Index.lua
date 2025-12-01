

MAP_CONFIG_LOADED = false
MAP_CONFIG_TO_SEND = {}
MAX_PLAYERS = 0

Package.Require("Sh_Funcs.lua")
Package.Require("Config.lua")


if VRDEV_CONFIG.ENABLED then
    print("VRacing : DEV MODE ENABLED")
end

local Config_Data = {
    "VEHICLES_SPAWNS", "RACE_START", "RACE_END", "RACE_CHECKPOINTS"
}

Events.Subscribe("VRACING_MAP_CONFIG", function(...)
    if not MAP_CONFIG_LOADED then
        local args = table.pack(...)
        for i = 1, args.n do
            local v = args[i]
            MAP_CONFIG_TO_SEND[Config_Data[i]] = v
            _ENV[Config_Data[i]] = v
        end

        MAP_CONFIG_LOADED = true

        MAX_PLAYERS = table_count(VEHICLES_SPAWNS)

        LoadServerFiles()

        print("VRacing : Map Config Loaded")
    end
end)

function LoadServerFiles()
    Package.Require("Main.lua")

    Events.Call("VRACING_GAMEMODE_LOADED")
end


local map_path = Server.GetMapAsset()
if map_path then
    --print(map_path)

    local splited_map_path = split_str(map_path, ":")
    if (splited_map_path[1] and splited_map_path[2]) then
        local map_path_in_maps = "Server/Maps/" .. splited_map_path[1] .. ";" .. splited_map_path[2] .. ".lua"
        local map_files = Package.GetFiles("Server/Maps", ".lua")
        for i, v in ipairs(map_files) do
            if v == map_path_in_maps then
                Package.Require(v)
                break
            end
        end
    end
end