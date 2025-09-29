--[[
    Aperture Science Underground Facility - Master Installer
    
    This script coordinates the installation of the complete 3000-foot
    underground Aperture Science facility with all systems:
    
    Usage in Roblox Studio:
    1. Load this script into ServerScriptService
    2. Require and call: ApertureInstaller.buildCompleteFacility()
    3. Wait for construction completion
    4. Enjoy your Portal testing facility!
--]]

local ApertureInstaller = {}

-- ===== MODULE DEPENDENCIES =====
-- NOTE: Place all scripts in ServerScriptService/ApertureScience/ folder
local FacilityBuilder = require(script.Parent.FacilityBuilder)
local TestChamberBuilder = require(script.Parent.TestChamberBuilder)
local MechanicalSystems = require(script.Parent.MechanicalSystems)
local LightingSystem = require(script.Parent.LightingSystem)

-- ===== INSTALLATION CONFIGURATION =====
local INSTALL_CONFIG = {
    -- Build phases (can be enabled/disabled for testing)
    BUILD_FACILITY_STRUCTURE = true,
    BUILD_TEST_CHAMBERS = true,
    INSTALL_MECHANICAL_SYSTEMS = true,
    INSTALL_LIGHTING = true,
    SETUP_GLOBAL_ATMOSPHERE = true,
    
    -- Performance settings
    BUILD_DELAY_BETWEEN_LEVELS = 0.1,  -- Seconds between level construction
    BUILD_DELAY_BETWEEN_CHAMBERS = 0.05, -- Seconds between chamber construction
    
    -- Facility spawn point
    SPAWN_POSITION = {0, 50, 0}, -- Above ground at facility entrance
    
    -- Quality settings
    DETAIL_LEVEL = "high", -- "low", "medium", "high", "ultra"
    ENABLE_PARTICLE_EFFECTS = true,
    ENABLE_ADVANCED_LIGHTING = true,
    ENABLE_ATMOSPHERIC_EFFECTS = true
}

-- ===== INSTALLER FUNCTIONS =====

function ApertureInstaller.printWelcome()
    print("\n" .. "="*60)
    print("🧪 APERTURE SCIENCE UNDERGROUND FACILITY INSTALLER")
    print("="*60)
    print("📍 Location: 3,000 feet underground")
    print("🏗️  Facility Size: 1,200 x 1,000 x 12,000 studs")
    print("🧪 Test Chambers: 50+ unique puzzles")
    print("🤖 Features: GLaDOS, Turrets, Portal Systems")
    print("⚡ Systems: Mechanical, Lighting, Atmospheric")
    print("="*60 .. "\n")
end

function ApertureInstaller.validateEnvironment()
    print("🔍 Validating Roblox environment...")
    
    -- Check required services
    local requiredServices = {
        "Workspace",
        "Lighting", 
        "TweenService",
        "RunService"
    }
    
    for _, serviceName in ipairs(requiredServices) do
        local success = pcall(function()
            game:GetService(serviceName)
        end)
        if not success then
            error("❌ Required service not available: " .. serviceName)
        end
    end
    
    -- Check workspace permissions
    if not workspace then
        error("❌ Cannot access workspace")
    end
    
    print("✅ Environment validation complete")
end

