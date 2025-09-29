--[[
    Aperture Science Test Chamber Builder
    
    This script creates detailed, interactive test chambers with:
    - Portal-compatible surfaces (white panels)
    - Weighted cubes and pressure switches
    - Laser systems and redirectors
    - Faith plates and moving platforms
    - Deadly hazards (acid, turrets, crushing walls)
    - GLaDOS observation windows and speakers
--]]

local TestChamberBuilder = {}

-- ===== CHAMBER CONFIGURATION =====
local CHAMBER_CONFIG = {
    WALL_THICKNESS = 10,
    PANEL_SIZE = 20,        -- Size of individual white panels
    CEILING_HEIGHT = 100,   -- Standard chamber height
    
    -- Portal surface requirements
    PORTAL_SURFACE_MATERIAL = Enum.Material.SmoothPlastic,
    PORTAL_SURFACE_COLOR = Color3.fromRGB(245, 245, 245), -- Clean white
    
    -- Interactive element sizes
    CUBE_SIZE = 20,
    BUTTON_SIZE = {30, 5, 30},
    LASER_EMITTER_SIZE = {15, 15, 30},
    FAITH_PLATE_SIZE = {40, 8, 40}
}

-- ===== MATERIALS AND COLORS =====
local MATERIALS = {
    PORTAL_SURFACE = Enum.Material.SmoothPlastic,
    METAL_FRAMEWORK = Enum.Material.Metal,
    HAZARD_MATERIAL = Enum.Material.Neon,
    GLASS = Enum.Material.Glass,
    CONCRETE = Enum.Material.Concrete
}

local COLORS = {
    WHITE_PANEL = Color3.fromRGB(245, 245, 245),
    DARK_FRAMEWORK = Color3.fromRGB(45, 45, 45),
    ORANGE_PORTAL = Color3.fromRGB(255, 140, 0),
    BLUE_PORTAL = Color3.fromRGB(0, 102, 255),
    LASER_RED = Color3.fromRGB(255, 0, 0),
    BUTTON_GREEN = Color3.fromRGB(0, 255, 102),
    HAZARD_YELLOW = Color3.fromRGB(255, 204, 0),
    ACID_GREEN = Color3.fromRGB(0, 255, 0)
}

-- ===== CHAMBER TEMPLATES =====
local CHAMBER_TEMPLATES = {
    -- Basic chambers (01-05)
    basic_portal_intro = {
        size = {200, 100, 300},
        elements = {
            {type = "entrance_door", position = {-90, 0, 0}},
            {type = "exit_door", position = {90, 0, 0}},
            {type = "portal_surface", position = {-50, 30, -140}, size = {40, 60, 10}},
            {type = "portal_surface", position = {50, 30, 140}, size = {40, 60, 10}},
            {type = "observation_window", position = {0, 40, -140}}
        }
    },
    
    cube_and_button = {
        size = {250, 100, 200},
        elements = {
            {type = "entrance_door", position = {-120, 0, 0}},
            {type = "exit_door", position = {120, 0, 0}},
            {type = "cube_dispenser", position = {-100, 50, -80}},
            {type = "weighted_button", position = {0, -45, 0}},
            {type = "exit_barrier", position = {100, 0, 0}},
            {type = "portal_surface", position = {-60, 30, -90}, size = {40, 60, 10}},
            {type = "portal_surface", position = {60, 30, 90}, size = {40, 60, 10}}
        }
    },
    
    -- Advanced chambers (16-35)
    laser_redirection = {
        size = {400, 120, 300},
        elements = {
            {type = "entrance_door", position = {-190, 0, 0}},
            {type = "laser_emitter", position = {-150, 30, -120}},
            {type = "laser_receiver", position = {150, 30, 120}},
            {type = "laser_cube", position = {-50, 10, 0}},
            {type = "portal_surface", position = {-100, 30, -140}, size = {60, 80, 10}},
            {type = "portal_surface", position = {100, 30, 140}, size = {60, 80, 10}},
            {type = "exit_door", position = {190, 0, 0}}
        }
    },
    
    faith_plate_sequence = {
        size = {300, 150, 400},
        elements = {
            {type = "entrance_door", position = {-140, -50, 0}},
            {type = "faith_plate", position = {-100, -70, 0}},
            {type = "platform", position = {0, 20, 0}, size = {60, 10, 60}},
            {type = "faith_plate", position = {100, 20, 0}},
            {type = "exit_platform", position = {120, 50, 150}, size = {80, 10, 80}},
            {type = "portal_surface", position = {-140, 0, -180}, size = {80, 100, 10}},
            {type = "portal_surface", position = {140, 75, 180}, size = {80, 100, 10}}
        }
    },
    
    -- Master chambers (36-50)
    the_gauntlet = {
        size = {600, 200, 500},
        elements = {
            {type = "entrance_door", position = {-290, -75, 0}},
            {type = "timer_display", position = {0, 90, -240}},
            {type = "cube_dispenser", position = {-250, 0, -200}},
            {type = "laser_grid", position = {-150, 0, 0}},
            {type = "faith_plate", position = {-50, -75, 100}},
            {type = "platform", position = {100, 50, 200}, size = {80, 10, 80}},
            {type = "turret_sequence", position = {200, -50, 0}},
            {type = "final_button", position = {250, -75, 200}},
            {type = "exit_door", position = {290, -75, 250}}
        }
    }
}

