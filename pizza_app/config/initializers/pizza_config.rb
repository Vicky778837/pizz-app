require "yaml"

config_path = Rails.root.join("..", "data", "config.yml")
raw = YAML.safe_load_file(config_path, permitted_classes: [Symbol], aliases: true)

Rails.application.config.pizza = {
  size_multipliers: raw.fetch("size_multipliers"),
  pizzas: raw.fetch("pizzas"),
  ingredients: raw.fetch("ingredients"),
  promotions: raw.fetch("promotions") || {},
  discounts: raw.fetch("discounts") || {}
}.freeze
