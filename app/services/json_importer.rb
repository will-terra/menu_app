# app/services/json_importer.rb

# This service class handles the import of restaurant data from JSON files
# It creates or updates restaurants, menus, and menu items based on the JSON structure
# The class maintains logs of operations and tracks success/failure status
class JsonImporter
  # Expose logs and success status for external monitoring
  attr_reader :logs, :success

  # Initialize the importer with a file path
  # @param file [String] path to the JSON file to be imported
  def initialize(file)
    @file = file
    @logs = []
    @success = true
  end

  # Main execution method that processes the JSON file and imports data
  # Expects a JSON structure with a "restaurants" array containing restaurant objects
  # @return [Hash] A hash containing success status and operation logs
  def call
    # Parse the JSON file
    data = JSON.parse(File.read(@file))
    restaurants_data = data["restaurants"]

    # Validate that the JSON contains restaurant data
    if restaurants_data.blank?
      return { success: false, logs: [ "No restaurants found in JSON" ] }
    end

    # Process each restaurant in the data
    restaurants_data.each do |restaurant_data|
      import_restaurant(restaurant_data)
    end

    # Return the results
    { success: @success, logs: @logs }
  rescue JSON::ParserError => e
    # Handle JSON parsing errors
    @success = false
    @logs << "Invalid JSON: #{e.message}"
    { success: false, logs: @logs }
  rescue => e
    # Handle any other unexpected errors
    @success = false
    @logs << "Unexpected error: #{e.message}"
    { success: false, logs: @logs }
  end

  private

  # Imports a restaurant record from the JSON data
  # Creates a new restaurant if it doesn't exist, or uses the existing one
  # Also initiates the import of all menus associated with the restaurant
  # @param data [Hash] Restaurant data including name, address, and menus array
  def import_restaurant(data)
    # Find or create the restaurant based on name
    restaurant = Restaurant.find_or_create_by!(name: data["name"])
    @logs << "Restaurant: #{restaurant.name} imported."

    # Process each menu in the restaurant data
    data["menus"].each do |menu_data|
      import_menu(restaurant, menu_data)
    end
  end

  # Imports a menu record for a specific restaurant
  # Creates a new menu if it doesn't exist, or uses the existing one
  # Also initiates the import of all menu items associated with the menu
  # @param restaurant [Restaurant] The restaurant to associate the menu with
  # @param menu_data [Hash] Menu data including name and items array
  def import_menu(restaurant, menu_data)
    # Find or create the menu in the context of this restaurant
    menu = restaurant.menus.find_or_create_by!(name: menu_data["name"])
    @logs << "Menu: #{menu.name} imported."

    # Supports different JSON formats by checking for "menu_items" or "dishes" key
    items = menu_data["menu_items"] || menu_data["dishes"] || []

    # Process each item in the menu data
    items.each do |item_data|
      import_menu_item(menu, item_data)
    end
  end

  # Imports a menu item directly into the given menu
  # Creates a new menu item directly in the menu or finds an existing one in the same menu
  # For import operations, does not update existing items - only creates new ones
  # @param menu [Menu] The menu to add the item to
  # @param item_data [Hash] Item data including name, price, and description
  def import_menu_item(menu, item_data)
    # Standardize the item name by removing extra whitespace
    item_name = item_data["name"].strip
    price = item_data["price"]
    description = item_data["description"]

    # Check if item already exists in this menu
    existing_item = menu.menu_items.find_by(name: item_name)

    if existing_item
      # Item already exists - just log it, don't update
      @logs << "MenuItem: #{item_name} already exists in Menu #{menu.name}."
    else
      # Create new menu item
      item = menu.menu_items.create!(
        name: item_name,
        price: price,
        description: description
      )
      @logs << "MenuItem: #{item.name} added to Menu #{menu.name}."
    end
  rescue ActiveRecord::RecordInvalid => e
    # Handle validation errors
    @success = false
    @logs << "Failed to import MenuItem: #{item_data['name']} - #{e.message}"
  rescue => e
    # Handle other errors specific to menu item import
    @success = false
    @logs << "Failed to import MenuItem: #{item_data['name']} - #{e.message}"
  end
end