function ApertureInstaller.setupGlobalEnvironment()
    if not INSTALL_CONFIG.SETUP_GLOBAL_ATMOSPHERE then
        print("⏭️  Skipping global atmosphere setup")
        return
    end
    
    print("🌍 Setting up global environment...")
    
    -- Configure global lighting and atmosphere
    LightingSystem.setupGlobalLighting()
    
    -- Set spawn location
    local spawnLocation = Instance.new("SpawnLocation")
    spawnLocation.Name = "ApertureScienceFacilityEntrance"
    spawnLocation.Position = Vector3.new(INSTALL_CONFIG.SPAWN_POSITION[1], INSTALL_CONFIG.SPAWN_POSITION[2], INSTALL_CONFIG.SPAWN_POSITION[3])
    spawnLocation.Size = Vector3.new(20, 1, 20)
    spawnLocation.Material = Enum.Material.Metal
    spawnLocation.Color = Color3.fromRGB(255, 204, 0) -- Aperture yellow
    spawnLocation.Parent = workspace
    
    -- Add Aperture Science logo decal to spawn
    local logoDecal = Instance.new("Decal")
    logoDecal.Texture = "rbxasset://textures/face.png" -- Placeholder - use Aperture logo asset
    logoDecal.Face = Enum.NormalId.Top
    logoDecal.Parent = spawnLocation
    
    print("✅ Global environment configured")
end

function ApertureInstaller.buildFacilityStructure()
    if not INSTALL_CONFIG.BUILD_FACILITY_STRUCTURE then
        print("⏭️  Skipping facility structure")
        return
    end
    
    print("🏗️  Building main facility structure...")
    
    -- Build the complete 15-level facility
    local facility = FacilityBuilder.buildCompleteFacility()
    
    print("✅ Facility structure complete")
    return facility
end

function ApertureInstaller.buildTestChambers()
    if not INSTALL_CONFIG.BUILD_TEST_CHAMBERS then
        print("⏭️  Skipping test chambers")
        return
    end
    
    print("🧪 Building test chambers...")
    
    local chamber_series = {}
    
    -- Build chamber series for each testing level
    local testing_levels = {
        {start_chamber = 1, end_chamber = 5, position = {0, -2000, 0}},   -- Beginner A
        {start_chamber = 6, end_chamber = 10, position = {0, -2800, 0}},  -- Beginner B  
        {start_chamber = 11, end_chamber = 15, position = {0, -3600, 0}}, -- Beginner C
        {start_chamber = 16, end_chamber = 20, position = {0, -4400, 0}}, -- Advanced A
        {start_chamber = 21, end_chamber = 30, position = {0, -5200, 0}}, -- Advanced B
        {start_chamber = 31, end_chamber = 35, position = {0, -6000, 0}}, -- Advanced C
        {start_chamber = 36, end_chamber = 42, position = {0, -6800, 0}}, -- Master chambers
        {start_chamber = 43, end_chamber = 50, position = {0, -7600, 0}}  -- Final challenges
    }
    
    for _, series in ipairs(testing_levels) do
        print("🧪 Building chambers " .. series.start_chamber .. "-" .. series.end_chamber)
        
        local chambers = TestChamberBuilder.buildChamberSeries(
            series.start_chamber,
            series.end_chamber,
            series.position
        )
        
        table.insert(chamber_series, chambers)
        wait(INSTALL_CONFIG.BUILD_DELAY_BETWEEN_LEVELS)
    end
    
    print("✅ All test chambers constructed")
    return chamber_series
end

function ApertureInstaller.installMechanicalSystems()
    if not INSTALL_CONFIG.INSTALL_MECHANICAL_SYSTEMS then
        print("⏭️  Skipping mechanical systems")
        return
    end
    
    print("🔧 Installing mechanical systems...")
    
    local mechanical_systems = {}
    
    -- Install mechanics for each level type
    local level_mechanics = {
        {name = "Industrial Maintenance A", position = {0, -4400, 0}},
        {name = "Industrial Maintenance B", position = {0, -5200, 0}},
        {name = "Beginner Testing A", position = {0, -2000, 0}},
        {name = "Advanced Testing B", position = {0, -5200, 0}},
        {name = "GLaDOS Central Core", position = {0, -11800, 0}}
    }
    
    for _, level in ipairs(level_mechanics) do
        print("🔧 Installing mechanics for: " .. level.name)
        
        local mechanics = MechanicalSystems.createFacilityMechanics(level.name, level.position)
        table.insert(mechanical_systems, mechanics)
        
        wait(INSTALL_CONFIG.BUILD_DELAY_BETWEEN_LEVELS)
    end
    
    print("✅ Mechanical systems installed")
    return mechanical_systems
