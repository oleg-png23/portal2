--[[
    Aperture Science Lighting & Atmospheric Systems
    
    This script creates dynamic lighting, atmospheric effects, and environmental
    ambiance for the underground facility including:
    - Fluorescent lighting systems
    - Emergency lighting modes
    - Portal-based illumination
    - Atmospheric fog and particles
    - GLaDOS chamber dramatic lighting
    - Industrial area lighting
--]]

local LightingSystem = {}
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

-- ===== CONFIGURATION =====
local LIGHTING_CONFIG = {
    -- General facility lighting
    FACILITY_AMBIENT = Color3.fromRGB(15, 15, 25),
    FACILITY_BRIGHTNESS = 0.3,
    
    -- Test chamber lighting  
    CHAMBER_BRIGHTNESS = 1.5,
    CHAMBER_FLUORESCENT_COLOR = Color3.fromRGB(200, 220, 255),
    
    -- Emergency lighting
    EMERGENCY_COLOR = Color3.fromRGB(255, 0, 0),
    EMERGENCY_FLASH_INTERVAL = 1.0,
    
    -- Portal lighting
    ORANGE_PORTAL_COLOR = Color3.fromRGB(255, 140, 0),
    BLUE_PORTAL_COLOR = Color3.fromRGB(0, 102, 255),
    PORTAL_INTENSITY = 2.0,
    
    -- GLaDOS chamber
    GLADOS_DRAMATIC_COLOR = Color3.fromRGB(255, 204, 0),
    GLADOS_AMBIENT_INTENSITY = 0.1,
    
    -- Industrial areas
    INDUSTRIAL_WARM_COLOR = Color3.fromRGB(255, 200, 150),
    INDUSTRIAL_BRIGHTNESS = 0.8,
    
    -- Atmospheric effects
    FOG_DENSITY = 0.1,
    FOG_COLOR = Color3.fromRGB(30, 30, 40)
}

-- ===== MATERIALS AND COLORS =====
local MATERIALS = {
    NEON = Enum.Material.Neon,
    GLASS = Enum.Material.Glass,
    METAL = Enum.Material.Metal,
    SMOOTH_PLASTIC = Enum.Material.SmoothPlastic
}

local COLORS = {
    FLUORESCENT_WHITE = Color3.fromRGB(240, 250, 255),
    WARM_INDUSTRIAL = Color3.fromRGB(255, 200, 150),
    EMERGENCY_RED = Color3.fromRGB(255, 0, 0),
    APERTURE_YELLOW = Color3.fromRGB(255, 204, 0),
    PORTAL_ORANGE = Color3.fromRGB(255, 140, 0),
    PORTAL_BLUE = Color3.fromRGB(0, 102, 255),
    GLADOS_GLOW = Color3.fromRGB(255, 255, 0)
}

-- ===== HELPER FUNCTIONS =====

