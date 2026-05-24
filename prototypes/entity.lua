local combinator = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"])
combinator.name = "Navigator"
combinator.localised_name = { "", "Navigator" }
combinator.minable = { mining_time = 0.1, result = combinator.name }
combinator.item_slot_count = 1
combinator.icon = data.raw["constant-combinator"]["constant-combinator"].icon
combinator.icon_size = data.raw["constant-combinator"]["constant-combinator"].icon_size
combinator.tint = { r = 1, g = 1, b = 0, a = 1.0 }
combinator.control_behavior = nil
combinator.sprites.north.layers[1].tint = combinator.tint
combinator.sprites.east.layers[1].tint = combinator.tint
combinator.sprites.south.layers[1].tint = combinator.tint
combinator.sprites.west.layers[1].tint = combinator.tint
combinator.surface_conditions = {{ property = "gravity", max=0, min=0 }}

data:extend({ combinator })
