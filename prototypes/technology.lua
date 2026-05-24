local technology = table.deepcopy(data.raw["technology"]["circuit-network"])

technology.name = "Navigator"
technology.localised_name = {"", "Navigator"}
technology.effects = {
    {type = "unlock-recipe", recipe = "Navigator"}
}
technology.unit = {
    count = 500,
    ingredients = {{"space-science-pack", 1}},
    time = 30
}
technology.prerequisites = {"space-science-pack"}
technology.order = "a-d-d"
technology.icons = {
    {
        icon = "__Navigator__/graphics/icons/compass.png",
        icon_size = 512
    }
}

data:extend({technology})
