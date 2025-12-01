

local ROUNDS_SPAWNS = {}
for i, v in ipairs(VEHICLES_SPAWNS) do
    ROUNDS_SPAWNS[v.spawn_id] = {v.location, v.rotation}
end

INIT_ROUNDS({
    ROUND_TYPE = "BASIC",

    ROUND_START_CONDITION = {"PLAYERS_NB", 1},

    ROUND_END_CONDITION = {"REMAINING_PLAYERS", 0},

    SPAWN_POSSESS = {"CHARACTER", {}},

    SPAWNING = {"SPAWNS", ROUNDS_SPAWNS},

    WAITING_ACTION = {"SPECTATE_REMAINING_PLAYERS"},

    PLAYER_OUT_CONDITION = {"CODE"},

    PLAYER_OUT_ACTION = {"WAITING"},

    ROUNDS_DEBUG = VRDEV_IsModeEnabled("VRDEV_ROUNDS_DEBUG"),

    ROUNDS_INTERVAL_ms = 10000,
    MAX_PLAYERS = MAX_PLAYERS,
})



local Checkpoints = {}
local Playing_Players = {}
local Players_Finished = {}
local EndRoundTimer



for k, v in pairs(RACE_CHECKPOINTS) do
    local trigger = Trigger(v.location, Rotator(), Vector(v.radius), TriggerType.Sphere, VRDEV_IsModeEnabled("VRDEV_DRAW_TRIGGERS"), Color(1, 0, 0), {"VehicleWheeled"})
    trigger:SetValue("CheckpointID", v.ch_id, true)

    Checkpoints[v.ch_id] = {
        trigger = trigger,
    }
end


function CreateARaceEnd(from_tbl, in_tbl)
    local root = StaticMesh(
        from_tbl.location,
        from_tbl.rotation,
        "nanos-world::SM_None",
        CollisionType.NoCollision
    )

    local left_cube = StaticMesh(
        Vector(),
        Rotator(),
        "nanos-world::SM_Cube"
    )
    left_cube:AttachTo(root, AttachmentRule.SnapToTarget, "", 0)
    left_cube:SetRelativeLocation(Vector(from_tbl.radius * -1 - 50, 0, from_tbl.radius / 2))
    left_cube:SetScale(Vector(1, 1, from_tbl.radius / 100))

    local right_cube = StaticMesh(
        Vector(),
        Rotator(),
        "nanos-world::SM_Cube"
    )
    right_cube:AttachTo(root, AttachmentRule.SnapToTarget, "", 0)
    right_cube:SetRelativeLocation(Vector(from_tbl.radius + 50, 0, from_tbl.radius / 2))
    right_cube:SetScale(Vector(1, 1, from_tbl.radius / 100))

    local top_cube = StaticMesh(
        Vector(),
        Rotator(),
        "nanos-world::SM_Cube"
    )
    top_cube:AttachTo(root, AttachmentRule.SnapToTarget, "", 0)
    top_cube:SetRelativeLocation(Vector(0, 0, from_tbl.radius + 50))
    top_cube:SetScale(Vector(from_tbl.radius / 50 + 2, 1, 1))

    local trigger = Trigger(Vector(), Rotator(), Vector(from_tbl.radius, 300, from_tbl.radius / 2 + 25), TriggerType.Box, VRDEV_IsModeEnabled("VRDEV_DRAW_TRIGGERS"), Color(1, 0, 0), {"VehicleWheeled"})
    trigger:AttachTo(root, AttachmentRule.SnapToTarget, "", 0)
    trigger:SetRelativeLocation(Vector(0, 0, from_tbl.radius / 2))
    if in_tbl == "Race_End_Ents" then
        trigger:SetValue("RaceEndTrigger", true, true)
    elseif in_tbl == "Race_Start_Ents" then
        trigger:SetValue("RaceStartTrigger", true, true)
    end

    _ENV[in_tbl] = {
        root = root,
        left_cube = left_cube,
        right_cube = right_cube,
        top_cube = top_cube,
        trigger = trigger,
    }
end
CreateARaceEnd(RACE_START, "Race_Start_Ents")
CreateARaceEnd(RACE_END, "Race_End_Ents")

Events.Subscribe("RoundPlayerJoined", function(ply)
    Events.CallRemote("LoadMapConfig", ply, MAP_CONFIG_TO_SEND)
    Chat.BroadcastMessage(ply:GetAccountName() .. " Joined")
end)

Events.Subscribe("RoundPlayerSpawned", function(ply)
    local char = ply:GetControlledCharacter()
    local char_loc = char:GetLocation()
    local char_rot = char:GetRotation()

    local veh = NanosWorldVehicles[Racing_Vehicle](char_loc, char_rot)
    char:EnterVehicle(veh, 0)
    veh:SetValue("VRDriver", ply:GetID(), false)
    veh:SetValue("SpawnPoint", {char_loc, char_rot}, false)

    table.insert(Playing_Players, {
        ply = ply,
        at_checkpoint = -1,
    })
    ply:SetValue("AtCheckpoint", -1, true)
end)

