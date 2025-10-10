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

  # Tests that duplicate menu items are not created
  # Menu items with the same name should be reused across menus
  it "reuses existing menu items with the same name" do
    # Create a pre-existing menu item
    MenuItem.create!(name: "Burger", price: 8.0, description: "Old description")

    importer = described_class.new(json_file)
    result = importer.call

    # Should still only have one menu item with that name
    expect(MenuItem.where(name: "Burger").count).to eq(1)

    # The existing item should be used rather than creating a new one
    expect(result[:logs]).to include("MenuItem: Burger added to Menu Lunch Menu.")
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

  # Test for lines 103-104: Update price of existing menu item
  it "updates price of an existing menu item" do
    # Create a pre-existing menu item with a different price
    MenuItem.create!(name: "Price Change Item", price: 8.0)

    # Create a file with the same item but different price
    price_file = Rails.root.join("spec/fixtures/files/price_update.json")
    File.open(price_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Price Test Restaurant",
            menus: [
              {
                name: "Price Test Menu",
                menu_items: [
                  { name: "Price Change Item", price: 10.0 }
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(price_file)
    result = importer.call

    # Check that price was updated
    expect(MenuItem.find_by(name: "Price Change Item").price).to eq(10.0)
    expect(result[:logs]).to include("MenuItem: Price Change Item price updated to 10.0.")
  end

  # Test for line 112: Existing item in menu
  it "logs when an item already exists in a menu" do
    # Create a restaurant, menu and menu item
    restaurant = Restaurant.create!(name: "Existing Restaurant")
    menu = restaurant.menus.create!(name: "Existing Menu")
    item = MenuItem.create!(name: "Existing Item", price: 7.0)
    menu.menu_items << item

    # Create a file with the same restaurant, menu and item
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
                  { name: "Existing Item", price: 7.0 }
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    importer = described_class.new(existing_file)
    result = importer.call

    # Check that the proper log was created
    expect(result[:logs]).to include("MenuItem: Existing Item already exists in Menu Existing Menu.")
  end

  # Test for lines 116-117: Error handling for menu item import
  it "handles errors during menu item import" do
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
                  { name: "Error Item", price: nil } # nil price to trigger validation error
                ]
              }
            ]
          }
        ]
      }.to_json)
    end

    # Stub the find_or_create_by! method to raise an error
    allow(MenuItem).to receive(:find_or_create_by!).and_raise(ActiveRecord::RecordInvalid.new(MenuItem.new))

    importer = described_class.new(item_error_file)
    result = importer.call

    # Verify that the operation failed and error was logged for the specific item
    expect(result[:success]).to be false
    expect(result[:logs]).to include(a_string_matching(/Failed to import MenuItem: Error Item/))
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
end