function LightingSystem.createBasePart(name, size, position, material, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = Vector3.new(size[1], size[2], size[3])
    part.Position = Vector3.new(position[1], position[2], position[3])
    part.Material = material or MATERIALS.SMOOTH_PLASTIC
    part.Color = color or COLORS.FLUORESCENT_WHITE
    part.Anchored = true
    part.CanCollide = false
    return part
end

function LightingSystem.createLight(light_type, parent, properties)
    local light = Instance.new(light_type)
    light.Parent = parent
    
    for property, value in pairs(properties) do
        light[property] = value
    end
    
    return light
end

-- ===== FACILITY LIGHTING SETUP =====

function LightingSystem.setupGlobalLighting()
    print("💡 Configuring global Aperture Science lighting...")
    
    -- Set base lighting properties
    Lighting.Ambient = LIGHTING_CONFIG.FACILITY_AMBIENT
    Lighting.Brightness = LIGHTING_CONFIG.FACILITY_BRIGHTNESS
    Lighting.ColorShift_Bottom = Color3.fromRGB(20, 20, 30)
    Lighting.ColorShift_Top = Color3.fromRGB(0, 100, 255)
    Lighting.EnvironmentDiffuseScale = 0.1
    Lighting.EnvironmentSpecularScale = 0.1
    Lighting.GlobalShadows = true
    Lighting.OutdoorAmbient = Color3.fromRGB(5, 5, 10)
    Lighting.ShadowSoftness = 0.8
    Lighting.Technology = Enum.Technology.Future
    
    -- Add atmospheric fog
    local atmosphere = Instance.new("Atmosphere")
    atmosphere.Parent = Lighting
    atmosphere.Density = LIGHTING_CONFIG.FOG_DENSITY
    atmosphere.Offset = 0.2
    atmosphere.Color = LIGHTING_CONFIG.FOG_COLOR
    atmosphere.Decay = Color3.fromRGB(100, 150, 200)
    atmosphere.Glare = 0.3
    atmosphere.Haze = 0.8
    
    print("✅ Global atmospheric lighting configured")
end

-- ===== FLUORESCENT LIGHTING SYSTEMS =====

function LightingSystem.createFluorescentFixture(position, length, orientation)
    local fixture_parts = {}
    orientation = orientation or "horizontal" -- or "vertical"
    
    local fixture_length = length or 120
    local fixture_width = orientation == "horizontal" and 30 or 120
    local fixture_height = orientation == "horizontal" and 120 or 30
    
    -- Fluorescent housing
    local housing = LightingSystem.createBasePart(
        "FluorescentHousing",
        {fixture_length, 15, fixture_width},
        position,
        MATERIALS.METAL,
        Color3.fromRGB(200, 200, 200)
    )
    
    -- Fluorescent tubes
    local tube_count = math.floor(fixture_length / 40)
    for i = 1, tube_count do
        local tube_x = position[1] - fixture_length/2 + (i - 0.5) * (fixture_length / tube_count)
        
        local tube = LightingSystem.createBasePart(
            "FluorescentTube_" .. i,
            {fixture_length / tube_count - 5, 8, 8},
            {tube_x, position[2] - 3, position[3]},
            MATERIALS.NEON,
            COLORS.FLUORESCENT_WHITE
        )
        tube.Shape = Enum.PartType.Cylinder
        
        -- Add point light to each tube
        local tube_light = LightingSystem.createLight("PointLight", tube, {
            Brightness = LIGHTING_CONFIG.CHAMBER_BRIGHTNESS,
            Color = LIGHTING_CONFIG.CHAMBER_FLUORESCENT_COLOR,
            Range = 80,
            Shadows = true
        })
        
        -- Occasional flicker effect
        LightingSystem.addFlickerEffect(tube, tube_light)
        
        table.insert(fixture_parts, tube)
    end
    
    -- Fixture mounting
    local mounting = LightingSystem.createBasePart(
        "FluorescentMounting",
        {20, 5, 20},
        {position[1], position[2] + 10, position[3]},
        MATERIALS.METAL,
        Color3.fromRGB(150, 150, 150)
    )
    
    table.insert(fixture_parts, housing)
    table.insert(fixture_parts, mounting)
    
    return fixture_parts
end

function LightingSystem.addFlickerEffect(tube_part, light)
    local original_transparency = tube_part.Transparency
    local original_brightness = light.Brightness
    
    local function flicker()
        while true do
            -- Random flicker chance (very low)
            if math.random() < 0.001 then -- 0.1% chance per frame
                -- Quick flicker sequence
                for flicker_count = 1, math.random(1, 3) do
                    tube_part.Transparency = 0.7
                    light.Brightness = original_brightness * 0.3
                    wait(0.05)
                    
                    tube_part.Transparency = original_transparency
                    light.Brightness = original_brightness
                    wait(0.1)
                end
            end
            wait(0.1)
        end
    end
    
    spawn(flicker)
end

-- ===== EMERGENCY LIGHTING =====

function LightingSystem.createEmergencyLighting(position)
    local emergency_parts = {}
    
    -- Emergency light housing
    local housing = LightingSystem.createBasePart(
        "EmergencyLightHousing",
        {25, 15, 10},
        position,
        MATERIALS.METAL,
        Color3.fromRGB(150, 150, 150)
    )
    
    -- Emergency light
    local emergency_light = LightingSystem.createBasePart(
        "EmergencyLight",
        {20, 8, 6},
        {position[1], position[2] - 3, position[3] + 2},
        MATERIALS.NEON,
        COLORS.EMERGENCY_RED
    )
    
    -- Add spot light
    local spot_light = LightingSystem.createLight("SpotLight", emergency_light, {
        Brightness = 1.0,
        Color = LIGHTING_CONFIG.EMERGENCY_COLOR,
        Range = 100,
        Angle = 60,
        Face = Enum.NormalId.Front,
        Shadows = true
    })
    
    -- Emergency strobe effect
    LightingSystem.addStrobeEffect(emergency_light, spot_light)
    
    -- Emergency exit sign
    local exit_sign = LightingSystem.createBasePart(
        "ExitSign",
        {30, 15, 3},
        {position[1], position[2] + 20, position[3]},
        MATERIALS.NEON,
        COLORS.EMERGENCY_RED
    )
    
    -- Add surface GUI for EXIT text
    local sign_gui = Instance.new("SurfaceGui")
    sign_gui.Parent = exit_sign
    sign_gui.Face = Enum.NormalId.Front
    
    local exit_label = Instance.new("TextLabel")
    exit_label.Parent = sign_gui
    exit_label.Size = UDim2.new(1, 0, 1, 0)
    exit_label.BackgroundTransparency = 1
    exit_label.Text = "EXIT"
    exit_label.TextColor3 = Color3.fromRGB(255, 255, 255)
    exit_label.TextScaled = true
    exit_label.Font = Enum.Font.SourceSansBold
    
    table.insert(emergency_parts, housing)
    table.insert(emergency_parts, emergency_light)
    table.insert(emergency_parts, exit_sign)
    
    return emergency_parts
end

function LightingSystem.addStrobeEffect(light_part, light)
    local original_transparency = light_part.Transparency
    local original_brightness = light.Brightness
    
    local function strobe()
        while true do
            -- Flash on
            light_part.Transparency = 0
            light.Brightness = original_brightness
            wait(0.1)
            
            -- Flash off
            light_part.Transparency = 0.8
            light.Brightness = 0
            wait(0.9)
        end
    end
    
    spawn(strobe)
end

-- ===== PORTAL LIGHTING =====

function LightingSystem.createPortalLighting(position, portal_color, intensity)
    local portal_parts = {}
    intensity = intensity or LIGHTING_CONFIG.PORTAL_INTENSITY
    
    -- Portal ring glow
    local portal_glow = LightingSystem.createBasePart(
        "PortalGlow",
        {80, 80, 5},
        position,
        MATERIALS.NEON,
        portal_color
    )
    portal_glow.Shape = Enum.PartType.Cylinder
    portal_glow.Transparency = 0.3
    
    -- Portal center
    local portal_center = LightingSystem.createBasePart(
        "PortalCenter",
        {60, 60, 2},
        {position[1], position[2], position[3] + 1},
        MATERIALS.NEON,
        portal_color
    )
    portal_center.Shape = Enum.PartType.Cylinder
    portal_center.Transparency = 0.7
    
    -- Portal light source
    local portal_light = LightingSystem.createLight("PointLight", portal_glow, {
        Brightness = intensity,
        Color = portal_color,
        Range = 150,
        Shadows = false
    })
    
    -- Portal particles
    LightingSystem.addPortalParticles(portal_center, portal_color)
    
    -- Portal energy fluctuation
    LightingSystem.addPortalFluctuation(portal_glow, portal_light, intensity)
    
    table.insert(portal_parts, portal_glow)
    table.insert(portal_parts, portal_center)
    
    return portal_parts
end

function LightingSystem.addPortalParticles(portal_part, portal_color)
    local attachment = Instance.new("Attachment")
    attachment.Parent = portal_part
    
    local particle_emitter = Instance.new("ParticleEmitter")
    particle_emitter.Parent = attachment
    
    particle_emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particle_emitter.Color = ColorSequence.new(portal_color)
    particle_emitter.Size = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.5, 1),
        NumberSequenceKeypoint.new(1, 0)
    }
    particle_emitter.Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.8, 0.5),
        NumberSequenceKeypoint.new(1, 1)
    }
    particle_emitter.Lifetime = NumberRange.new(1, 3)
    particle_emitter.Rate = 50
    particle_emitter.SpreadAngle = Vector2.new(360, 360)
    particle_emitter.Speed = NumberRange.new(2, 10)
    particle_emitter.Drag = 5
