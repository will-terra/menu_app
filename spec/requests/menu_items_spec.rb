require 'rails_helper'

# This spec tests the MenuItems API endpoints by making HTTP requests
# and verifying the responses match the expected behavior.
RSpec.describe "MenuItems API", type: :request do
  describe "GET /menu_items" do
    # Tests that the API can return a list of all menu items
    it "returns all menu items" do
      # Create different restaurants to avoid name conflicts
      restaurant1 = create(:restaurant)
      restaurant2 = create(:restaurant)
      menu1 = create(:menu, restaurant: restaurant1)
      menu2 = create(:menu, restaurant: restaurant2)

      # Create some menu items in different menus
      create(:menu_item, name: "Burger", menu: menu1)
      create(:menu_item, name: "Fries", menu: menu2)

      get "/menu_items"

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)

      expect(body).to be_an(Array)
      expect(body.length).to eq(2)
      expect(body.map { |item| item["name"] }).to include("Burger", "Fries")
    end
  end

  describe "POST /menu_items" do
    # Tests that the API can create a new menu item
    it "creates a menu_item" do
      menu = create(:menu)
      post "/menu_items", params: { menu_item: { name: "Salad", price: 5.0, menu_id: menu.id } }

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Salad")
      expect(body['price'].to_f).to eq(5.0)
    end

    context "when the parameters are invalid" do
      # Tests that the API returns validation errors when creating a menu item with invalid data
      it "returns validation errors" do
        # Attempt to create a menu item without a name
        post "/menu_items", params: { menu_item: { price: 5.0 } }

        expect(response).to have_http_status(:unprocessable_content)
        body = JSON.parse(response.body)

        # Check that the errors array exists and contains the appropriate message
        expect(body).to have_key('errors')
        expect(body['errors']).to include(/name/i) # Match any error message containing "name"
      end
    end
  end

  describe "GET /menu_items/:id" do
    context "when the menu_item exists" do
      let!(:menu_item) { create(:menu_item) }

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

  describe "PATCH /menu_items/:id" do
    let!(:menu_item) { create(:menu_item, name: "Original Item") }

    it "updates a menu item successfully" do
      patch "/menu_items/#{menu_item.id}", params: { menu_item: { name: "Updated Item" } }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Updated Item")
    end

    it "returns validation errors when update is invalid" do
      patch "/menu_items/#{menu_item.id}", params: { menu_item: { name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body).to have_key('errors')
    end
  end

  describe "DELETE /menu_items/:id" do
    let!(:menu_item) { create(:menu_item) }

    it "deletes the menu item" do
      expect {
        delete "/menu_items/#{menu_item.id}"
      }.to change(MenuItem, :count).by(-1)

      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_empty
    end

    it "returns 404 when trying to delete a non-existent menu item" do
      delete "/menu_items/9999"

      expect(response).to have_http_status(:not_found)
    end
  end
end
