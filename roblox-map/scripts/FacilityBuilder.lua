--[[
    Aperture Science Underground Facility Builder
    
    This script generates the entire 3000-foot underground facility
    with 15 distinct levels, each containing unique areas and test chambers.
    
    Total facility dimensions:
    - Depth: 3000 feet (14,400 studs at 1 stud = 0.25 feet scale)
    - Width: 1000 studs  
    - Length: 1200 studs
--]]

local FacilityBuilder = {}

-- ===== CONFIGURATION =====
local FACILITY_CONFIG = {
    -- Scale: 1 stud = 0.25 feet (so 3000 feet = 12,000 studs depth)
    TOTAL_DEPTH = 12000,        -- Total facility depth in studs
    LEVEL_HEIGHT = 800,         -- Height of each level in studs  
    TOTAL_LEVELS = 15,          -- Number of facility levels
    BASE_WIDTH = 1000,          -- Facility width in studs
    BASE_LENGTH = 1200,         -- Facility length in studs
    
    -- Surface coordinates (where facility begins)
    SURFACE_Y = 0,
    CENTER_X = 0,
    CENTER_Z = 0
}

-- Material constants
local MATERIALS = {
    CONCRETE = Enum.Material.Concrete,
    METAL = Enum.Material.Metal,
    SMOOTH_PLASTIC = Enum.Material.SmoothPlastic,
    NEON = Enum.Material.Neon,
    GLASS = Enum.Material.Glass,
    FORCEFIELD = Enum.Material.ForceField
}

-- Color constants (Aperture Science palette)
local COLORS = {
    WHITE_PANEL = Color3.fromRGB(245, 245, 245),
    ORANGE_PORTAL = Color3.fromRGB(255, 140, 0),
    BLUE_PORTAL = Color3.fromRGB(0, 102, 255),
    APERTURE_YELLOW = Color3.fromRGB(255, 204, 0),
    DARK_GRAY = Color3.fromRGB(26, 26, 26),
    MEDIUM_GRAY = Color3.fromRGB(45, 45, 45),
    WARNING_RED = Color3.fromRGB(255, 68, 68),
    SUCCESS_GREEN = Color3.fromRGB(0, 255, 102)
}

