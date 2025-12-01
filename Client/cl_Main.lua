

local One_Time_Updates_Data = {}
local Time_Since_Start
local Remaining_Time
local Checkpoints_Cylinders = {}
local Finished_Players = {}

Input.Register("Racing Respawn", "R")

local One_Time_Updates_Canvas = Canvas(
    true,
    Color.TRANSPARENT,
    -1,
    true
)
One_Time_Updates_Canvas:Subscribe("Update", function(self, width, height)
    if One_Time_Updates_Data.Position then
        self:DrawText(tostring(One_Time_Updates_Data.Position) .. " / " .. table_count(Player.GetPairs()), Vector2D(Viewport.GetViewportSize().X * 0.95, 75), FontType.OpenSans, 35, Color.GREEN, 0, true, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    end
    if One_Time_Updates_Data.StartingNumber then
        self:DrawText(tostring(One_Time_Updates_Data.StartingNumber), Vector2D(Viewport.GetViewportSize().X * 0.5, Viewport.GetViewportSize().Y * 0.5), FontType.OpenSans, 200, Color.RED, 0, true, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    end
    local respawn_keys = Input.GetMappedKeys("Racing Respawn")
    if respawn_keys then
        self:DrawText("Press " .. tostring(respawn_keys[1] or "?") .. " to respawn", Vector2D(5, Viewport.GetViewportSize().Y * 0.35), FontType.OpenSans, 13, Color.WHITE, 0, false, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    end
end)

local Tick_Canvas = Canvas(
    true,
    Color.TRANSPARENT,
    0,
    true
)
Tick_Canvas:Subscribe("Update", function(self, width, height)
    local ply = Client.GetLocalPlayer()
    if ply then
        local char = ply:GetControlledCharacter()
        if char then
            local at_checkpoint = ply:GetValue("AtCheckpoint")
            if at_checkpoint then
                for i = 1, 3 do
                    local next_ch_loc = GetNextCheckPointLocation(at_checkpoint + (i - 1))
                    if next_ch_loc then
                        local project = Viewport.ProjectWorldToScreen(next_ch_loc)
                        if (project and project ~= Vector2D(-1, -1)) then
                            self:DrawText(tostring(at_checkpoint + i), project, FontType.OpenSans, 25, Color.WHITE, 0, true, true, Color.TRANSPARENT, Vector2D(), true, Color.BLACK)
                        end
                    end
                end
            end
        end
    end

    if Time_Since_Start then
        self:DrawText(tostring(math.floor(Time_Since_Start)) .. "s", Vector2D(10, Viewport.GetViewportSize().Y * 0.3), FontType.OpenSans, 16, Color.WHITE, 0, false, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    end

    if Remaining_Time then
        self:DrawText(tostring(math.floor(Remaining_Time)) .. "s remaining", Vector2D(Viewport.GetViewportSize().X * 0.5, 60), FontType.OpenSans, 20, Color.RED, 0, true, true, Color.TRANSPARENT, Vector2D(), false, Color.TRANSPARENT)
    end
end)



for k, v in pairs(RACE_CHECKPOINTS) do
    local cylinder = StaticMesh(
        v.location,
        v.rotation,
        "nanos-world::SM_Cylinder",
        CollisionType.NoCollision
    )
    local cylinder_scale = v.radius / 50
    cylinder:SetScale(Vector(cylinder_scale, cylinder_scale, cylinder_scale))
    cylinder:SetMaterial("nanos-world::M_NanosTranslucent", -1)
    cylinder:SetMaterialScalarParameter("Opacity", Checkpoints_Opacity)
    cylinder:SetMaterialColorParameter("Tint", Checkpoints_Color)

    Checkpoints_Cylinders[v.ch_id] = cylinder
end


function GetNextCheckPointLocation(at_checkpoint)
    local to_loc
    if Checkpoints_Cylinders[at_checkpoint + 1] then
        to_loc = Checkpoints_Cylinders[at_checkpoint + 1]:GetLocation()
    elseif at_checkpoint == -1 then
        for k2, v2 in pairs(Trigger.GetPairs()) do
            if v2:GetValue("RaceStartTrigger") then
                to_loc = v2:GetLocation()
                break
            end
        end
    elseif at_checkpoint == table_count(RACE_CHECKPOINTS) then
        for k2, v2 in pairs(Trigger.GetPairs()) do
            if v2:GetValue("RaceEndTrigger") then
                to_loc = v2:GetLocation()
                break
            end
        end
    end

    return to_loc
end

function FindNextPositionDriver(players_positions)
    local nearest_ply
    local nearest_sq
    local highest_ch

    for k, v in pairs(VehicleWheeled.GetPairs()) do
        local char = v:GetPassenger(0)
        if char then
            local ply = char:GetPlayer()
            if ply then
                local found
                for k2, v2 in pairs(players_positions) do
                    if v2 == ply then
                        found = true
                        break
                    end
                end
                if not found then
                    local at_checkpoint = ply:GetValue("AtCheckpoint")
                    if at_checkpoint then
                        local to_loc = GetNextCheckPointLocation(at_checkpoint)
                        if to_loc then
                            local dist_sq = v:GetLocation():DistanceSquared(to_loc)
                            if ((not nearest_sq or dist_sq < nearest_sq) and highest_ch == at_checkpoint) then
                                nearest_sq = dist_sq
                                nearest_ply = ply
                            elseif (not highest_ch or highest_ch < at_checkpoint) then
                                highest_ch = at_checkpoint
                                nearest_sq = dist_sq
                                nearest_ply = ply
                            end
                        end
                    end
                end
            end
        end
    end

    return nearest_ply
end

function UpdateUIRacePosition()
    local finished_at = Client.GetLocalPlayer():GetValue("PlayerFinished")
    if finished_at then
        One_Time_Updates_Data.Position = finished_at
    else
        local players_positions = {}
        for i, v in ipairs(Finished_Players) do
            if v ~= Client.GetLocalPlayer() then
                players_positions[i] = v
            end
        end

        local highest_already_finished = table_count(Finished_Players)

        local insert_index = highest_already_finished
        for i = table_count(players_positions), table_count(Player.GetPairs()) do
            local ply = FindNextPositionDriver(players_positions)
            if ply then
                if ply == Client.GetLocalPlayer() then
                    One_Time_Updates_Data.Position = table_count(players_positions) + 1
                else
                    insert_index = insert_index + 1
                    players_positions[insert_index] = ply
                end
            else
                -- Player not found so he joined during the game at this point i guess ?
            end
        end
    end

    One_Time_Updates_Canvas:Repaint()
end

Player.Subscribe("ValueChange", function(ply, key, value)
    if key == "AtCheckpoint" then
        if value then
            if ply == Client.GetLocalPlayer() then
                if value > -1 then
                    local Checkpoint_Sound = Sound(
                        Vector(),
                        "package://" .. Package.GetName() .. "/Client/Sounds/checkpoint.ogg",
                        true,
                        true,
                        SoundType.SFX,
                        Checkpoints_Volume,
                        1
                    )
                end

                if value > 0 then
                    if Checkpoints_Cylinders[value] then
                        Checkpoints_Cylinders[value]:SetVisibility(false)
                    end
                end
            end
            UpdateUIRacePosition()
        end
    elseif key == "PlayerFinished" then
        if value then
            table.insert(Finished_Players, ply)
            if ply == Client.GetLocalPlayer() then
                local Finished_Sound = Sound(
                    Vector(),
                    "package://" .. Package.GetName() .. "/Client/Sounds/race_end.ogg",
                    true,
                    true,
                    SoundType.SFX,
                    Race_End_Volume,
                    1
                )
                One_Time_Updates_Data.Position = value
                One_Time_Updates_Canvas:Repaint()
            else
                UpdateUIRacePosition()
            end
            if table_count(Finished_Players) == 1 then
                Remaining_Time = Race_End_After_First_Finish / 1000
            end
        end
    end
end)

function RaceStartingSound(pitch)
    local StartingSound = Sound(
        Vector(),
        "package://" .. Package.GetName() .. "/Client/Sounds/race_start.ogg",
        true,
        true,
        SoundType.SFX,
        Race_Start_Volume,
        pitch
    )
end

Events.SubscribeRemote("RaceStarting", function()
    for k, v in pairs(Checkpoints_Cylinders) do
        v:SetVisibility(true)
    end
    Finished_Players = {}
    Remaining_Time = nil

    Input.SetInputEnabled(false)
    RaceStartingSound(1)
    One_Time_Updates_Data.StartingNumber = 3
    One_Time_Updates_Canvas:Repaint()

    Timer.SetTimeout(function()
        RaceStartingSound(1)
        One_Time_Updates_Data.StartingNumber = 2
        One_Time_Updates_Canvas:Repaint()
        Timer.SetTimeout(function()
            RaceStartingSound(1)
            One_Time_Updates_Data.StartingNumber = 1
            One_Time_Updates_Canvas:Repaint()
            Timer.SetTimeout(function()
                RaceStartingSound(1.2)
                One_Time_Updates_Data.StartingNumber = nil
                One_Time_Updates_Canvas:Repaint()
                Input.SetInputEnabled(true)
                Time_Since_Start = 0
            end, 1000)
        end, 1000)
    end, 1000)
end)

Client.Subscribe("Tick", function(ds)
    if Time_Since_Start then
        Time_Since_Start = Time_Since_Start + ds
    end
    if Remaining_Time then
        Remaining_Time = Remaining_Time - ds
    end
end)

Input.Bind("Racing Respawn", InputEvent.Pressed, function()
    local char = Client.GetLocalPlayer():GetControlledCharacter()
    if char then
        Events.CallRemote("VR_RespawnCar")
    end
end)