end

function LightingSystem.addPortalFluctuation(portal_part, light, base_intensity)
    local function fluctuate()
        while true do
            local fluctuation = math.sin(tick() * 2) * 0.3 + 1
            light.Brightness = base_intensity * fluctuation
            portal_part.Transparency = 0.3 + (fluctuation - 1) * 0.2
            wait(0.1)
        end
    end
    
    spawn(fluctuate)
end

-- ===== GLADOS CHAMBER LIGHTING =====

function LightingSystem.createGLaDOSLighting(chamber_position)
    local glados_parts = {}
    
    -- Dramatic overhead lighting
    local overhead_light = LightingSystem.createBasePart(
        "GLaDOSOverheadLight",
        {200, 20, 200},
        {chamber_position[1], chamber_position[2] + 180, chamber_position[3]},
        MATERIALS.NEON,
        COLORS.GLADOS_GLOW
    )
    overhead_light.Transparency = 0.8
    
    local overhead_spot = LightingSystem.createLight("SpotLight", overhead_light, {
        Brightness = 3.0,
        Color = LIGHTING_CONFIG.GLADOS_DRAMATIC_COLOR,
        Range = 400,
        Angle = 45,
        Face = Enum.NormalId.Bottom,
        Shadows = true
    })
    
    -- GLaDOS eye lighting
    local eye_light = LightingSystem.createBasePart(
        "GLaDOSEyeLight",
        {15, 15, 15},
        {chamber_position[1], chamber_position[2] + 50, chamber_position[3]},
        MATERIALS.NEON,
        COLORS.APERTURE_YELLOW
    )
    eye_light.Shape = Enum.PartType.Ball
    
    local eye_point_light = LightingSystem.createLight("PointLight", eye_light, {
        Brightness = 2.0,
        Color = COLORS.APERTURE_YELLOW,
        Range = 100,
        Shadows = false
    })
    
    -- Suspension cable lighting
    for i = 1, 8 do
        local angle = (i - 1) * 45
        local cable_x = chamber_position[1] + math.cos(math.rad(angle)) * 100
        local cable_z = chamber_position[3] + math.sin(math.rad(angle)) * 100
        
        local cable_light = LightingSystem.createBasePart(
            "GLaDOSCableLight_" .. i,
            {5, 200, 5},
            {cable_x, chamber_position[2] + 100, cable_z},
            MATERIALS.NEON,
            COLORS.APERTURE_YELLOW
        )
        cable_light.Transparency = 0.5
        
        local cable_point_light = LightingSystem.createLight("PointLight", cable_light, {
            Brightness = 1.0,
            Color = COLORS.APERTURE_YELLOW,
            Range = 60,
            Shadows = false
        })
        
        table.insert(glados_parts, cable_light)
    end
    
    -- Add dramatic pulsing effect
    LightingSystem.addDramaticPulsing(overhead_light, overhead_spot, eye_light, eye_point_light)
    
    table.insert(glados_parts, overhead_light)
    table.insert(glados_parts, eye_light)
    
    return glados_parts
