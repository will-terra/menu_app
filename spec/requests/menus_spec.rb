require 'rails_helper'

# This spec tests the Menus API endpoints by making HTTP requests
# and verifying that the responses contain the expected data.
RSpec.describe "Menus API", type: :request do
  describe "GET /menus" do
    # Creates test data using FactoryBot before each test in this block
    let!(:menu) { create(:menu) }
    let!(:item) { create(:menu_item, menu: menu) }

    # Tests that the API returns a list of menus with their associated menu items
    it "returns menus with their menu_items" do
      get "/menus"
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body).to be_an(Array)
      expect(body.first['name']).to eq(menu.name)
      expect(body.first['menu_items'].first['name']).to eq(item.name)
    end
  end

  describe "GET /menus/:id" do
    # Creates test data using FactoryBot for this specific test
    let!(:menu) { create(:menu, name: "Test Menu", description: "Test Description") }
    let!(:item) { create(:menu_item, menu: menu, name: "Test Item", description: "Item Description", price: 10.5) }
    
    # Tests that the API returns a specific menu with its associated menu items
    it "returns a specific menu with its menu_items" do
      get "/menus/#{menu.id}"
      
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
      expect(body['menu_items'].first['name']).to eq(item.name)
      expect(body['menu_items'].first['description']).to eq(item.description)
      expect(body['menu_items'].first['price']).to eq(item.price.to_s)
    end
    
    # Test case for handling not found scenario
    it "returns a 404 status when menu doesn't exist" do
      get "/menus/999999"
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body['error']).to eq('menu_not_found')
    end
  end

  describe "POST /menus" do
    # Tests that the API can create a new menu with the provided parameters
    it "creates a menu" do
      post "/menus", params: { menu: { name: "Dinner", description: "Evening" } }
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Dinner")
    end
    
    # Test the error handling when creating an invalid menu
    it "returns unprocessable_content status when menu is invalid" do
      # Assuming the Menu model has a validation that requires the name to be present
      post "/menus", params: { menu: { name: "", description: "Invalid menu" } }
      
      # Verify the status is 422 (unprocessable_content)
      expect(response).to have_http_status(:unprocessable_content)
      
      # Verify the response contains errors
      body = JSON.parse(response.body)
      expect(body).to have_key('errors')
      expect(body['errors']).to be_an(Array)
      expect(body['errors'].first).to include("Name")
    end
  end
  
  describe "PATCH /menus/:id" do
    let!(:menu) { create(:menu, name: "Original Menu") }
    
    it "updates a menu successfully" do
      patch "/menus/#{menu.id}", params: { menu: { name: "Updated Menu" } }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Updated Menu")
    end
    
    # Test the error handling when updating a menu with invalid data
    it "returns unprocessable_content status when update is invalid" do
      patch "/menus/#{menu.id}", params: { menu: { name: "" } }
      
      # Verify the status is 422 (unprocessable_content)
      expect(response).to have_http_status(:unprocessable_content)
      
      # Verify the response contains errors
      body = JSON.parse(response.body)
      expect(body).to have_key('errors')
      expect(body['errors']).to be_an(Array)
    end
  end

  describe "DELETE /menus/:id" do
    let!(:menu) { create(:menu) }
    
    it "deletes the menu" do
      expect {
        delete "/menus/#{menu.id}"
      }.to change(Menu, :count).by(-1)
      
      # Verify the status code is 204 (no_content)
      expect(response).to have_http_status(:no_content)
      
      # Verify the response body is empty
      expect(response.body).to be_empty
      
      # Verify the menu no longer exists in the database
      expect(Menu.exists?(menu.id)).to be false
    end
    
    it "returns 404 when trying to delete a non-existent menu" do
      delete "/menus/999999"
      expect(response).to have_http_status(:not_found)
    end
  end
end