end

function ApertureInstaller.installLightingSystems()
    if not INSTALL_CONFIG.INSTALL_LIGHTING then
        print("⏭️  Skipping lighting systems")
        return
    end
    
    print("💡 Installing lighting systems...")
    
    local lighting_systems = {}
    
    -- Install lighting for major facility areas
    local lighting_areas = {
        {name = "Surface Access", position = {0, -400, 0}, size = {1200, 800, 1000}},
        {name = "Administrative Level A", position = {0, -2000, 0}, size = {1200, 800, 1000}},
        {name = "Beginner Testing A", position = {0, -2800, 0}, size = {1200, 800, 1000}},
        {name = "Advanced Testing B", position = {0, -5200, 0}, size = {1200, 800, 1000}},
        {name = "Industrial Maintenance A", position = {0, -4400, 0}, size = {1200, 800, 1000}},
        {name = "GLaDOS Central Core", position = {0, -11800, 0}, size = {1200, 400, 1000}}
    }
    
    for _, area in ipairs(lighting_areas) do
        print("💡 Installing lighting for: " .. area.name)
        
        local lighting = LightingSystem.setupLevelLighting(area.name, area.position, area.size)
        table.insert(lighting_systems, lighting)
        
        wait(INSTALL_CONFIG.BUILD_DELAY_BETWEEN_LEVELS)
    end
    
    print("✅ Lighting systems installed")
    return lighting_systems
end

