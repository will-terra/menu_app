# spec/services/json_importer_spec.rb
require "rails_helper"

# Test suite for the JsonImporter service
# Validates the service's ability to import restaurant data from JSON files
# and handle various edge cases like invalid JSON formats
RSpec.describe JsonImporter, type: :service do
  # Path to the test JSON file that will be created for testing
  let(:json_file) { Rails.root.join("spec/fixtures/files/restaurant_data.json") }

  # Set up test data before each test
  # Creates a sample JSON file with restaurant, menu, and menu item data
  before do
    FileUtils.mkdir_p(File.dirname(json_file))
    File.open(json_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Test Restaurant",
            address: "123 Main St",
            menus: [
              {
                name: "Lunch Menu",
                menu_items: [
                  { name: "Burger", price: 10.0, description: "Beef burger" },
                  { name: "Salad", price: 5.0, description: "Green salad" }
                ]
              }
            ]
          }
        ]
      }.to_json)
    end
  end

  # Tests the happy path - successful import of all data
  # Verifies that restaurants, menus, and menu items are properly created
  # from the JSON data and that logs are generated correctly
  it "imports restaurant, menus and menu items" do
    importer = described_class.new(json_file)
    result = importer.call

    # Verify the operation was successful
    expect(result[:success]).to be true

    # Check that appropriate log messages were generated
    expect(result[:logs]).to include("Restaurant: Test Restaurant imported.")

    # Verify the correct number of records were created in the database
    expect(Restaurant.count).to eq(1)
    expect(Menu.count).to eq(1)
    expect(MenuItem.count).to eq(2)
  end

  # Tests error handling when invalid JSON is provided
  # Verifies that the importer gracefully handles parsing errors
  # and returns appropriate error messages
  it "handles invalid JSON" do
    # Create a file with intentionally malformed JSON
    bad_file = Rails.root.join("spec/fixtures/files/bad.json")
    File.open(bad_file, "w") { |f| f.write("{invalid_json}") }

    # Run the importer with the invalid file
    importer = described_class.new(bad_file)
    result = importer.call

    # Verify that the operation failed and error was logged
    expect(result[:success]).to be false
    expect(result[:logs].first).to match(/Invalid JSON/)
  end

  # Tests that existing menu items are detected and not duplicated
  # Import operations should not update existing items, only create new ones
  it "reuses existing menu items with the same name" do
    # Create a restaurant and menu first
    restaurant = Restaurant.create!(name: "Test Restaurant") # Match the test file
    menu = restaurant.menus.create!(name: "Lunch Menu") # Match the test file
    # Create a pre-existing menu item
    MenuItem.create!(name: "Burger", price: 8.0, description: "Old description", menu: menu)

    importer = described_class.new(json_file)
    result = importer.call

    # Should still only have one menu item with that name in this menu
    expect(MenuItem.where(name: "Burger", menu: menu).count).to eq(1)

    # The existing item should be detected and logged as already existing
    expect(result[:logs]).to include("MenuItem: Burger already exists in Menu Lunch Menu.")
    # Should also log the new item (Salad) being added
    expect(result[:logs]).to include("MenuItem: Salad added to Menu Lunch Menu.")
  end

  # Tests importing a restaurant with multiple menus
  it "handles multiple menus in a restaurant" do
    multi_menu_file = Rails.root.join("spec/fixtures/files/multi_menu.json")
    File.open(multi_menu_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Multi-Menu Restaurant",
            address: "456 Oak St",
            menus: [
              { name: "Breakfast Menu", menu_items: [ { name: "Eggs", price: 5.0, description: "Scrambled eggs" } ] },
              { name: "Dinner Menu", menu_items: [ { name: "Steak", price: 20.0, description: "T-bone steak" } ] }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(multi_menu_file)
    result = importer.call

    expect(result[:success]).to be true
    expect(Menu.count).to eq(2) # Only these two menus were created
    restaurant = Restaurant.find_by(name: "Multi-Menu Restaurant")
    expect(restaurant.menus.count).to eq(2)
  end

  # Test for lines 45-47: Handling of unexpected errors during import
  it "handles unexpected errors during import" do
    # Create a file that will cause an error (we'll mock a method to raise an error)
    error_file = Rails.root.join("spec/fixtures/files/error_file.json")
    File.open(error_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Error Restaurant",
            address: "789 Error St",
            menus: [
              {
                name: "Error Menu",
                menu_items: [
                  { name: "Error Item", price: 15.0 }
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(error_file)

    # Mock the import_restaurant method to raise an error
    allow(importer).to receive(:import_restaurant).and_raise(StandardError.new("Test error"))

    result = importer.call

    # Verify that the operation failed and unexpected error was logged
    expect(result[:success]).to be false
    expect(result[:logs]).to include("Unexpected error: Test error")
  end

  # Test for line 112: Existing item in menu with same price
  it "logs when an item already exists in a menu" do
    # Create a restaurant, menu and menu item with same price as in JSON
    restaurant = Restaurant.create!(name: "Existing Restaurant")
    menu = restaurant.menus.create!(name: "Existing Menu")
    MenuItem.create!(name: "Existing Item", price: 7.0, menu: menu)

    # Create a file with the same restaurant, menu and item with same price
    existing_file = Rails.root.join("spec/fixtures/files/existing_item.json")
    File.open(existing_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Existing Restaurant",
            menus: [
              {
                name: "Existing Menu",
                menu_items: [
                  { name: "Existing Item", price: 7.0 } # Same price as existing
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(existing_file)
    result = importer.call

    # Check that the proper log was created for existing item
    expect(result[:logs]).to include("MenuItem: Existing Item already exists in Menu Existing Menu.")
  end

  # Test for lines 116-117: Error handling for menu item import
  it "handles errors during menu item import" do
    # Create a restaurant and menu with an existing item to cause name conflict
    restaurant = Restaurant.create!(name: "Item Error Restaurant")
    menu = restaurant.menus.create!(name: "Item Error Menu")
    MenuItem.create!(name: "Error Item", price: 5.0, menu: menu)

    item_error_file = Rails.root.join("spec/fixtures/files/item_error.json")
    File.open(item_error_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Item Error Restaurant",
            menus: [
              {
                name: "Item Error Menu",
                menu_items: [
                  { name: "Error Item", price: 6.0 } # Same name in same menu will cause validation error
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(item_error_file)
    result = importer.call

    # Verify that the operation succeeded but logged the duplicate item
    expect(result[:success]).to be true
    expect(result[:logs]).to include("MenuItem: Error Item already exists in Menu Item Error Menu.")
  end

  # Test for lines 28-29: Handling of empty restaurants array in JSON
  it "handles JSON without restaurants array" do
    # Create a file without restaurants array
    empty_file = Rails.root.join("spec/fixtures/files/empty_restaurants.json")
    File.open(empty_file, "w") do |f|
      f.write({
        metadata: { version: "1.0" }, # Include some data but no restaurants
        other_data: []
      }.to_json)
    end

    importer = described_class.new(empty_file)
    result = importer.call

    # Verify that the operation failed with the correct message
    expect(result[:success]).to be false
    expect(result[:logs]).to eq([ "No restaurants found in JSON" ])
  end

  # Test for lines 28-29: Handling of empty restaurants array in JSON
  it "handles JSON with empty restaurants array" do
    # Create a file with empty restaurants array
    empty_array_file = Rails.root.join("spec/fixtures/files/empty_array.json")
    File.open(empty_array_file, "w") do |f|
      f.write({
        restaurants: [] # Empty array
      }.to_json)
    end

    importer = described_class.new(empty_array_file)
    result = importer.call

    # Verify that the operation failed with the correct message
    expect(result[:success]).to be false
    expect(result[:logs]).to eq([ "No restaurants found in JSON" ])
  end

  # Test for ActiveRecord::RecordInvalid error handling (line 113-115)
  it "handles validation errors during menu item creation" do
    validation_error_file = Rails.root.join("spec/fixtures/files/validation_error.json")
    File.open(validation_error_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Validation Error Restaurant",
            menus: [
              {
                name: "Test Menu",
                menu_items: [
                  { name: "", price: 10.0 } # Empty name will cause validation error
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(validation_error_file)
    result = importer.call

    # Verify that the operation failed and validation error was logged
    expect(result[:success]).to be false
    expect(result[:logs]).to include(a_string_matching(/Failed to import MenuItem:.*Validation failed/))
  end

  # Test for general error handling (line 116-119)
  it "handles unexpected errors during menu item creation" do
    error_file = Rails.root.join("spec/fixtures/files/creation_error.json")
    File.open(error_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Error Restaurant",
            menus: [
              {
                name: "Error Menu",
                menu_items: [
                  { name: "Test Item", price: 10.0 }
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    # Create the restaurant and menu first to ensure they exist
    restaurant = Restaurant.create!(name: "Error Restaurant")
    menu = restaurant.menus.create!(name: "Error Menu")
    
    importer = described_class.new(error_file)
    
    # Mock the create! method on the specific menu's menu_items association
    allow(menu.menu_items).to receive(:create!).and_raise(StandardError.new("Database connection error"))
    # Ensure the restaurant and menu are found properly
    allow(Restaurant).to receive(:find_or_create_by!).and_return(restaurant)
    allow(restaurant.menus).to receive(:find_or_create_by!).and_return(menu)

    result = importer.call

    # Verify that the operation failed and generic error was logged
    expect(result[:success]).to be false
    expect(result[:logs]).to include("Failed to import MenuItem: Test Item - Database connection error")
  end
end