function DestroyPlayerVehicle(ply)
    for k, v in pairs(VehicleWheeled.GetPairs()) do
        local driver_id = v:GetValue("VRDriver")
        if driver_id then
            if ply:GetID() == driver_id then
                v:Destroy()
                break
            end
        end
    end
end

Player.Subscribe("Destroy", function(ply)
    for k, v in pairs(Playing_Players) do
        if v == ply then
            table.remove(Playing_Players, k)
            break
        end
    end
    DestroyPlayerVehicle(ply)

    Chat.BroadcastMessage(ply:GetAccountName() .. " Left")
end)

VehicleWheeled.Subscribe("CharacterAttemptLeave", function(veh, char)
    return false
end)

Trigger.Subscribe("BeginOverlap", function(trigger, ent)
    --print("Trigger", "BeginOverlap", trigger, ent)
    if ROUND_RUNNING then
        local char = ent:GetPassenger(0)
        if char then
            local ply = char:GetPlayer()
            local out
            for k, v in pairs(Playing_Players) do
                if v.ply == ply then
                    --print("Found Ply")
                    if not trigger:GetValue("RaceEndTrigger") then
                        --print(trigger:GetValue("CheckpointID"), v.at_checkpoint)
                        if ((v.at_checkpoint == -1 and trigger:GetValue("RaceStartTrigger")) or (trigger:GetValue("CheckpointID") and v.at_checkpoint == trigger:GetValue("CheckpointID") - 1)) then
                            Playing_Players[k].at_checkpoint = Playing_Players[k].at_checkpoint + 1
                            ply:SetValue("AtCheckpoint", Playing_Players[k].at_checkpoint, true)

                            if VRDEV_IsModeEnabled("VRDEV_DEBUG_CHECKPOINTS") then
                                print(ply:GetName(), "AtCheckpoint Update", Playing_Players[k].at_checkpoint)
                            end
                        end
                    elseif v.at_checkpoint == table_count(Checkpoints) then
                        table.remove(Playing_Players, k)
                        table.insert(Players_Finished, ply)
                        if table_count(Players_Finished) == 1 then
                            EndRoundTimer = Timer.SetTimeout(function()
                                RoundEnd()
                            end, Race_End_After_First_Finish)
                        end
                        ply:SetValue("PlayerFinished", table_count(Players_Finished), true)
                        out = true

                        if VRDEV_IsModeEnabled("VRDEV_DEBUG_CHECKPOINTS") then
                            print(ply:GetName(), "Finished Race at position", ply:GetValue("PlayerFinished"))
                        end
                    end
                    break
                end
            end

            if out then
                --print("Out")
                RoundsPlayerOut(ply)
            end
        end
    end
end)

Events.Subscribe("RoundEnding", function()
    if EndRoundTimer then
        Timer.ClearTimeout(EndRoundTimer)
        EndRoundTimer = nil
    end

    for k, v in pairs(Player.GetPairs()) do
        v:SetValue("AtCheckpoint", nil, true)
        v:SetValue("PlayerFinished", nil, true)
        DestroyPlayerVehicle(v)
    end

    if (Players_Finished[1] and Players_Finished[1]:IsValid()) then
        Chat.BroadcastMessage(Players_Finished[1]:GetAccountName() .. " won")
    end

    Playing_Players = {}
    Players_Finished = {}
end)

Events.Subscribe("RoundStart", function()
    Events.BroadcastRemote("RaceStarting")
end)

Events.Subscribe("RoundPlayerOut", function(ply)
    --print("RoundPlayerOut")
    DestroyPlayerVehicle(ply)
end)

Events.SubscribeRemote("VR_RespawnCar", function(ply)
    local char = ply:GetControlledCharacter()
    if char then
        local veh = char:GetVehicle()
        if veh then
            local at_checkpoint = ply:GetValue("AtCheckpoint")
            if at_checkpoint then
                if at_checkpoint == -1 or at_checkpoint == 0 then
                    local spawn_point = veh:GetValue("SpawnPoint")
                    veh:SetLocation(spawn_point[1])
                    veh:SetRotation(spawn_point[2])
                elseif Checkpoints[at_checkpoint] then
                    local loc = Checkpoints[at_checkpoint].trigger:GetLocation()
                    veh:SetLocation(loc + Vector(0, 0, 50))
                end
                --veh:RecreatePhysics()
                veh:AddImpulse(veh:GetVelocity() * -1, true)
            end
        end
    end
end)