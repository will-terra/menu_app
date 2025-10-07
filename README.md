# README

This README would normally document whatever steps are necessary to get the
application up and running.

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

### Menus
- `GET /menus` - List all menus with their menu items
- `GET /menus/:id` - Show a specific menu with its menu items
- `POST /menus` - Create a new menu
- `PATCH/PUT /menus/:id` - Update an existing menu
- `DELETE /menus/:id` - Delete a menu

### Menu Items
- `GET /menus/:menu_id/menu_items` - List all menu items for a specific menu
- `POST /menus/:menu_id/menu_items` - Create a new menu item in a specific menu
- `GET /menu_items/:id` - Show details of a specific menu item

