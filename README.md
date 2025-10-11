# Menu App

A Ruby on Rails API for managing restaurants, menus, and menu items.
Supports multiple menus per restaurant, with menu-specific pricing for items.

## Overview

- Multiple menus per restaurant (e.g., lunch, dinner)
- Same item name allowed across menus with different prices
- Unique constraint prevents duplicate items within the same menu
- RESTful API with complete model validations and associations
- JSON import for bulk data creation (create-only behavior)
- Full RSpec test coverage

## Models & Relationships

- **Restaurant** – has many menus (dependent destroy)
- **Menu** – belongs to a restaurant; has many menu items
- **MenuItem** – belongs to a menu; unique per `[menu_id, name]`

### Database Schema
```
restaurants
  id, name, timestamps

menus
  id, restaurant_id, name, timestamps

menu_items
  id, menu_id, name, description, price, timestamps
  UNIQUE (menu_id, name)
```

## Setup

```bash
bundle install
rails db:create db:migrate
rails s
```
App runs at: [http://localhost:3000](http://localhost:3000)

### Tests
```bash
bundle exec rspec
```
Coverage report: `coverage/index.html`
<img width="1440" height="auto" alt="image" src="https://github.com/user-attachments/assets/04a5c887-8a2a-43aa-b474-009f278d1304" />

## Available API Endpoints

### Restaurants
- `GET /restaurants` - List all restaurants
- `GET /restaurants/:id` - View a specific restaurant
- `POST /restaurants` - Create a new restaurant
- `PATCH/PUT /restaurants/:id` - Update a restaurant
- `DELETE /restaurants/:id` - Delete a restaurant

### Menus (Nested under Restaurants)
- `GET /restaurants/:restaurant_id/menus` - List all menus for a restaurant
- `GET /restaurants/:restaurant_id/menus/:id` - Show a specific menu 
- `POST /restaurants/:restaurant_id/menus` - Create a new menu in a restaurant
- `PATCH/PUT /restaurants/:restaurant_id/menus/:id` - Update a menu
- `DELETE /restaurants/:restaurant_id/menus/:id` - Delete a menu

### Menu Items
- `GET /menu_items` - List all menu items with their menu information
- `GET /menu_items/:id` - Show details of a specific menu item
- `POST /menu_items` - Create a new menu item (requires menu_id)
- `PATCH/PUT /menu_items/:id` - Update an existing menu item
- `DELETE /menu_items/:id` - Delete a menu item

## JSON Import

Import restaurants, menus, and items via JSON file:

```bash
curl -X POST -F "file=@restaurant_data.json" http://localhost:3000/import
```

### JSON Format

The JSON file must follow this format:

```json
{
    "restaurants": [
        {
            "name": "Poppo's Cafe",
            "menus": [
                {
                    "name": "lunch",
                    "menu_items": [
                        {
                            "name": "Burger",
                            "price": 9.00
                        },
                        {
                            "name": "Small Salad",
                            "price": 5.00
                        }
                    ]
                },
                {
                    "name": "dinner",
                    "menu_items": [
                        {
                            "name": "Burger",
                            "price": 15.00
                        },
                        {
                            "name": "Large Salad",
                            "price": 8.00
                        }
                    ]
                }
            ]
        },
        {
            "name": "Casa del Poppo",
            "menus": [
                {
                    "name": "lunch",
                    "dishes": [
                        {
                            "name": "Chicken Wings",
                            "price": 9.00
                        },
                        {
                            "name": "Burger",
                            "price": 9.00
                        },
                        {
                            "name": "Chicken Wings",
                            "price": 9.00
                        }
                    ]
                },
                {
                    "name": "dinner",
                    "dishes": [
                        {
                            "name": "Mega \"Burger\"",
                            "price": 22.00
                        },
                        {
                            "name": "Lobster Mac & Cheese",
                            "price": 31.00
                        }
                    ]
                }
            ]
        }
    ]
}
```

### Import Rules
- Creates new records; no updates or deletions
- Detects duplicates within the same menu
- Supports both `menu_items` and `dishes` keys
- Logs all imported and skipped entries

### API Response

The API will return a JSON response with:

```json
{"success":true,
"logs":
[
    "Restaurant: Poppo's Cafe imported.",
    "Menu: lunch imported.",
    "MenuItem: Burger added to Menu lunch.",
    "MenuItem: Small Salad added to Menu lunch.",
    "Menu: dinner imported.",
    "MenuItem: Burger added to Menu dinner.",
    "MenuItem: Large Salad added to Menu dinner.",
    "Restaurant: Casa del Poppo imported.",
    "Menu: lunch imported.",
    "MenuItem: Chicken Wings added to Menu lunch.",
    "MenuItem: Burger added to Menu lunch.",
    "MenuItem: Chicken Wings already exists in Menu lunch.",
    "Menu: dinner imported.",
    "MenuItem: Mega \"Burger\" added to Menu dinner.",
    "MenuItem: Lobster Mac & Cheese added to Menu dinner."
    ]}
```

## Implementation Notes

- Direct menu–item relationship (no join table)
- Database-level integrity via unique indexes and foreign keys
- Import operations are create-only to preserve data consistency
- Distinct “Burger” items across menus reflect independent pricing contexts

