require 'rails_helper'

# This spec tests the MenuItems API endpoints by making HTTP requests
# and verifying the responses match the expected behavior.
RSpec.describe "MenuItems API", type: :request do
  # Creates a menu that will be available for all tests in this block
  let!(:menu) { create(:menu) }

  describe "POST /menus/:menu_id/menu_items" do
    # Tests that the API can create a new menu item under a specific menu
    # by sending a POST request and verifying the response status and body
    it "creates a menu_item under a menu" do
      post "/menus/#{menu.id}/menu_items", params: { menu_item: { name: "Salad", price: 5.0 } }
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Salad")
      expect(body['price'].to_f).to eq(5.0)
    end

    context "when the parameters are invalid" do
      # Tests that the API returns validation errors when creating a menu item with invalid data
      it "returns validation errors" do
        # Attempt to create a menu item without a name
        post "/menus/#{menu.id}/menu_items", params: { menu_item: { price: 5.0 } }
        
        expect(response).to have_http_status(:unprocessable_content)
        body = JSON.parse(response.body)
        
        # Check that the errors array exists and contains the appropriate message
        expect(body).to have_key('errors')
        expect(body['errors']).to include(/name/i) # Match any error message containing "name"
      end
    end
    
    context "when the price is negative" do
      # Tests that the API returns validation errors when price is negative
      it "returns validation errors for negative price" do
        post "/menus/#{menu.id}/menu_items", params: { menu_item: { name: "Salad", price: -5.0 } }
        
        expect(response).to have_http_status(:unprocessable_content)
        body = JSON.parse(response.body)
        
        expect(body).to have_key('errors')
        expect(body['errors']).to include(/price/i) # Match any error message containing "price"
      end
    end
  end

  describe "GET /menu_items/:id" do
    context "when the menu_item exists" do
      let!(:menu_item) { create(:menu_item, menu: menu) }

      # Tests that the API can retrieve the details of an existing menu item
      # by sending a GET request and verifying the response status and body
      it "returns the menu_item details" do
        get "/menu_items/#{menu_item.id}"
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['name']).to eq(menu_item.name)
      end
    end

    context "when the menu_item does not exist" do
      # Tests that the API returns a 404 not found error
      # when trying to retrieve a non-existing menu item
      it "returns a not found error" do
        get "/menu_items/9999"
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('menu_item_not_found')
      end
    end
  end

  describe "GET /menus/:menu_id/menu_items" do
    context "when the menu has items" do
      let!(:menu_item1) { create(:menu_item, menu: menu, name: "Burger", price: 10.99) }
      let!(:menu_item2) { create(:menu_item, menu: menu, name: "Fries", price: 4.99) }

      # Tests that the API can retrieve all menu items under a specific menu
      # by sending a GET request and verifying the response status and body
      it "returns all menu items for the specified menu" do
        get "/menus/#{menu.id}/menu_items"
        
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        
        expect(body).to be_an(Array)
        expect(body.length).to eq(2)
        expect(body.map { |item| item["name"] }).to include("Burger", "Fries")
        
        # Verify only the specified fields are returned
        expect(body.first.keys).to match_array(["id", "name", "description", "price"])
      end
    end

    context "when the menu has no items" do
      # Tests that the API returns an empty array when retrieving menu items
      # under a menu that has no items
      it "returns an empty array" do
        get "/menus/#{menu.id}/menu_items"
        
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        
        expect(body).to eq([])
      end
    end
    
    context "when the menu does not exist" do
      # Tests that the API returns a 404 not found error
      # when trying to retrieve menu items under a non-existing menu
      it "returns a not found error" do
        get "/menus/9999/menu_items"
        
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('menu_not_found')
      end
    end
  end
end