end

function LightingSystem.addDramaticPulsing(overhead_part, overhead_light, eye_part, eye_light)
    local function pulse()
        while true do
            local pulse_factor = (math.sin(tick() * 0.5) + 1) / 2 -- 0 to 1
            
            overhead_light.Brightness = 2.0 + pulse_factor * 2.0
            eye_light.Brightness = 1.5 + pulse_factor * 1.0
            
            overhead_part.Transparency = 0.6 + pulse_factor * 0.3
            eye_part.Transparency = 0.1 + pulse_factor * 0.2
            
            wait(0.1)
        end
    end
    
    spawn(pulse)
end

-- ===== INDUSTRIAL LIGHTING =====

function LightingSystem.createIndustrialLighting(position, coverage_area)
    local industrial_parts = {}
    coverage_area = coverage_area or {200, 200} -- width, length
    
    -- Industrial flood lights
    local flood_count_x = math.ceil(coverage_area[1] / 100)
    local flood_count_z = math.ceil(coverage_area[2] / 100)
    
    for x = 1, flood_count_x do
        for z = 1, flood_count_z do
            local flood_x = position[1] - coverage_area[1]/2 + (x - 0.5) * (coverage_area[1] / flood_count_x)
            local flood_z = position[3] - coverage_area[2]/2 + (z - 0.5) * (coverage_area[2] / flood_count_z)
            
            -- Flood light housing
            local flood_housing = LightingSystem.createBasePart(
                "IndustrialFloodHousing_" .. x .. "_" .. z,
                {30, 20, 25},
                {flood_x, position[2] + 150, flood_z},
                MATERIALS.METAL,
                Color3.fromRGB(100, 100, 100)
            )
            
            -- Flood light
            local flood_light = LightingSystem.createBasePart(
                "IndustrialFloodLight_" .. x .. "_" .. z,
                {25, 15, 20},
                {flood_x, position[2] + 145, flood_z},
                MATERIALS.NEON,
                COLORS.WARM_INDUSTRIAL
            )
            
            local spot_light = LightingSystem.createLight("SpotLight", flood_light, {
                Brightness = LIGHTING_CONFIG.INDUSTRIAL_BRIGHTNESS,
                Color = LIGHTING_CONFIG.INDUSTRIAL_WARM_COLOR,
                Range = 200,
                Angle = 90,
                Face = Enum.NormalId.Bottom,
                Shadows = true
            })
            
            -- Support pole
            local support_pole = LightingSystem.createBasePart(
                "FloodLightPole_" .. x .. "_" .. z,
                {5, 150, 5},
                {flood_x, position[2] + 75, flood_z},
                MATERIALS.METAL,
                Color3.fromRGB(80, 80, 80)
            )
            support_pole.Shape = Enum.PartType.Cylinder
            
            table.insert(industrial_parts, flood_housing)
            table.insert(industrial_parts, flood_light)
            table.insert(industrial_parts, support_pole)
        end
    end
    
    return industrial_parts