-- ===== LEVEL DEFINITIONS =====
local LEVEL_CONFIGS = {
    -- Levels 1-2: Surface Access & Reception (0-1600 studs deep)
    {
        name = "Surface Access",
        depth_start = 0,
        depth_end = 800,
        areas = {
            {type = "security_checkpoint", size = {200, 100, 150}},
            {type = "reception_hall", size = {300, 150, 200}},
            {type = "elevator_lobby", size = {100, 100, 100}}
        }
    },
    {
        name = "Reception Complex", 
        depth_start = 800,
        depth_end = 1600,
        areas = {
            {type = "orientation_rooms", size = {150, 100, 120}},
            {type = "employee_cafeteria", size = {250, 120, 180}},
            {type = "main_elevator_shaft", size = {50, 800, 50}}
        }
    },
    
    -- Levels 3-5: Administrative Sector (1600-4000 studs deep)
    {
        name = "Administrative Level A",
        depth_start = 1600, 
        depth_end = 2400,
        areas = {
            {type = "cave_johnson_office", size = {200, 150, 200}},
            {type = "executive_meeting_room", size = {180, 120, 150}},
            {type = "archives_storage", size = {300, 200, 250}}
        }
    },
    {
        name = "Administrative Level B",
        depth_start = 2400,
        depth_end = 3200, 
        areas = {
            {type = "research_documentation", size = {400, 300, 300}},
            {type = "employee_break_rooms", size = {150, 100, 120}},
            {type = "vintage_testing_overview", size = {200, 150, 180}}
        }
    },
    {
        name = "Administrative Level C",
        depth_start = 3200,
        depth_end = 4000,
        areas = {
            {type = "personnel_records", size = {250, 200, 200}},
            {type = "aperture_history_museum", size = {350, 250, 300}},
            {type = "corporate_boardroom", size = {180, 120, 150}}
        }
    },
    
    -- Levels 6-8: Upper Testing Chambers (4000-6400 studs deep)
    {
        name = "Beginner Testing A",
        depth_start = 4000,
        depth_end = 4800,
        areas = {
            {type = "test_chamber_01_05", size = {400, 200, 300}},
            {type = "observation_deck", size = {200, 100, 150}},
            {type = "subject_preparation", size = {150, 100, 120}}
        }
    },
    {
        name = "Beginner Testing B", 
        depth_start = 4800,
        depth_end = 5600,
        areas = {
            {type = "test_chamber_06_10", size = {450, 250, 350}},
            {type = "portal_gun_storage", size = {100, 80, 100}},
            {type = "cube_dispensary", size = {120, 100, 100}}
        }
    },
    {
        name = "Beginner Testing C",
        depth_start = 5600, 
        depth_end = 6400,
        areas = {
            {type = "test_chamber_11_15", size = {500, 300, 400}},
            {type = "basic_training_overview", size = {200, 150, 200}},
            {type = "safety_briefing_room", size = {150, 100, 120}}
        }
    },
    
    -- Levels 9-11: Advanced Testing Complex (6400-8800 studs deep)
    {
        name = "Advanced Testing A",
        depth_start = 6400,
        depth_end = 7200,
        areas = {
            {type = "test_chamber_16_20", size = {600, 400, 500}},
            {type = "laser_control_room", size = {150, 100, 120}},
            {type = "faith_plate_calibration", size = {200, 150, 180}}
        }
    },
    {
        name = "Advanced Testing B",
        depth_start = 7200,
        depth_end = 8000,
        areas = {
            {type = "test_chamber_21_30", size = {700, 500, 600}},
            {type = "aerial_challenge_prep", size = {250, 200, 200}},
            {type = "advanced_puzzle_storage", size = {180, 150, 150}}
        }
    },
    {
        name = "Advanced Testing C",
        depth_start = 8000,
        depth_end = 8800,
        areas = {
            {type = "test_chamber_31_35", size = {800, 600, 700}},
            {type = "master_control_room", size = {300, 200, 250}},
            {type = "champion_prep_chamber", size = {200, 150, 180}}
        }
    },
    
    -- Levels 12-13: Industrial Maintenance (8800-10400 studs deep)
    {
        name = "Industrial Maintenance A",
        depth_start = 8800,
        depth_end = 9600,
        areas = {
            {type = "conveyor_belt_network", size = {800, 300, 600}},
            {type = "steam_pipe_junction", size = {400, 200, 300}},
            {type = "maintenance_workshops", size = {300, 150, 200}}
        }
    },
    {
        name = "Industrial Maintenance B", 
        depth_start = 9600,
        depth_end = 10400,
        areas = {
            {type = "waste_disposal_center", size = {500, 250, 400}},
            {type = "service_catwalks", size = {600, 100, 300}},
            {type = "emergency_repair_bay", size = {250, 150, 200}}
        }
    },
    
    -- Level 14: Core Systems (10400-11600 studs deep)
    {
        name = "Core Systems",
        depth_start = 10400,
        depth_end = 11600,
        areas = {
            {type = "main_reactor_chamber", size = {400, 300, 400}},
            {type = "central_air_circulation", size = {600, 200, 500}},
            {type = "backup_power_generators", size = {300, 200, 250}},
            {type = "flood_containment_systems", size = {350, 150, 300}}
        }
    },
    
    -- Level 15: GLaDOS Chamber (11600-12000 studs deep)
    {
        name = "GLaDOS Central Core",
        depth_start = 11600,
        depth_end = 12000,
        areas = {
            {type = "glados_central_chamber", size = {600, 400, 600}},
            {type = "neurotoxin_production", size = {300, 200, 250}},
            {type = "ai_core_suspension", size = {200, 300, 200}},
            {type = "emergency_escape_route", size = {150, 100, 800}}
        }
    }
}

-- ===== HELPER FUNCTIONS =====