function ApertureInstaller.createFacilityOverview()
    print("\n📋 FACILITY CONSTRUCTION SUMMARY")
    print("="*50)
    
    -- Count all objects in facility
    local facilityModel = workspace:FindFirstChild("Aperture_Science_Underground_Facility")
    if facilityModel then
        local totalParts = 0
        local function countParts(parent)
            for _, child in ipairs(parent:GetChildren()) do
                if child:IsA("BasePart") then
                    totalParts = totalParts + 1
                end
                countParts(child)
            end
        end
        countParts(facilityModel)
        
        print("🏗️  Total facility parts: " .. totalParts)
        print("📁 Level folders: " .. #facilityModel:GetChildren())
    end
    
    -- Count test chambers
    local testChambers = 0
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name:find("TestChambers_") then
            testChambers = testChambers + #child:GetChildren()
        end
    end
    print("🧪 Test chambers: " .. testChambers)
    
    -- Count mechanical systems
    local mechanicalSystems = 0
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name:find("MechanicalSystems_") then
            mechanicalSystems = mechanicalSystems + 1
        end
    end
    print("🔧 Mechanical systems: " .. mechanicalSystems)
    
    -- Count lighting systems  
    local lightingSystems = 0
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name:find("LightingSystem_") then
            lightingSystems = lightingSystems + 1
        end
    end
    print("💡 Lighting systems: " .. lightingSystems)
    
    print("="*50)
    print("🎯 Facility Status: OPERATIONAL")
    print("🎮 Ready for Portal testing procedures!")
    print("="*50 .. "\n")
end

function ApertureInstaller.addFinalTouches()
    print("✨ Adding final details...")
    
    -- Add atmospheric sounds (placeholder)
    local soundFolder = Instance.new("Folder")
    soundFolder.Name = "ApertureScienceSounds"
    soundFolder.Parent = workspace
    
    -- Add facility information signs
    local infoSign = Instance.new("Part")
    infoSign.Name = "FacilityInformation"
    infoSign.Size = Vector3.new(50, 30, 5)
    infoSign.Position = Vector3.new(0, 20, -100)
    infoSign.Material = Enum.Material.SmoothPlastic
    infoSign.Color = Color3.fromRGB(245, 245, 245)
    infoSign.Anchored = true
    infoSign.Parent = workspace
    
    local signGui = Instance.new("SurfaceGui")
    signGui.Parent = infoSign
    signGui.Face = Enum.NormalId.Front
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Parent = signGui
    titleLabel.Size = UDim2.new(1, 0, 0.3, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "APERTURE SCIENCE"
    titleLabel.TextColor3 = Color3.fromRGB(255, 204, 0)
    titleLabel.TextScaled = true
    titleLabel.Font = Enum.Font.SourceSansBold
    
    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Parent = signGui
    subtitleLabel.Size = UDim2.new(1, 0, 0.2, 0)
    subtitleLabel.Position = UDim2.new(0, 0, 0.3, 0)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = "COMPUTER-AIDED ENRICHMENT CENTER"
    subtitleLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    subtitleLabel.TextScaled = true
    subtitleLabel.Font = Enum.Font.SourceSans
    
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Parent = signGui
    infoLabel.Size = UDim2.new(1, 0, 0.5, 0)
    infoLabel.Position = UDim2.new(0, 0, 0.5, 0)
    infoLabel.BackgroundTransparency = 1
    infoLabel.Text = "Welcome to Aperture Science!\\n\\nThis facility extends 3,000 feet underground\\nand contains 50+ test chambers designed to\\nchallenge your problem-solving abilities.\\n\\n'We do what we must because we can.'"
    infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    infoLabel.TextScaled = true
    infoLabel.Font = Enum.Font.SourceSans
    infoLabel.TextWrapped = true
    
    print("✅ Final details added")
end

-- ===== MAIN INSTALLATION FUNCTION =====

function ApertureInstaller.buildCompleteFacility()
    local startTime = tick()
    
    ApertureInstaller.printWelcome()
    
    -- Phase 1: Environment validation and setup
    ApertureInstaller.validateEnvironment()
    ApertureInstaller.setupGlobalEnvironment()
    
    -- Phase 2: Core facility construction
    local facility = ApertureInstaller.buildFacilityStructure()
    
    -- Phase 3: Test chamber installation
    local chambers = ApertureInstaller.buildTestChambers()
    
    -- Phase 4: Mechanical systems
    local mechanics = ApertureInstaller.installMechanicalSystems()
    
    -- Phase 5: Lighting and atmosphere
    local lighting = ApertureInstaller.installLightingSystems()
    
    -- Phase 6: Final touches
    ApertureInstaller.addFinalTouches()
    
    -- Phase 7: Summary
    ApertureInstaller.createFacilityOverview()
    
    local totalTime = tick() - startTime
    print("⏱️  Total construction time: " .. math.floor(totalTime * 100) / 100 .. " seconds")
    print("🎉 Aperture Science Underground Facility is now OPERATIONAL!")
    
    return {
        facility = facility,
        chambers = chambers,
        mechanics = mechanics,
        lighting = lighting,
        construction_time = totalTime
    }
end

-- ===== UTILITY FUNCTIONS =====

function ApertureInstaller.quickBuild()
    -- Faster build for testing (reduced detail)
    INSTALL_CONFIG.DETAIL_LEVEL = "medium"
    INSTALL_CONFIG.BUILD_DELAY_BETWEEN_LEVELS = 0.01
    INSTALL_CONFIG.BUILD_DELAY_BETWEEN_CHAMBERS = 0.01
    
    print("⚡ Quick build mode enabled")
    return ApertureInstaller.buildCompleteFacility()
end

function ApertureInstaller.cleanWorkspace()
    print("🧹 Cleaning workspace...")
    
    local toRemove = {}
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name:find("Aperture") or 
           child.Name:find("TestChambers") or
           child.Name:find("MechanicalSystems") or
           child.Name:find("LightingSystem") then
            table.insert(toRemove, child)
        end
    end
    
    for _, object in ipairs(toRemove) do
        object:Destroy()
    end
    
    print("✅ Workspace cleaned")
end

-- Export the installer
return ApertureInstaller