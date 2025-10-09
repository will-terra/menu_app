# Menu App

A restaurant menu management application that allows creating restaurants with multiple menus and menu items. This application demonstrates a robust Rails API with proper model associations, validations, and comprehensive test coverage.

## Features

- Restaurant management with multiple menus
- Menu items that can appear on multiple menus
- Smart name normalization to prevent duplicate menu items
- RESTful API endpoints for all resources
- Comprehensive test coverage

## Models and Associations

- **Restaurant**: Has many menus with cascade deletion
- **Menu**: Belongs to a restaurant and has many menu items through menu entries
- **MenuItem**: Has many menu entries and belongs to many menus
- **MenuEntry**: Join table that connects menu items with menus

## Getting Started

### Ruby version
- Ruby 3.2.0 or higher

### System dependencies
- Rails 7.0 or higher
- PostgreSQL database

### Configuration
Run the following command to install all required gems:
```bash
bundle install
```

### Database creation
Create the database with:
```bash
rails db:create
```

### Database initialization
Set up the database schema with migrations:
```bash
rails db:migrate
```

### How to run the test suite
Run the tests with:
```bash
bundle exec rspec
```

You can view the test coverage report by opening:
```
coverage/index.html
```
in your browser.

### Running the application
Start the Rails server with:
```bash
rails s
```
By default, the application will be available at http://localhost:3000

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
- `GET /menu_items` - List all menu items (global catalog)
- `GET /menu_items/:id` - Show details of a specific menu item
- `POST /menu_items` - Create a new menu item
- `PATCH/PUT /menu_items/:id` - Update an existing menu item
- `DELETE /menu_items/:id` - Delete a menu item

### Menu Entries (Nested under Menus)
- `GET /menus/:menu_id/menu_entries` - List all menu items on a menu
- `POST /menus/:menu_id/menu_entries` - Add an item to a menu
- `DELETE /menus/:menu_id/menu_entries/:id` - Remove an item from a menu

## Key Technical Solutions

- **Preventing Duplicate Items**: Implemented before_validation callback that normalizes menu item names
- **Data Integrity**: Added appropriate validations across all models
- **Many-to-Many Relationships**: Menu items can now appear on multiple menus of a restaurant

