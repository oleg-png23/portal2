--[[
    Aperture Science Mechanical Systems
    
    This script handles all moving platforms, conveyor belts, pistons,
    rotating machinery, and other mechanical contraptions found throughout
    the underground facility.
--]]

local MechanicalSystems = {}
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- ===== CONFIGURATION =====
local MECHANICAL_CONFIG = {
    -- Platform movement speeds
    PLATFORM_SPEED = 0.5,          -- Studs per second
    FAST_PLATFORM_SPEED = 2.0,     -- For emergency/express platforms
    
    -- Conveyor belt speeds
    CONVEYOR_SPEED = 10,            -- Studs per second
    INDUSTRIAL_CONVEYOR_SPEED = 25, -- Faster for main facility transport
    
    -- Rotation speeds (degrees per second)
    SLOW_ROTATION_SPEED = 15,       -- For decorative elements
    NORMAL_ROTATION_SPEED = 45,     -- For active machinery
    FAST_ROTATION_SPEED = 180,      -- For emergency/dramatic effects
    
    -- Piston timing
    PISTON_EXTEND_TIME = 2.0,       -- Seconds to fully extend
    PISTON_RETRACT_TIME = 1.5,      -- Seconds to fully retract
    PISTON_PAUSE_TIME = 3.0,        -- Seconds between cycles
    
    -- Steam effects
    STEAM_INTERVAL = 0.5,           -- Seconds between steam bursts
    STEAM_DURATION = 2.0            -- Duration of each steam burst
}

-- ===== MATERIALS AND COLORS =====
local MATERIALS = {
    METAL = Enum.Material.Metal,
    SMOOTH_PLASTIC = Enum.Material.SmoothPlastic,
    CONCRETE = Enum.Material.Concrete,
    NEON = Enum.Material.Neon,
    CORRODED_METAL = Enum.Material.CorrodedMetal
}

local COLORS = {
    PLATFORM_GRAY = Color3.fromRGB(100, 100, 100),
    CONVEYOR_DARK = Color3.fromRGB(60, 60, 60),
    PISTON_ORANGE = Color3.fromRGB(255, 140, 0),
    MACHINERY_YELLOW = Color3.fromRGB(255, 204, 0),
    WARNING_RED = Color3.fromRGB(255, 68, 68),
    STEAM_WHITE = Color3.fromRGB(240, 240, 240)
}

-- ===== HELPER FUNCTIONS =====

