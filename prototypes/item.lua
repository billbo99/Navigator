local item = table.deepcopy(data.raw["item"]["constant-combinator"])

item.name = "Navigator"
item.place_result = item.name
item.order = "z[" .. item.name .. "]"
item.icons = {
    {
        icon = data.raw["constant-combinator"]["constant-combinator"].icon,
        icon_size = data.raw["constant-combinator"]["constant-combinator"].icon_size,
        tint = { r = 1, g = 1, b = 0, a = 1.0 },
        icon_mipmaps = 4
    },
}

data:extend({item})
