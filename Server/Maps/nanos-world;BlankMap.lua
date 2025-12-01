

VEHICLES_SPAWNS = {}
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 2,
    location = Vector(-22020.000, -23470.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 3,
    location = Vector(-22510.000, -24070.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 4,
    location = Vector(-22710.000, -23470.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 5,
    location = Vector(-23260.000, -24040.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 6,
    location = Vector(-23410.000, -23470.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 7,
    location = Vector(-23960.000, -24020.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 8,
    location = Vector(-24180.000, -23480.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(VEHICLES_SPAWNS, {
    spawn_id = 1,
    location = Vector(-21850.000, -24080.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})



RACE_START = {
    location = Vector(-20820.000, -23820.000, 0.000),
    rotation = Rotator(0.000000, 89.999771, 0.000000),
    radius = 500,
}


RACE_END = {
    location = Vector(20690.000, 19060.000, 0.000),
    rotation = Rotator(0.000000, 125.999664, 0.000000),
    radius = 500,
}


RACE_CHECKPOINTS = {}
table.insert(RACE_CHECKPOINTS, {
    ch_id = 8,
    radius = 500,
    location = Vector(-6780.000, 5300.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 1,
    radius = 500,
    location = Vector(-16810.000, -23710.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 9,
    radius = 500,
    location = Vector(-16820.000, 13590.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 2,
    radius = 500,
    location = Vector(-11130.000, -21820.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 10,
    radius = 500,
    location = Vector(-20470.000, 18030.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 3,
    radius = 500,
    location = Vector(-3000.000, -21170.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 11,
    radius = 500,
    location = Vector(-20480.000, 21810.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 4,
    radius = 500,
    location = Vector(5990.000, -19980.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 12,
    radius = 500,
    location = Vector(-16320.000, 22580.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 5,
    radius = 500,
    location = Vector(18200.000, -13320.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 13,
    radius = 500,
    location = Vector(-9520.000, 18130.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 6,
    radius = 500,
    location = Vector(14620.000, -4980.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 14,
    radius = 500,
    location = Vector(1210.000, 12300.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 7,
    radius = 500,
    location = Vector(3740.000, -1190.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})
table.insert(RACE_CHECKPOINTS, {
    ch_id = 15,
    radius = 500,
    location = Vector(11890.000, 14270.000, 0.000),
    rotation = Rotator(0.000000, 0.000000, 0.000000)
})






Events.Call("VRACING_MAP_CONFIG", VEHICLES_SPAWNS, RACE_START, RACE_END, RACE_CHECKPOINTS)