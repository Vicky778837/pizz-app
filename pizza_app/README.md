# Pizza Order Management

A simple Ruby on Rails application that provides an overview of pizza orders for a restaurant. Orders are listed with their items, modifiers, applicable promotion/discount codes, and a calculated total price. Orders can be marked as completed, which removes them from the list.

This is an implementation of the [Quinfy Rails Coding Challenge](../README.md).

## Screenshot

The UI is modeled after the reference wireframe at [`../images/orders_wireframe.png`](../images/orders_wireframe.png).

## Tech stack

- **Ruby** 3.2.2
- **Rails** 8.1
- **SQLite3** (zero-config; the database file lives in `storage/`)
- **Importmap + Turbo + Stimulus** (Rails 8 defaults)
- **Propshaft** (asset pipeline)

## Project layout

```
pizza_app/
├── app/
│   ├── controllers/orders_controller.rb     # index + update (mark complete)
│   ├── models/order.rb                      # Order model with open_orders scope
│   ├── services/price_calculator.rb         # Price + promotion + discount logic
│   └── views/orders/
│       ├── index.html.erb                   # Orders list page
│       └── _order.html.erb                  # Single order partial
├── config/
│   ├── initializers/pizza_config.rb         # Loads ../data/config.yml at boot
│   └── routes.rb
├── db/
│   ├── migrate/                             # Orders table schema
│   └── seeds.rb                             # Imports ../data/orders.json
└── README.md
```

The application reads its data from the parent folder:

- [`../data/orders.json`](../data/orders.json) — sample orders loaded by `db:seed`
- [`../data/config.yml`](../data/config.yml) — pizza prices, size multipliers, ingredients, promotions, and discounts (loaded once at application boot)

## Setup

Make sure Ruby 3.2.2 and Bundler are available, then:

```bash
cd pizza_app
bundle install
bin/rails db:create db:migrate db:seed
```

The seed step prints `Seeded 3 orders.` on success.

## Running the application

```bash
bin/rails server
```

Open [http://localhost:3000](http://localhost:3000) in your browser. You should see three open orders matching the reference wireframe.

To stop a daemonized server:

```bash
kill $(cat tmp/pids/server.pid)
```

To reset the database (drop, recreate, migrate, re-seed):

```bash
bin/rails db:reset
```

## Features

### Listing orders

`GET /` renders all orders whose state is `OPEN`, ordered by their original creation timestamp. Each card shows the order ID, creation date, promotion and discount codes, line items (with size and any added/removed ingredients), the computed total price in euros, and a **Complete** button.

### Completing an order

The **Complete** button submits a `PATCH /orders/:id` request. The controller flips the order's `state` to `COMPLETED`, after which the order no longer appears in the listing. The list is filtered by the `Order.open_orders` scope, so completed orders are permanently hidden until the database is reset.

### Total price calculation

All price logic lives in [`app/services/price_calculator.rb`](app/services/price_calculator.rb) and uses `BigDecimal` to avoid floating-point rounding errors.

The total for an order is computed as:

1. **Item base price**: `pizza_price × size_multiplier`
2. **Added ingredients**: `ingredient_price × size_multiplier` per extra
3. **Omitted ingredients**: do not change the price
4. **Promotion codes**: each code targets a pizza+size combination with a `from/to` ratio (e.g., `2FOR1` means every 2 small salami pizzas cost the price of 1). The cheapest base prices among matching items are subtracted. Extras on free pizzas are still charged. A single code can be applied multiple times to one order.
5. **Discount code**: reduces the post-promotion subtotal by a percentage.
6. The result is rounded to two decimal places.

#### Worked example (third seeded order)

Five Salami pizzas with `2FOR1` and `SAVE5`:

| Item | Calculation | Subtotal |
|---|---|---|
| Salami Medium + Onion | 6×1 + 1×1 | 7.00 |
| 4× Salami Small (2 free via 2FOR1) | 2 × (6×0.7) | 8.40 |
| + Olives on one Small | 2.5×0.7 | 1.75 |
| **Subtotal** | | **17.15** |
| SAVE5 (−5%) | 17.15 × 0.95 | **16.29 €** |

## Verifying the implementation

After seeding, the three sample orders should show the following totals (which match the wireframe):

| Order ID prefix | Expected total |
|---|---|
| `316c6832` | 10.40 € |
| `f40d59d0` | 25.15 € |
| `9232679d` | 16.29 € |

You can verify them from the console without starting the server:

```bash
bin/rails runner 'Order.open_orders.each { |o| puts "#{o.external_id[0..7]} => #{format("%.2f", o.total_price)}€" }'
```

## Configuration reference

`config/initializers/pizza_config.rb` reads `../data/config.yml` once at boot and exposes it as `Rails.application.config.pizza`. Editing `config.yml` requires a server restart for the new prices to take effect.

The shape of the config is:

```yaml
size_multipliers:   { Small: 0.7, Medium: 1, Large: 1.3 }
pizzas:             { Margherita: 5, Salami: 6, Tonno: 8 }
ingredients:        { Onions: 1, Cheese: 2, Olives: 2.5 }
promotions:
  2FOR1: { target: Salami, target_size: Small, from: 2, to: 1 }
discounts:
  SAVE5: { deduction_in_percent: 5 }
```