end

-- ===== FACILITY INTEGRATION =====

function LightingSystem.setupLevelLighting(level_name, level_position, level_size)
    local lighting_model = Instance.new("Model")
    lighting_model.Name = "LightingSystem_" .. level_name
    lighting_model.Parent = workspace
    
    print("💡 Installing lighting for level: " .. level_name)
    
    if level_name:find("Testing") then
        -- Test chamber fluorescent lighting
        local fixture_count = math.ceil(level_size[1] / 120)
        for i = 1, fixture_count do
            local fixture_x = level_position[1] - level_size[1]/2 + (i - 0.5) * (level_size[1] / fixture_count)
            local fixture_parts = LightingSystem.createFluorescentFixture(
                {fixture_x, level_position[2] + level_size[2]/2 - 20, level_position[3]},
                100,
                "horizontal"
            )
            for _, part in ipairs(fixture_parts) do
                part.Parent = lighting_model
            end
        end
        
        -- Emergency lighting
        local emergency_parts = LightingSystem.createEmergencyLighting(
            {level_position[1], level_position[2] + level_size[2]/2 - 30, level_position[3] + level_size[3]/2 - 20}
        )
        for _, part in ipairs(emergency_parts) do
            part.Parent = lighting_model
        end
        
    elseif level_name:find("Industrial") then
        -- Industrial area lighting
        local industrial_parts = LightingSystem.createIndustrialLighting(
            level_position,
            {level_size[1], level_size[3]}
        )
        for _, part in ipairs(industrial_parts) do
            part.Parent = lighting_model
        end
        
    elseif level_name:find("GLaDOS") then
        -- GLaDOS chamber dramatic lighting
        local glados_parts = LightingSystem.createGLaDOSLighting(level_position)
        for _, part in ipairs(glados_parts) do
            part.Parent = lighting_model
        end
        
        -- Portal lighting (orange and blue)
        local orange_portal = LightingSystem.createPortalLighting(
            {level_position[1] - 200, level_position[2], level_position[3] + 200},
            COLORS.PORTAL_ORANGE
        )
        for _, part in ipairs(orange_portal) do
            part.Parent = lighting_model
        end
        
        local blue_portal = LightingSystem.createPortalLighting(
            {level_position[1] + 200, level_position[2], level_position[3] - 200},
            COLORS.PORTAL_BLUE
        )
        for _, part in ipairs(blue_portal) do
            part.Parent = lighting_model
        end
        
    else
        -- Default administrative/reception lighting
        local fixture_count = math.ceil(level_size[1] / 150)
        for i = 1, fixture_count do
            local fixture_x = level_position[1] - level_size[1]/2 + (i - 0.5) * (level_size[1] / fixture_count)
            local fixture_parts = LightingSystem.createFluorescentFixture(
                {fixture_x, level_position[2] + level_size[2]/2 - 25, level_position[3]},
                120,
                "horizontal"
            )
            for _, part in ipairs(fixture_parts) do
                part.Parent = lighting_model
            end
        end
    end
    
    print("✅ Lighting system installed for level: " .. level_name)
    return lighting_model
end

return LightingSystem