-- ===== HELPER FUNCTIONS =====

function TestChamberBuilder.createBasePart(name, size, position, material, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = Vector3.new(size[1], size[2], size[3])
    part.Position = Vector3.new(position[1], position[2], position[3])
    part.Material = material or MATERIALS.PORTAL_SURFACE
    part.Color = color or COLORS.WHITE_PANEL
    part.Anchored = true
    part.CanCollide = true
    return part
end

function TestChamberBuilder.createChamberWalls(chamber_config, center_position)
    local walls = {}
    local size = chamber_config.size
    local center_x, center_y, center_z = center_position[1], center_position[2], center_position[3]
    
    -- Floor
    local floor = TestChamberBuilder.createBasePart(
        "ChamberFloor",
        {size[1], CHAMBER_CONFIG.WALL_THICKNESS, size[3]},
        {center_x, center_y - size[2]/2, center_z},
        MATERIALS.METAL_FRAMEWORK,
        COLORS.DARK_FRAMEWORK
    )
    table.insert(walls, floor)
    
    -- Ceiling
    local ceiling = TestChamberBuilder.createBasePart(
        "ChamberCeiling",
        {size[1], CHAMBER_CONFIG.WALL_THICKNESS, size[3]},
        {center_x, center_y + size[2]/2, center_z},
        MATERIALS.PORTAL_SURFACE,
        COLORS.WHITE_PANEL
    )
    table.insert(walls, ceiling)
    
    -- Create paneled walls
    walls = TestChamberBuilder.addWallPanels(walls, chamber_config, center_position)
    
    return walls
end

function TestChamberBuilder.addWallPanels(walls, chamber_config, center_position)
    local size = chamber_config.size
    local center_x, center_y, center_z = center_position[1], center_position[2], center_position[3]
    local panel_size = CHAMBER_CONFIG.PANEL_SIZE
    
    -- North wall panels
    local panels_x = math.floor(size[1] / panel_size)
    local panels_y = math.floor(size[2] / panel_size)
    
    for x = 1, panels_x do
        for y = 1, panels_y do
            local panel_x = center_x - size[1]/2 + (x - 0.5) * panel_size
            local panel_y = center_y - size[2]/2 + (y - 0.5) * panel_size
            local panel_z = center_z + size[3]/2
            
            local panel = TestChamberBuilder.createBasePart(
                "WallPanel_N_" .. x .. "_" .. y,
                {panel_size - 2, panel_size - 2, CHAMBER_CONFIG.WALL_THICKNESS},
                {panel_x, panel_y, panel_z},
                MATERIALS.PORTAL_SURFACE,
                COLORS.WHITE_PANEL
            )
            
            -- Add portal compatibility
            panel:SetAttribute("PortalSurface", true)
            table.insert(walls, panel)
        end
    end
    
    -- Repeat for other walls (South, East, West)
    -- South wall
    for x = 1, panels_x do
        for y = 1, panels_y do
            local panel_x = center_x - size[1]/2 + (x - 0.5) * panel_size
            local panel_y = center_y - size[2]/2 + (y - 0.5) * panel_size
            local panel_z = center_z - size[3]/2
            
            local panel = TestChamberBuilder.createBasePart(
                "WallPanel_S_" .. x .. "_" .. y,
                {panel_size - 2, panel_size - 2, CHAMBER_CONFIG.WALL_THICKNESS},
                {panel_x, panel_y, panel_z},
                MATERIALS.PORTAL_SURFACE,
                COLORS.WHITE_PANEL
            )
            panel:SetAttribute("PortalSurface", true)
            table.insert(walls, panel)
        end
    end
    
    -- East wall
    local panels_z = math.floor(size[3] / panel_size)
    for z = 1, panels_z do
        for y = 1, panels_y do
            local panel_x = center_x + size[1]/2
            local panel_y = center_y - size[2]/2 + (y - 0.5) * panel_size
            local panel_z = center_z - size[3]/2 + (z - 0.5) * panel_size
            
            local panel = TestChamberBuilder.createBasePart(
                "WallPanel_E_" .. z .. "_" .. y,
                {CHAMBER_CONFIG.WALL_THICKNESS, panel_size - 2, panel_size - 2},
                {panel_x, panel_y, panel_z},
                MATERIALS.PORTAL_SURFACE,
                COLORS.WHITE_PANEL
            )
            panel:SetAttribute("PortalSurface", true)
            table.insert(walls, panel)
        end
    end
    
    -- West wall
    for z = 1, panels_z do
        for y = 1, panels_y do
            local panel_x = center_x - size[1]/2
            local panel_y = center_y - size[2]/2 + (y - 0.5) * panel_size
            local panel_z = center_z - size[3]/2 + (z - 0.5) * panel_size
            
            local panel = TestChamberBuilder.createBasePart(
                "WallPanel_W_" .. z .. "_" .. y,
                {CHAMBER_CONFIG.WALL_THICKNESS, panel_size - 2, panel_size - 2},
                {panel_x, panel_y, panel_z},
                MATERIALS.PORTAL_SURFACE,
                COLORS.WHITE_PANEL
            )
            panel:SetAttribute("PortalSurface", true)
            table.insert(walls, panel)
        end
    end
    
    return walls
end

-- ===== INTERACTIVE ELEMENT BUILDERS =====

function TestChamberBuilder.createElement(element_type, position, chamber_center, size)
    local abs_x = chamber_center[1] + position[1]
    local abs_y = chamber_center[2] + position[2]
    local abs_z = chamber_center[3] + position[3]
    
    if element_type == "cube_dispenser" then
        return TestChamberBuilder.createCubeDispenser({abs_x, abs_y, abs_z})
        
    elseif element_type == "weighted_button" then
        return TestChamberBuilder.createWeightedButton({abs_x, abs_y, abs_z})
        
    elseif element_type == "laser_emitter" then
        return TestChamberBuilder.createLaserEmitter({abs_x, abs_y, abs_z})
        
    elseif element_type == "faith_plate" then
        return TestChamberBuilder.createFaithPlate({abs_x, abs_y, abs_z})
        
    elseif element_type == "portal_surface" then
        local surface_size = size or {40, 60, 10}
        return TestChamberBuilder.createPortalSurface({abs_x, abs_y, abs_z}, surface_size)
        
    elseif element_type == "observation_window" then
        return TestChamberBuilder.createObservationWindow({abs_x, abs_y, abs_z})
        
    elseif element_type == "turret_sequence" then
        return TestChamberBuilder.createTurretSequence({abs_x, abs_y, abs_z})
        
    else
        -- Default element
        return {TestChamberBuilder.createBasePart(
            element_type,
            {20, 20, 20},
            {abs_x, abs_y, abs_z},
            MATERIALS.METAL_FRAMEWORK,
            COLORS.HAZARD_YELLOW
        )}
    end
end

function TestChamberBuilder.createCubeDispenser(position)
    local dispenser_parts = {}
    
    -- Main dispenser body
    local dispenser = TestChamberBuilder.createBasePart(
        "CubeDispenser",
        {40, 60, 30},
        position,
        MATERIALS.METAL_FRAMEWORK,
        COLORS.DARK_FRAMEWORK
    )
    
    -- Dispenser opening
    local opening = TestChamberBuilder.createBasePart(
        "DispenserOpening",
        {35, 25, 5},
        {position[1], position[2] - 15, position[3] + 15},
        MATERIALS.METAL_FRAMEWORK,
        Color3.fromRGB(0, 0, 0) -- Dark opening
    )
    opening.CanCollide = false
    
    -- Add dispenser functionality attributes
    dispenser:SetAttribute("CubeDispenser", true)
    dispenser:SetAttribute("CubeType", "Weighted")
    
    table.insert(dispenser_parts, dispenser)
    table.insert(dispenser_parts, opening)
    
    return dispenser_parts
end

function TestChamberBuilder.createWeightedButton(position)
    local button_parts = {}
    
    -- Button base
    local base = TestChamberBuilder.createBasePart(
        "ButtonBase",
        CHAMBER_CONFIG.BUTTON_SIZE,
        position,
        MATERIALS.METAL_FRAMEWORK,
        COLORS.DARK_FRAMEWORK
    )
    
    -- Button pressure plate
    local plate = TestChamberBuilder.createBasePart(
        "ButtonPlate",
        {25, 2, 25},
        {position[1], position[2] + 3, position[3]},
        MATERIALS.METAL_FRAMEWORK,
        COLORS.BUTTON_GREEN
    )
    
    -- Add button functionality
    base:SetAttribute("WeightedButton", true)
    base:SetAttribute("RequiredWeight", 100) -- Standard cube weight
    plate:SetAttribute("ButtonPlate", true)
    
    table.insert(button_parts, base)
    table.insert(button_parts, plate)
    
    return button_parts
end

function TestChamberBuilder.createLaserEmitter(position)
    local laser_parts = {}
    
    -- Emitter housing
    local emitter = TestChamberBuilder.createBasePart(
        "LaserEmitter",
        CHAMBER_CONFIG.LASER_EMITTER_SIZE,
        position,
        MATERIALS.METAL_FRAMEWORK,
        COLORS.DARK_FRAMEWORK
    )
    
    -- Laser lens
    local lens = TestChamberBuilder.createBasePart(
        "LaserLens",
        {8, 8, 5},
        {position[1], position[2], position[3] + 15},
        MATERIALS.GLASS,
        COLORS.LASER_RED
    )
    lens.Material = Enum.Material.Neon
    
    -- Add laser functionality
    emitter:SetAttribute("LaserEmitter", true)
    emitter:SetAttribute("LaserColor", "Red")
    emitter:SetAttribute("LaserRange", 1000)
    
    table.insert(laser_parts, emitter)
    table.insert(laser_parts, lens)
    
    return laser_parts
end

function TestChamberBuilder.createFaithPlate(position)
    local faith_parts = {}
    
    -- Faith plate base
    local plate = TestChamberBuilder.createBasePart(
        "FaithPlate",
        CHAMBER_CONFIG.FAITH_PLATE_SIZE,
        position,
        MATERIALS.METAL_FRAMEWORK,
        COLORS.ORANGE_PORTAL
    )
    
    -- Plate rim
    local rim = TestChamberBuilder.createBasePart(
        "FaithPlateRim",
        {45, 3, 45},
        {position[1], position[2] + 5, position[3]},
        MATERIALS.METAL_FRAMEWORK,
        COLORS.DARK_FRAMEWORK
    )
    rim.CanCollide = false
    
    -- Add faith plate functionality
    plate:SetAttribute("FaithPlate", true)
    plate:SetAttribute("LaunchForce", 200)
    plate:SetAttribute("LaunchAngle", 45)
    
    table.insert(faith_parts, plate)
    table.insert(faith_parts, rim)
    
    return faith_parts
end

function TestChamberBuilder.createPortalSurface(position, size)
    local portal_surface = TestChamberBuilder.createBasePart(
        "PortalSurface",
        size,
        position,
        MATERIALS.PORTAL_SURFACE,
        COLORS.WHITE_PANEL
    )
    
    -- Mark as portal-compatible
    portal_surface:SetAttribute("PortalSurface", true)
    portal_surface:SetAttribute("PortalType", "Both") -- Can support orange or blue
    
    return {portal_surface}
end

function TestChamberBuilder.createObservationWindow(position)
    local window_parts = {}
    
    -- Window frame
    local frame = TestChamberBuilder.createBasePart(
        "ObservationFrame",
        {60, 40, 15},
        position,
        MATERIALS.METAL_FRAMEWORK,
        COLORS.DARK_FRAMEWORK
    )
    
    -- Glass window
    local glass = TestChamberBuilder.createBasePart(
        "ObservationGlass",
        {50, 30, 5},
        {position[1], position[2], position[3] + 2},
        MATERIALS.GLASS,
        Color3.fromRGB(200, 220, 255) -- Slightly blue tint
    )
    glass.Transparency = 0.3
    
    -- GLaDOS camera
    local camera = TestChamberBuilder.createBasePart(
        "GLaDOSCamera",
        {8, 8, 8},
        {position[1], position[2] + 10, position[3] - 5},
        MATERIALS.METAL_FRAMEWORK,
        COLORS.HAZARD_YELLOW
    )
    
    table.insert(window_parts, frame)
    table.insert(window_parts, glass)
    table.insert(window_parts, camera)
    
    return window_parts
end

function TestChamberBuilder.createTurretSequence(position)
    local turret_parts = {}
    
    -- Create 3 turrets in a defensive line
    for i = 1, 3 do
        local turret_x = position[1] + (i - 2) * 30
        local turret = TestChamberBuilder.createBasePart(
            "SecurityTurret_" .. i,
            {15, 25, 15},
            {turret_x, position[2], position[3]},
            MATERIALS.METAL_FRAMEWORK,
            COLORS.DARK_FRAMEWORK
        )
        
        -- Turret sensor
        local sensor = TestChamberBuilder.createBasePart(
            "TurretSensor_" .. i,
            {5, 5, 10},
            {turret_x, position[2] + 15, position[3] + 8},
            MATERIALS.HAZARD_MATERIAL,
            COLORS.LASER_RED
        )
        sensor.Material = Enum.Material.Neon
        
        -- Add turret functionality
        turret:SetAttribute("SecurityTurret", true)
        turret:SetAttribute("DetectionRange", 100)
        turret:SetAttribute("Hostile", true)
        
        table.insert(turret_parts, turret)
        table.insert(turret_parts, sensor)
    end
    
    return turret_parts
end

-- ===== MAIN CHAMBER BUILDING FUNCTIONS =====

function TestChamberBuilder.buildChamber(chamber_name, center_position, chamber_template)
    local template = chamber_template or CHAMBER_TEMPLATES.basic_portal_intro
    local chamber_parts = {}
    
    print("🧪 Building Test Chamber: " .. chamber_name)
    
    -- Create chamber structure
    local walls = TestChamberBuilder.createChamberWalls(template, center_position)
    for _, wall in ipairs(walls) do
        table.insert(chamber_parts, wall)
    end
    
    -- Add chamber elements
    for _, element in ipairs(template.elements) do
        local element_parts = TestChamberBuilder.createElement(
            element.type, 
            element.position, 
            center_position,
            element.size
        )
        for _, part in ipairs(element_parts) do
            table.insert(chamber_parts, part)
        end
    end
    
    return chamber_parts
end

function TestChamberBuilder.buildChamberSeries(start_chamber, end_chamber, base_position)
    local series_model = Instance.new("Model")
    series_model.Name = "TestChambers_" .. string.format("%02d", start_chamber) .. "_to_" .. string.format("%02d", end_chamber)
    series_model.Parent = workspace
    
    local chamber_spacing = 500 -- Distance between chambers
    
    for chamber_num = start_chamber, end_chamber do
        local chamber_position = {
            base_position[1] + (chamber_num - start_chamber) * chamber_spacing,
            base_position[2],
            base_position[3]
        }
        
        -- Select appropriate template based on chamber number
        local template
        if chamber_num <= 5 then
            template = CHAMBER_TEMPLATES.basic_portal_intro
        elseif chamber_num <= 15 then
            template = CHAMBER_TEMPLATES.cube_and_button
        elseif chamber_num <= 25 then
            template = CHAMBER_TEMPLATES.laser_redirection
        elseif chamber_num <= 35 then
            template = CHAMBER_TEMPLATES.faith_plate_sequence
        else
            template = CHAMBER_TEMPLATES.the_gauntlet
        end
        
        local chamber_folder = Instance.new("Folder")
        chamber_folder.Name = "Chamber_" .. string.format("%02d", chamber_num)
        chamber_folder.Parent = series_model
        
        local chamber_parts = TestChamberBuilder.buildChamber(
            "Chamber " .. chamber_num, 
            chamber_position, 
            template
        )
        
        for _, part in ipairs(chamber_parts) do
            part.Parent = chamber_folder
        end
        
        wait(0.05) -- Prevent timeout
    end
    
    print("✅ Test Chamber Series " .. start_chamber .. "-" .. end_chamber .. " construction complete!")
    return series_model
end

return TestChamberBuilder