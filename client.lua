local currentMode = "Eco" 
local fuelConsumptionRate = 0.5 

-- UI Configuration
local modeColors = {
    ["Eco"]    = {r = 50, g = 255, b = 50},  
    ["Sport"]  = {r = 255, g = 50, b = 50},   
    ["No TCS"] = {r = 255, g = 165, b = 0}    
}

-- Fuel Helpers (ND & Legacy)
function UpdateFuel(veh, amount)
    if GetResourceState('nd-fuel') == 'started' then
        exports['nd-fuel']:SetFuel(veh, amount)
    elseif GetResourceState('LegacyFuel') == 'started' then
        exports['LegacyFuel']:SetFuel(veh, amount)
    else
        SetVehicleFuelLevel(veh, amount)
    end
end

function GetFuelLevel(veh)
    if GetResourceState('nd-fuel') == 'started' then
        return exports['nd-fuel']:GetFuel(veh)
    elseif GetResourceState('LegacyFuel') == 'started' then
        return exports['LegacyFuel']:GetFuel(veh)
    else
        return GetVehicleFuelLevel(veh)
    end
end

-- The Physics Function
function SetDriveMode(mode)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if not DoesEntityExist(vehicle) or GetPedInVehicleSeat(vehicle, -1) ~= ped then return end

    currentMode = mode

    if mode == "Eco" then
        fuelConsumptionRate = 0.4
        -- Low Horsepower & Short Shifting
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", 0.22)
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fDriveInertia", 0.5)
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveGears", 5.0)
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fDriveMaxFlatVel", 120.0) 

    elseif mode == "Sport" then
        fuelConsumptionRate = 1.0 
        -- High RPM & Aggressive Torque
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", 0.48) -- Higher HP
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fDriveInertia", 1.5)       -- Revs up faster
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveGears", 6.0)  -- Extra gear feel
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fDriveMaxFlatVel", 240.0)  -- Higher Top Speed
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveMax", 2.8)

    elseif mode == "No TCS" then
        fuelConsumptionRate = 1.2 
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", 0.55)
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fDriveInertia", 2.0)       -- Instant Redline
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveMax", 1.6)
    end
    
    -- Engine sound refresh: Force the car to realize handling changed
    ModifyVehicleTopSpeed(vehicle, 1.0)
    PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
end

-- Key Mappings
RegisterCommand('modeEco', function() SetDriveMode("Eco") end, false)
RegisterCommand('modeSport', function() SetDriveMode("Sport") end, false)
RegisterCommand('modeNoTCS', function() SetDriveMode("No TCS") end, false)
RegisterKeyMapping('modeEco', 'Drive Mode: Eco', 'keyboard', '1')
RegisterKeyMapping('modeSport', 'Drive Mode: Sport', 'keyboard', '2')
RegisterKeyMapping('modeNoTCS', 'Drive Mode: No TCS', 'keyboard', '3')

-- Main Loop
Citizen.CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if IsPedInAnyVehicle(ped, false) and GetPedInVehicleSeat(vehicle, -1) == ped then
            sleep = 0
            DrawText2D(0.165, 0.78, 0.45, "MODE: " .. currentMode, modeColors[currentMode].r, modeColors[currentMode].g, modeColors[currentMode].b)

            -- High RPM Logic: If in Sport, keep the engine revving higher before shifting
            if currentMode == "Sport" then
                local rpm = GetVehicleCurrentRpm(vehicle)
                if rpm > 0.9 then
                    -- Slightly boost torque at redline
                    SetVehicleCheatPowerIncrease(vehicle, 1.2)
                end
            else
                SetVehicleCheatPowerIncrease(vehicle, 1.0)
            end

            -- Dynamic Fuel Logic
            if IsControlPressed(0, 71) then 
                local rpm = GetVehicleCurrentRpm(vehicle)
                local speed = GetEntitySpeed(vehicle)
                if rpm > 0.3 then
                    local currentFuel = GetFuelLevel(vehicle)
                    local dynamicDrain = (rpm * 0.0003) * (speed * 0.04) * fuelConsumptionRate
                    UpdateFuel(vehicle, currentFuel - dynamicDrain)
                end
            end
        else
            currentMode = "Eco"
        end
        Citizen.Wait(sleep)
    end
end)

function DrawText2D(x, y, scale, text, r, g, b)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(r, g, b, 255)
    SetTextOutline()
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end