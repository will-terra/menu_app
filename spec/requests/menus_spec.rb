require 'rails_helper'

# This spec tests the Menus API endpoints by making HTTP requests
# and verifying that the responses contain the expected data.
RSpec.describe "Menus API", type: :request do
  # Create a restaurant for nesting menus
  let!(:restaurant) { create(:restaurant) }
  
  describe "GET /restaurants/:restaurant_id/menus" do
    # Creates test data using FactoryBot before each test in this block
    let!(:menu) { create(:menu, restaurant: restaurant) }
    let!(:menu_item) { create(:menu_item) }
    let!(:menu_entry) { create(:menu_entry, menu: menu, menu_item: menu_item) }

    # Tests that the API returns a list of menus with their associated menu items
    it "returns menus with their menu_items" do
      get "/restaurants/#{restaurant.id}/menus"
      
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      
      expect(body).to be_an(Array)
      expect(body.first['name']).to eq(menu.name)
      expect(body.first['menu_items'].first['name']).to eq(menu_item.name)
    end
    
    it "returns 404 when the restaurant doesn't exist" do
      get "/restaurants/999999/menus"
      
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body['error']).to eq('restaurant_not_found')
    end
  end

  describe "GET /restaurants/:restaurant_id/menus/:id" do
    # Creates test data using FactoryBot for this specific test
    let!(:menu) { create(:menu, restaurant: restaurant, name: "Test Menu", description: "Test Description") }
    let!(:menu_item) { create(:menu_item, name: "Test Item", description: "Item Description") }
    let!(:menu_entry) { create(:menu_entry, menu: menu, menu_item: menu_item) }

    # Tests that the API returns a specific menu with its associated menu items
    it "returns a specific menu with its menu_items" do
      get "/restaurants/#{restaurant.id}/menus/#{menu.id}"

      # Check status code
      expect(response).to have_http_status(:ok)

      # Parse response body
      body = JSON.parse(response.body)

      # Test menu attributes
      expect(body['id']).to eq(menu.id)
      expect(body['name']).to eq(menu.name)
      expect(body['description']).to eq(menu.description)

      # Test menu items are included
      expect(body['menu_items']).to be_an(Array)
      expect(body['menu_items'].length).to eq(1)
      expect(body['menu_items'].first['name']).to eq(menu_item.name)
      expect(body['menu_items'].first['description']).to eq(menu_item.description)
    end

    # Test case for handling not found scenario
    it "returns a 404 status when menu doesn't exist" do
      get "/restaurants/#{restaurant.id}/menus/999999"
      
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body['error']).to eq('menu_not_found')
    end
  end

  describe "POST /restaurants/:restaurant_id/menus" do
    # Tests that the API can create a new menu with the provided parameters
    it "creates a menu" do
      post "/restaurants/#{restaurant.id}/menus", params: { menu: { name: "Dinner" } }
      
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Dinner")
    end

    # Test the error handling when creating an invalid menu
    it "returns unprocessable_content status when menu is invalid" do
      # Assuming the Menu model has a validation that requires the name to be present
      post "/restaurants/#{restaurant.id}/menus", params: { menu: { name: "" } }

      # Verify the status is 422 (unprocessable_content)
      expect(response).to have_http_status(:unprocessable_content)

      # Verify the response contains errors
      body = JSON.parse(response.body)
      expect(body).to have_key('errors')
      expect(body['errors']).to be_an(Array)
      expect(body['errors'].first).to include("Name")
    end
  end
end
