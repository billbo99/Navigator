local recipe = table.deepcopy(data.raw["recipe"]["constant-combinator"])

recipe.name = "Navigator"
recipe.enabled = false
recipe.ingredients = {
    {type = "item", name = "electronic-circuit", amount = 5},
    {type = "item", name = "iron-plate", amount = 2}
}
recipe.results = {
    {type = "item", name = recipe.name, amount = 1}
}
recipe.localised_name = {"", "Navigator"}

data:extend({ recipe })
