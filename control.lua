-- define some aliastes for wire connector IDs to make the blueprint definition more readable
local _cg = defines.wire_connector_id.circuit_green
local _cog = defines.wire_connector_id.combinator_output_green
local _cr = defines.wire_connector_id.circuit_red
local _cor = defines.wire_connector_id.combinator_output_red

local function starts_with(str, start)
    return str:sub(1, #start) == start
end

local function log_debug(message)
    if settings.global["navigator-debug"].value then
        game.print("[DEBUG] " .. message)
    end
end

-- Validate and extract signals from a combinator
local function get_signals_from_combinator(combinator)
    if not combinator.valid then
        return {}
    end

    local red_network = combinator.get_circuit_network(defines.wire_connector_id.combinator_input_red)
    local green_network = combinator.get_circuit_network(defines.wire_connector_id.combinator_input_green)

    local signals = {}
    if red_network and red_network.signals then
        for _, signal in ipairs(red_network.signals) do
            table.insert(signals, signal)
        end
    end
    if green_network and green_network.signals then
        for _, signal in ipairs(green_network.signals) do
            table.insert(signals, signal)
        end
    end

    return signals
end

local function workout_distance(platform)
    if not platform or not platform.valid then
        return 0
    end

    local distance = 0
    local _from = nil
    local _to = nil

    if platform.space_connection and platform.space_connection.valid then
        local space_connection_from = platform.space_connection.from
        local space_connection_to = platform.space_connection.to
        local current_record = platform.schedule.records[platform.schedule.current]
        if current_record and current_record.station then
            if current_record.station == space_connection_to.name then
                -- outbound flight
                distance = math.floor(platform.space_connection.length * platform.distance)
                _from = space_connection_from
                _to = space_connection_to
            else
                -- return flight
                distance = math.floor(platform.space_connection.length * (1 - platform.distance))
                _from = space_connection_to
                _to = space_connection_from
            end
        end
    end

    return distance, _from, _to
end

local function update_platform_distance(combinator)
    local platform = combinator.surface.platform
    if not platform or not platform.valid then
        return
    end

    local distance, _from, _to = workout_distance(platform)
    local section = combinator.get_control_behavior().get_section(1)
    section.clear_slot(1)
    section.clear_slot(2)

    local slot_filter = { value = { name = "signal-navigator-distance", type = "virtual", quality = "normal", comparator = "=" }, min = distance }
    section.set_slot(1, slot_filter)

    if not _from or not _to then
        return
    end

    local space_connection_signal_name = "navigator-distance-" .. _from.name .. "-" .. _to.name
    local space_connection_signal = { name = space_connection_signal_name, type = "virtual", quality = "normal", comparator = "=" }
    local slot_filter_2 = { value = space_connection_signal, min = distance }
    section.set_slot(2, slot_filter_2)

end

local function process_navigator_combinator(unit_number, combinator_data)
    if combinator_data.name ~= "Navigator" then
        return
    end
    local entity = combinator_data.entity
    local platform = entity.surface.platform

    if not entity or not entity.valid then
        storage.combinators[unit_number] = nil
    else
        update_platform_distance(entity)

        local signals = get_signals_from_combinator(entity)
        local max_space_location_signal = {signal={type=nil, name=nil}, count=0}
        if #signals > 0 then
            for _, signal in ipairs(signals) do
                if signal.signal and signal.signal.type == "space-location" then
                    if signal.count > max_space_location_signal.count then
                        max_space_location_signal = signal
                    end
                end
                log_debug("Signal: " .. signal.signal.name .. " = " .. signal.count)
            end
            if max_space_location_signal.signal.name then
                log_debug("Max space-location signal: " .. max_space_location_signal.signal.name)
                local schedule = platform.get_schedule()
                local records = schedule.get_records()

                local current_record = records[schedule.current]
                if current_record and current_record.station and current_record.station == max_space_location_signal.signal.name then
                    log_debug("Already going to desired destination.")
                else
                    log_debug("Need to divert platform to: " .. max_space_location_signal.signal.name)
                    local flag = true
                    local divert_record_index = schedule.current
                    for i, record in pairs(records) do
                        if record.station and record.station == max_space_location_signal.signal.name then
                            flag = false
                            divert_record_index = i
                            break
                        end
                    end
                    if flag then
                        schedule.add_record({station = max_space_location_signal.signal.name, temporary = true, index={schedule_index=schedule.current}})
                        log_debug("Added temporary schedule record for station: " .. max_space_location_signal.signal.name)
                    end
                    schedule.go_to_station(divert_record_index)
                end
            end
        end
    end
end

local function process_combinators()
    if not storage.combinators then
        log_debug("storage.combinators is nil. Skipping processing.")
        return
    end

    for unit_number, combinator_data in pairs(storage.combinators) do
        if not combinator_data or not combinator_data.position or not combinator_data.surface then
            storage.combinators[unit_number] = nil
        else
            process_navigator_combinator(unit_number, combinator_data)
        end
    end
end

-- Handle combinator placement
local function on_built(event)
    local entity = event.created_entity or event.entity
    if not entity or entity.name ~= "Navigator" then return end

    storage.combinators = storage.combinators or {}
    storage.combinators[entity.unit_number] = {
        position = entity.position,
        surface = entity.surface.name,
        name = entity.name,
        entity = entity,
    }
    entity.operable = false
    log_debug("Added combinator with unit number: " .. entity.unit_number)
end

-- Handle combinator removal
local function on_destroy(event)
    local entity = event.entity
    if not entity or entity.name ~= "Navigator" then return end

    if storage.combinators then
        storage.combinators[entity.unit_number] = nil
        log_debug("Removed combinator with unit number: " .. entity.unit_number)
    end
end

-- Initialize storage
local function on_init()
    storage.combinators = storage.combinators or {}
    log_debug("Initialized mod storage.")
end

-- Reload storage on game load
local function on_load()
    -- Ensure event handlers are registered again on load
    script.on_event(defines.events.on_built_entity, on_built)
    script.on_event(defines.events.on_robot_built_entity, on_built)
    script.on_event(defines.events.script_raised_built, on_built)
    script.on_event(defines.events.script_raised_revive, on_built)
    script.on_event(defines.events.on_entity_died, on_destroy)
    script.on_event(defines.events.on_pre_player_mined_item, on_destroy)
    script.on_event(defines.events.on_robot_pre_mined, on_destroy)
    script.on_event(defines.events.script_raised_destroy, on_destroy)
    script.on_nth_tick(settings.startup["navigator-polling-tick"].value, process_combinators)
end


-- Register events
script.on_event(defines.events.on_built_entity, on_built)
script.on_event(defines.events.on_robot_built_entity, on_built)
script.on_event(defines.events.script_raised_built, on_built)
script.on_event(defines.events.script_raised_revive, on_built)
script.on_event(defines.events.on_entity_died, on_destroy)
script.on_event(defines.events.on_pre_player_mined_item, on_destroy)
script.on_event(defines.events.on_robot_pre_mined, on_destroy)
script.on_event(defines.events.script_raised_destroy, on_destroy)
script.on_nth_tick(settings.startup["navigator-polling-tick"].value, process_combinators)

script.on_init(on_init)
script.on_load(on_load)