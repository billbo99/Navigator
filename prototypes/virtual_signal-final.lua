local planets = {}
for _, planet in pairs(data.raw["planet"]) do
    if planet.name then
        planets[planet.name] = {
            icon = planet.icon,
            localised_name = 'space-location-name.' .. planet.name,
        }
    end
end

for _, space_location in pairs(data.raw["space-location"]) do
    if space_location.name then
        planets[space_location.name] = {
            icon = space_location.icon,
            localised_name = 'space-location-name.' .. space_location.name
        }
    end
end

for _, space_connection in pairs(data.raw["space-connection"]) do
    if space_connection.name and space_connection.length then
        _from = space_connection.from
        _to = space_connection.to
        _reverse_from = _to
        _reverse_to = _from

        data:extend({
            {
                type = "virtual-signal",
                name = "navigator-distance-" .. space_connection.name,
                icons = {
                    { icon=planets[_to].icon, icon_size=64, scale=0.333, shift={6,6} },
                    { icon=planets[_from].icon, icon_size=64, scale=0.333, shift={-6,-6} },
                    { icon="__Navigator__/graphics/icons/direction.png", icon_size=64}
                },
                localised_name = {"Navigator.direction", {planets[_from].localised_name}, {planets[_to].localised_name}},
                subgroup = "distance",
                order = space_connection.order .. "a"
            },
            {
                type = "virtual-signal",
                name = "navigator-distance-" .. _reverse_from .. "-" .. _reverse_to,
                icons = {
                    { icon=planets[_reverse_to].icon, icon_size=64, scale=0.333, shift={6,6} },
                    { icon=planets[_reverse_from].icon, icon_size=64, scale=0.333, shift={-6,-6} },
                    { icon="__Navigator__/graphics/icons/direction.png", icon_size=64}
                },
                localised_name = {"Navigator.direction", {planets[_reverse_from].localised_name}, {planets[_reverse_to].localised_name}},
                subgroup = "distance",
                order = space_connection.order .. "b"
            }

        })
    end
end