function MechanicalSystems.createBasePart(name, size, position, material, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = Vector3.new(size[1], size[2], size[3])
    part.Position = Vector3.new(position[1], position[2], position[3])
    part.Material = material or MATERIALS.METAL
    part.Color = color or COLORS.PLATFORM_GRAY
    part.Anchored = true
    part.CanCollide = true
    return part
end

function MechanicalSystems.createWeld(part1, part2, offset)
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = part1
    weld.Part1 = part2
    if offset then
        part2.CFrame = part1.CFrame * CFrame.new(offset[1], offset[2], offset[3])
    end
    weld.Parent = part1
    return weld
end

-- ===== MOVING PLATFORMS =====

function MechanicalSystems.createMovingPlatform(position, size, waypoints, speed)
    local platform_parts = {}
    speed = speed or MECHANICAL_CONFIG.PLATFORM_SPEED
    
    -- Main platform
    local platform = MechanicalSystems.createBasePart(
        "MovingPlatform",
        size,
        position,
        MATERIALS.METAL,
        COLORS.PLATFORM_GRAY
    )
    platform.Anchored = true
    
    -- Platform safety rails
    local rail_height = 8
    local rail_thickness = 2
    
    -- North rail
    local north_rail = MechanicalSystems.createBasePart(
        "PlatformRail_North",
        {size[1], rail_height, rail_thickness},
        {position[1], position[2] + size[2]/2 + rail_height/2, position[3] + size[3]/2 - rail_thickness/2},
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    
    -- South rail
    local south_rail = MechanicalSystems.createBasePart(
        "PlatformRail_South", 
        {size[1], rail_height, rail_thickness},
        {position[1], position[2] + size[2]/2 + rail_height/2, position[3] - size[3]/2 + rail_thickness/2},
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    
    -- East rail
    local east_rail = MechanicalSystems.createBasePart(
        "PlatformRail_East",
        {rail_thickness, rail_height, size[3]},
        {position[1] + size[1]/2 - rail_thickness/2, position[2] + size[2]/2 + rail_height/2, position[3]},
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    
    -- West rail
    local west_rail = MechanicalSystems.createBasePart(
        "PlatformRail_West",
        {rail_thickness, rail_height, size[3]},
        {position[1] - size[1]/2 + rail_thickness/2, position[2] + size[2]/2 + rail_height/2, position[3]},
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    
    -- Warning lights
    local warning_light = MechanicalSystems.createBasePart(
        "PlatformWarningLight",
        {4, 4, 4},
        {position[1], position[2] + size[2]/2 + rail_height + 2, position[3]},
        MATERIALS.NEON,
        COLORS.WARNING_RED
    )
    
    table.insert(platform_parts, platform)
    table.insert(platform_parts, north_rail)
    table.insert(platform_parts, south_rail)
    table.insert(platform_parts, east_rail)
    table.insert(platform_parts, west_rail)
    table.insert(platform_parts, warning_light)
    
    -- Create movement system
    if waypoints and #waypoints > 1 then
        MechanicalSystems.startPlatformMovement(platform_parts, waypoints, speed)
    end
    
    return platform_parts
end

function MechanicalSystems.startPlatformMovement(platform_parts, waypoints, speed)
    local main_platform = platform_parts[1]
    local current_waypoint = 1
    
    local function moveToNextWaypoint()
        current_waypoint = current_waypoint + 1
        if current_waypoint > #waypoints then
            current_waypoint = 1
        end
        
        local target_position = waypoints[current_waypoint]
        local distance = (Vector3.new(target_position[1], target_position[2], target_position[3]) - main_platform.Position).Magnitude
        local duration = distance / speed
        
        local tween_info = TweenInfo.new(
            duration,
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,
            0,
            false,
            0
        )
        
        -- Move all platform parts together
        for _, part in ipairs(platform_parts) do
            local offset = part.Position - main_platform.Position
            local target = Vector3.new(target_position[1], target_position[2], target_position[3]) + offset
            
            local part_tween = TweenService:Create(
                part,
                tween_info,
                {Position = target}
            )
            part_tween:Play()
        end
        
        -- Schedule next movement
        wait(duration + 1) -- 1 second pause at each waypoint
        moveToNextWaypoint()
    end
    
    -- Start movement in a separate thread
    spawn(moveToNextWaypoint)
end

-- ===== CONVEYOR BELTS =====

function MechanicalSystems.createConveyorBelt(start_position, end_position, width, speed)
    local conveyor_parts = {}
    speed = speed or MECHANICAL_CONFIG.CONVEYOR_SPEED
    
    local direction = Vector3.new(end_position[1] - start_position[1], 0, end_position[3] - start_position[3]).Unit
    local length = Vector3.new(end_position[1] - start_position[1], 0, end_position[3] - start_position[3]).Magnitude
    local center_position = {
        (start_position[1] + end_position[1]) / 2,
        start_position[2],
        (start_position[3] + end_position[3]) / 2
    }
    
    -- Main conveyor surface
    local conveyor = MechanicalSystems.createBasePart(
        "ConveyorBelt",
        {length, 5, width},
        center_position,
        MATERIALS.CORRODED_METAL,
        COLORS.CONVEYOR_DARK
    )
    
    -- Conveyor frame
    local frame = MechanicalSystems.createBasePart(
        "ConveyorFrame",
        {length + 10, 8, width + 10},
        {center_position[1], center_position[2] - 6, center_position[3]},
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    
    -- Conveyor rollers (decorative)
    local roller_count = math.floor(length / 20)
    for i = 1, roller_count do
        local roller_x = start_position[1] + (i - 1) * (length / roller_count) + direction.X * 10
        local roller_z = start_position[3] + (i - 1) * (length / roller_count) + direction.Z * 10
        
        local roller = MechanicalSystems.createBasePart(
            "ConveyorRoller_" .. i,
            {6, 6, width + 5},
            {roller_x, center_position[2] + 3, roller_z},
            MATERIALS.METAL,
            COLORS.PLATFORM_GRAY
        )
        roller.Shape = Enum.PartType.Cylinder
        
        -- Add rotation to roller
        MechanicalSystems.startContinuousRotation(roller, Vector3.new(0, 0, 1), MECHANICAL_CONFIG.NORMAL_ROTATION_SPEED)
        
        table.insert(conveyor_parts, roller)
    end
    
    -- Add conveyor functionality
    conveyor:SetAttribute("ConveyorBelt", true)
    conveyor:SetAttribute("ConveyorSpeed", speed)
    conveyor:SetAttribute("ConveyorDirection", direction.X .. "," .. direction.Z)
    
    table.insert(conveyor_parts, conveyor)
    table.insert(conveyor_parts, frame)
    
    return conveyor_parts
end

-- ===== PISTONS =====

function MechanicalSystems.createPiston(position, direction, max_extension, cycle_time)
    local piston_parts = {}
    direction = direction or Vector3.new(0, 1, 0) -- Default: up
    max_extension = max_extension or 50
    cycle_time = cycle_time or MECHANICAL_CONFIG.PISTON_EXTEND_TIME
    
    -- Piston base
    local piston_base = MechanicalSystems.createBasePart(
        "PistonBase",
        {30, 30, 30},
        position,
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    
    -- Piston cylinder
    local cylinder_size = {15, max_extension, 15}
    local cylinder = MechanicalSystems.createBasePart(
        "PistonCylinder",
        cylinder_size,
        {position[1], position[2] + max_extension/4, position[3]},
        MATERIALS.METAL,
        COLORS.PLATFORM_GRAY
    )
    
    -- Piston head
    local piston_head = MechanicalSystems.createBasePart(
        "PistonHead",
        {25, 8, 25},
        {position[1], position[2] + max_extension/2 + 4, position[3]},
        MATERIALS.METAL,
        COLORS.PISTON_ORANGE
    )
    
    -- Hydraulic lines (decorative)
    for i = 1, 4 do
        local angle = (i - 1) * 90
        local offset_x = math.cos(math.rad(angle)) * 12
        local offset_z = math.sin(math.rad(angle)) * 12
        
        local hydraulic_line = MechanicalSystems.createBasePart(
            "HydraulicLine_" .. i,
            {3, max_extension/2, 3},
            {position[1] + offset_x, position[2] + max_extension/4, position[3] + offset_z},
            MATERIALS.METAL,
            Color3.fromRGB(150, 150, 150)
        )
        hydraulic_line.Shape = Enum.PartType.Cylinder
        
        table.insert(piston_parts, hydraulic_line)
    end
    
    table.insert(piston_parts, piston_base)
    table.insert(piston_parts, cylinder)
    table.insert(piston_parts, piston_head)
    
    -- Start piston animation
    MechanicalSystems.startPistonCycle(piston_head, position[2] + max_extension/2 + 4, max_extension, cycle_time)
    
    return piston_parts
end

function MechanicalSystems.startPistonCycle(piston_head, base_y, extension, cycle_time)
    local extended_y = base_y + extension/2
    local retracted_y = base_y - extension/2
    
    local function pistonCycle()
        while true do
            -- Extend
            local extend_tween = TweenService:Create(
                piston_head,
                TweenInfo.new(cycle_time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {Position = Vector3.new(piston_head.Position.X, extended_y, piston_head.Position.Z)}
            )
            extend_tween:Play()
            extend_tween.Completed:Wait()
            
            wait(MECHANICAL_CONFIG.PISTON_PAUSE_TIME)
            
            -- Retract
            local retract_tween = TweenService:Create(
                piston_head,
                TweenInfo.new(cycle_time * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {Position = Vector3.new(piston_head.Position.X, retracted_y, piston_head.Position.Z)}
            )
            retract_tween:Play()
            retract_tween.Completed:Wait()
            
            wait(MECHANICAL_CONFIG.PISTON_PAUSE_TIME)
        end
    end
    
    spawn(pistonCycle)
end

-- ===== ROTATING MACHINERY =====

function MechanicalSystems.createRotatingMachinery(position, size, rotation_axis, speed)
    local machinery_parts = {}
    rotation_axis = rotation_axis or Vector3.new(0, 1, 0) -- Default: Y-axis
    speed = speed or MECHANICAL_CONFIG.NORMAL_ROTATION_SPEED
    
    -- Main machinery body
    local machinery = MechanicalSystems.createBasePart(
        "RotatingMachinery",
        size,
        position,
        MATERIALS.METAL,
        COLORS.MACHINERY_YELLOW
    )
    machinery.Shape = Enum.PartType.Cylinder
    
    -- Machinery housing
    local housing = MechanicalSystems.createBasePart(
        "MachineryHousing",
        {size[1] + 20, size[2] + 20, size[3] + 20},
        {position[1], position[2] - 10, position[3]},
        MATERIALS.METAL,
        COLORS.PLATFORM_GRAY
    )
    
    -- Gear teeth (decorative)
    local gear_count = 12
    for i = 1, gear_count do
        local angle = (i - 1) * (360 / gear_count)
        local tooth_distance = size[1]/2 + 3
        local tooth_x = position[1] + math.cos(math.rad(angle)) * tooth_distance
        local tooth_z = position[3] + math.sin(math.rad(angle)) * tooth_distance
        
        local tooth = MechanicalSystems.createBasePart(
            "GearTooth_" .. i,
            {4, size[2], 6},
            {tooth_x, position[2], tooth_z},
            MATERIALS.METAL,
            COLORS.PLATFORM_GRAY
        )
        
        -- Weld tooth to main machinery
        MechanicalSystems.createWeld(machinery, tooth, {tooth_x - position[1], 0, tooth_z - position[3]})
        
        table.insert(machinery_parts, tooth)
    end
    
    table.insert(machinery_parts, machinery)
    table.insert(machinery_parts, housing)
    
    -- Start rotation
    MechanicalSystems.startContinuousRotation(machinery, rotation_axis, speed)
    
    return machinery_parts
end

function MechanicalSystems.startContinuousRotation(part, axis, speed)
    local angular_velocity = Instance.new("AngularVelocity")
    angular_velocity.AngularVelocity = axis * math.rad(speed)
    angular_velocity.MaxTorque = math.huge
    angular_velocity.Parent = part
    
    local attachment = Instance.new("Attachment")
    attachment.Parent = part
    angular_velocity.Attachment0 = attachment
    
    part.AssemblyAngularVelocity = axis * math.rad(speed)
end

-- ===== STEAM SYSTEMS =====

function MechanicalSystems.createSteamPipe(position, length, direction)
    local steam_parts = {}
    direction = direction or Vector3.new(1, 0, 0) -- Default: X-axis
    
    -- Main pipe
    local pipe = MechanicalSystems.createBasePart(
        "SteamPipe",
        {length, 8, 8},
        position,
        MATERIALS.CORRODED_METAL,
        Color3.fromRGB(120, 120, 120)
    )
    pipe.Shape = Enum.PartType.Cylinder
    
    -- Pipe joints
    local joint_count = math.floor(length / 30)
    for i = 1, joint_count do
        local joint_pos = {
            position[1] + (i - 1) * (length / joint_count) * direction.X,
            position[2],
            position[3] + (i - 1) * (length / joint_count) * direction.Z
        }
        
        local joint = MechanicalSystems.createBasePart(
            "PipeJoint_" .. i,
            {12, 12, 12},
            joint_pos,
            MATERIALS.METAL,
            COLORS.MACHINERY_YELLOW
        )
        joint.Shape = Enum.PartType.Ball
        
        table.insert(steam_parts, joint)
    end
    
    -- Steam vents
    local vent_count = math.floor(length / 50)
    for i = 1, vent_count do
        local vent_pos = {
            position[1] + (i - 0.5) * (length / vent_count) * direction.X,
            position[2] + 6,
            position[3] + (i - 0.5) * (length / vent_count) * direction.Z
        }
        
        local vent = MechanicalSystems.createBasePart(
            "SteamVent_" .. i,
            {6, 4, 6},
            vent_pos,
            MATERIALS.METAL,
            COLORS.WARNING_RED
        )
        
        -- Add steam particle effect
        MechanicalSystems.addSteamEffect(vent)
        
        table.insert(steam_parts, vent)
    end
    
    table.insert(steam_parts, pipe)
    
    return steam_parts
end

function MechanicalSystems.addSteamEffect(vent_part)
    local steam_attachment = Instance.new("Attachment")
    steam_attachment.Name = "SteamAttachment"
    steam_attachment.Parent = vent_part
    
    local steam_emitter = Instance.new("ParticleEmitter")
    steam_emitter.Parent = steam_attachment
    
    -- Steam particle configuration
    steam_emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
    steam_emitter.Color = ColorSequence.new(COLORS.STEAM_WHITE)
    steam_emitter.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 3),
        NumberSequenceKeypoint.new(1, 5)
    }
    steam_emitter.Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.8, 0.7),
        NumberSequenceKeypoint.new(1, 1)
    }
    steam_emitter.Lifetime = NumberRange.new(2, 4)
    steam_emitter.Rate = 20
    steam_emitter.SpreadAngle = Vector2.new(15, 15)
    steam_emitter.Speed = NumberRange.new(5, 15)
    steam_emitter.VelocityInheritance = 0
    
    -- Intermittent steam bursts
    local function steamCycle()
        while true do
            steam_emitter.Enabled = true
            wait(MECHANICAL_CONFIG.STEAM_DURATION)
            steam_emitter.Enabled = false
            wait(MECHANICAL_CONFIG.STEAM_INTERVAL)
        end
    end
    
    spawn(steamCycle)
end

-- ===== FACILITY INTEGRATION =====

function MechanicalSystems.createFacilityMechanics(level_name, level_position)
    local mechanics_model = Instance.new("Model")
    mechanics_model.Name = "MechanicalSystems_" .. level_name
    mechanics_model.Parent = workspace
    
    print("🔧 Installing mechanical systems for: " .. level_name)
    
    if level_name:find("Industrial") then
        -- Industrial level mechanics
        
        -- Main conveyor network
        local conveyor_parts = MechanicalSystems.createConveyorBelt(
            {level_position[1] - 300, level_position[2] - 30, level_position[3]},
            {level_position[1] + 300, level_position[2] - 30, level_position[3]},
            80,
            MECHANICAL_CONFIG.INDUSTRIAL_CONVEYOR_SPEED
        )
        for _, part in ipairs(conveyor_parts) do
            part.Parent = mechanics_model
        end
        
        -- Steam pipe network
        local steam_pipes = MechanicalSystems.createSteamPipe(
            {level_position[1], level_position[2] + 40, level_position[3] - 200},
            400,
            Vector3.new(0, 0, 1)
        )
        for _, part in ipairs(steam_pipes) do
            part.Parent = mechanics_model
        end
        
        -- Heavy machinery
        local machinery = MechanicalSystems.createRotatingMachinery(
            {level_position[1] + 150, level_position[2], level_position[3] + 100},
            {40, 60, 40},
            Vector3.new(0, 1, 0),
            MECHANICAL_CONFIG.SLOW_ROTATION_SPEED
        )
        for _, part in ipairs(machinery) do
            part.Parent = mechanics_model
        end
        
    elseif level_name:find("Testing") then
        -- Testing level mechanics
        
        -- Moving test platforms
        local platform_waypoints = {
            {level_position[1] - 100, level_position[2] + 20, level_position[3]},
            {level_position[1] + 100, level_position[2] + 20, level_position[3]},
            {level_position[1] + 100, level_position[2] + 60, level_position[3]},
            {level_position[1] - 100, level_position[2] + 60, level_position[3]}
        }
        
        local test_platform = MechanicalSystems.createMovingPlatform(
            platform_waypoints[1],
            {60, 8, 60},
            platform_waypoints,
            MECHANICAL_CONFIG.PLATFORM_SPEED
        )
        for _, part in ipairs(test_platform) do
            part.Parent = mechanics_model
        end
        
    elseif level_name:find("GLaDOS") then
        -- GLaDOS chamber mechanics
        
        -- Dramatic rotating machinery
        local glados_machinery = MechanicalSystems.createRotatingMachinery(
            {level_position[1], level_position[2] + 100, level_position[3]},
            {80, 20, 80},
            Vector3.new(0, 1, 0),
            MECHANICAL_CONFIG.FAST_ROTATION_SPEED
        )
        for _, part in ipairs(glados_machinery) do
            part.Parent = mechanics_model
        end
        
        -- Suspension pistons
        for i = 1, 4 do
            local angle = (i - 1) * 90
            local piston_x = level_position[1] + math.cos(math.rad(angle)) * 80
            local piston_z = level_position[3] + math.sin(math.rad(angle)) * 80
            
            local piston = MechanicalSystems.createPiston(
                {piston_x, level_position[2] - 50, piston_z},
                Vector3.new(0, 1, 0),
                40,
                3.0
            )
            for _, part in ipairs(piston) do
                part.Parent = mechanics_model
            end
        end
    end
    
    print("✅ Mechanical systems installed for: " .. level_name)
    return mechanics_model
end

return MechanicalSystems