function FacilityBuilder.createBasePart(name, size, position, material, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = Vector3.new(size[1], size[2], size[3])
    part.Position = Vector3.new(position[1], position[2], position[3])
    part.Material = material or MATERIALS.CONCRETE
    part.Color = color or COLORS.MEDIUM_GRAY
    part.Anchored = true
    part.CanCollide = true
    return part
end

function FacilityBuilder.createFacilityWalls(level_config)
    local walls = {}
    local level_y = FACILITY_CONFIG.SURFACE_Y - level_config.depth_start - (level_config.depth_end - level_config.depth_start) / 2
    local level_height = level_config.depth_end - level_config.depth_start
    
    -- Create outer facility walls
    local wall_thickness = 50
    
    -- North wall
    local north_wall = FacilityBuilder.createBasePart(
        "NorthWall_" .. level_config.name,
        {FACILITY_CONFIG.BASE_LENGTH, level_height, wall_thickness},
        {FACILITY_CONFIG.CENTER_X, level_y, FACILITY_CONFIG.CENTER_Z + FACILITY_CONFIG.BASE_WIDTH/2},
        MATERIALS.CONCRETE,
        COLORS.DARK_GRAY
    )
    table.insert(walls, north_wall)
    
    -- South wall  
    local south_wall = FacilityBuilder.createBasePart(
        "SouthWall_" .. level_config.name,
        {FACILITY_CONFIG.BASE_LENGTH, level_height, wall_thickness},
        {FACILITY_CONFIG.CENTER_X, level_y, FACILITY_CONFIG.CENTER_Z - FACILITY_CONFIG.BASE_WIDTH/2},
        MATERIALS.CONCRETE,
        COLORS.DARK_GRAY
    )
    table.insert(walls, south_wall)
    
    -- East wall
    local east_wall = FacilityBuilder.createBasePart(
        "EastWall_" .. level_config.name,
        {wall_thickness, level_height, FACILITY_CONFIG.BASE_WIDTH},
        {FACILITY_CONFIG.CENTER_X + FACILITY_CONFIG.BASE_LENGTH/2, level_y, FACILITY_CONFIG.CENTER_Z},
        MATERIALS.CONCRETE,
        COLORS.DARK_GRAY
    )
    table.insert(walls, east_wall)
    
    -- West wall
    local west_wall = FacilityBuilder.createBasePart(
        "WestWall_" .. level_config.name,
        {wall_thickness, level_height, FACILITY_CONFIG.BASE_WIDTH},
        {FACILITY_CONFIG.CENTER_X - FACILITY_CONFIG.BASE_LENGTH/2, level_y, FACILITY_CONFIG.CENTER_Z},
        MATERIALS.CONCRETE,
        COLORS.DARK_GRAY
    )
    table.insert(walls, west_wall)
    
    -- Floor
    local floor = FacilityBuilder.createBasePart(
        "Floor_" .. level_config.name,
        {FACILITY_CONFIG.BASE_LENGTH, wall_thickness, FACILITY_CONFIG.BASE_WIDTH},
        {FACILITY_CONFIG.CENTER_X, level_y - level_height/2, FACILITY_CONFIG.CENTER_Z},
        MATERIALS.METAL,
        COLORS.MEDIUM_GRAY
    )
    table.insert(walls, floor)
    
    -- Ceiling  
    local ceiling = FacilityBuilder.createBasePart(
        "Ceiling_" .. level_config.name,
        {FACILITY_CONFIG.BASE_LENGTH, wall_thickness, FACILITY_CONFIG.BASE_WIDTH},
        {FACILITY_CONFIG.CENTER_X, level_y + level_height/2, FACILITY_CONFIG.CENTER_Z},
        MATERIALS.METAL,
        COLORS.WHITE_PANEL
    )
    table.insert(walls, ceiling)
    
    return walls
end

function FacilityBuilder.createElevatorShaft()
    local shaft_parts = {}
    local shaft_size = {60, FACILITY_CONFIG.TOTAL_DEPTH, 60}
    local shaft_position = {FACILITY_CONFIG.CENTER_X, FACILITY_CONFIG.SURFACE_Y - FACILITY_CONFIG.TOTAL_DEPTH/2, FACILITY_CONFIG.CENTER_Z}
    
    -- Create main elevator shaft (hollow)
    local shaft_walls = {}
    local wall_thickness = 10
    
    -- Shaft walls (4 walls making a hollow center)
    for i = 1, 4 do
        local wall = FacilityBuilder.createBasePart(
            "ElevatorShaftWall_" .. i,
            {wall_thickness, FACILITY_CONFIG.TOTAL_DEPTH, wall_thickness},
            {0, 0, 0}, -- Position will be set below
            MATERIALS.METAL,
            COLORS.APERTURE_YELLOW
        )
        
        if i == 1 then -- North wall
            wall.Position = Vector3.new(shaft_position[1], shaft_position[2], shaft_position[3] + 25)
            wall.Size = Vector3.new(60, FACILITY_CONFIG.TOTAL_DEPTH, wall_thickness)
        elseif i == 2 then -- South wall
            wall.Position = Vector3.new(shaft_position[1], shaft_position[2], shaft_position[3] - 25)
            wall.Size = Vector3.new(60, FACILITY_CONFIG.TOTAL_DEPTH, wall_thickness)
        elseif i == 3 then -- East wall
            wall.Position = Vector3.new(shaft_position[1] + 25, shaft_position[2], shaft_position[3])
            wall.Size = Vector3.new(wall_thickness, FACILITY_CONFIG.TOTAL_DEPTH, 60)
        else -- West wall
            wall.Position = Vector3.new(shaft_position[1] - 25, shaft_position[2], shaft_position[3])
            wall.Size = Vector3.new(wall_thickness, FACILITY_CONFIG.TOTAL_DEPTH, 60)
        end
        
        table.insert(shaft_parts, wall)
    end
    
    -- Add elevator platform
    local elevator_platform = FacilityBuilder.createBasePart(
        "ElevatorPlatform",
        {40, 5, 40},
        {shaft_position[1], FACILITY_CONFIG.SURFACE_Y - 100, shaft_position[3]},
        MATERIALS.METAL,
        COLORS.ORANGE_PORTAL
    )
    table.insert(shaft_parts, elevator_platform)
    
    return shaft_parts
end

-- ===== MAIN BUILD FUNCTIONS =====

function FacilityBuilder.buildLevel(level_index)
    local level_config = LEVEL_CONFIGS[level_index]
    if not level_config then
        warn("Level " .. level_index .. " configuration not found!")
        return {}
    end
    
    local level_parts = {}
    
    -- Create level structure (walls, floor, ceiling)
    local walls = FacilityBuilder.createFacilityWalls(level_config)
    for _, wall in ipairs(walls) do
        table.insert(level_parts, wall)
    end
    
    -- Create level-specific areas
    local level_y = FACILITY_CONFIG.SURFACE_Y - level_config.depth_start - (level_config.depth_end - level_config.depth_start) / 2
    
    for area_index, area in ipairs(level_config.areas) do
        local area_parts = FacilityBuilder.createAreaByType(area.type, area.size, level_y, area_index)
        for _, part in ipairs(area_parts) do
            table.insert(level_parts, part)
        end
    end
    
    return level_parts
end

function FacilityBuilder.createAreaByType(area_type, size, level_y, area_index)
    local area_parts = {}
    local base_x = FACILITY_CONFIG.CENTER_X + (area_index * 200) - 400 -- Spread areas across level
    local base_z = FACILITY_CONFIG.CENTER_Z
    
    if area_type == "test_chamber_01_05" then
        -- Create 5 basic test chambers
        for i = 1, 5 do
            local chamber = FacilityBuilder.createBasePart(
                "TestChamber_0" .. i,
                {size[1]/5, size[2], size[3]},
                {base_x + (i * size[1]/5), level_y, base_z},
                MATERIALS.SMOOTH_PLASTIC,
                COLORS.WHITE_PANEL
            )
            table.insert(area_parts, chamber)
        end
    elseif area_type == "glados_central_chamber" then
        -- Create GLaDOS chamber with dramatic lighting
        local glados_chamber = FacilityBuilder.createBasePart(
            "GLaDOSChamber",
            size,
            {base_x, level_y, base_z},
            MATERIALS.METAL,
            COLORS.DARK_GRAY
        )
        
        -- Add GLaDOS suspension system
        local suspension = FacilityBuilder.createBasePart(
            "GLaDOS_Suspension",
            {50, 200, 50},
            {base_x, level_y + 100, base_z},
            MATERIALS.METAL,
            COLORS.APERTURE_YELLOW
        )
        
        table.insert(area_parts, glados_chamber)
        table.insert(area_parts, suspension)
        
    elseif area_type == "conveyor_belt_network" then
        -- Create massive conveyor system
        for i = 1, 8 do
            local belt_segment = FacilityBuilder.createBasePart(
                "ConveyorBelt_" .. i,
                {size[1]/8, 20, size[3]},
                {base_x + (i * size[1]/8) - size[1]/2, level_y - size[2]/2 + 10, base_z},
                MATERIALS.METAL,
                COLORS.MEDIUM_GRAY
            )
            table.insert(area_parts, belt_segment)
        end
    else
        -- Default area creation
        local area = FacilityBuilder.createBasePart(
            area_type,
            size,
            {base_x, level_y, base_z},
            MATERIALS.CONCRETE,
            COLORS.WHITE_PANEL
        )
        table.insert(area_parts, area)
    end
    
    return area_parts
end

function FacilityBuilder.buildCompleteFacility()
    local facility_model = Instance.new("Model")
    facility_model.Name = "Aperture_Science_Underground_Facility"
    facility_model.Parent = workspace
    
    print("🧪 Building Aperture Science Underground Facility...")
    print("📐 Facility Specifications:")
    print("   • Total Depth: 3,000 feet (12,000 studs)")
    print("   • Levels: " .. FACILITY_CONFIG.TOTAL_LEVELS)
    print("   • Area: " .. FACILITY_CONFIG.BASE_LENGTH .. " x " .. FACILITY_CONFIG.BASE_WIDTH .. " studs")
    
    -- Build elevator shaft first
    print("🔧 Creating central elevator shaft...")
    local elevator_parts = FacilityBuilder.createElevatorShaft()
    for _, part in ipairs(elevator_parts) do
        part.Parent = facility_model
    end
    
    -- Build each level
    for level_index = 1, FACILITY_CONFIG.TOTAL_LEVELS do
        local level_config = LEVEL_CONFIGS[level_index]
        print("🏗️  Building Level " .. level_index .. ": " .. level_config.name)
        
        local level_folder = Instance.new("Folder")
        level_folder.Name = "Level_" .. string.format("%02d", level_index) .. "_" .. level_config.name:gsub(" ", "_")
        level_folder.Parent = facility_model
        
        local level_parts = FacilityBuilder.buildLevel(level_index)
        for _, part in ipairs(level_parts) do
            part.Parent = level_folder
        end
        
        wait(0.1) -- Prevent timeout during large builds
    end
    
    print("✅ Aperture Science Underground Facility construction complete!")
    print("🎮 " .. #facility_model:GetChildren() .. " level folders created")
    print("🎯 Ready for Portal testing procedures!")
    
    return facility_model
end

-- ===== LIGHTING SETUP =====
function FacilityBuilder.setupFacilityLighting()
    -- Configure atmospheric lighting
    local lighting = game:GetService("Lighting")
    
    lighting.Ambient = Color3.fromRGB(15, 15, 25)  -- Dark underground ambient
    lighting.Brightness = 0.5                       -- Dim overall lighting
    lighting.ColorShift_Bottom = Color3.fromRGB(20, 20, 30)
    lighting.ColorShift_Top = Color3.fromRGB(0, 100, 255)
    lighting.EnvironmentDiffuseScale = 0.2
    lighting.EnvironmentSpecularScale = 0.2
    lighting.GlobalShadows = true
    lighting.OutdoorAmbient = Color3.fromRGB(5, 5, 10)
    lighting.ShadowSoftness = 1
    lighting.Technology = Enum.Technology.Future
    
    print("💡 Aperture Science lighting configured for underground facility")
end

return FacilityBuilder