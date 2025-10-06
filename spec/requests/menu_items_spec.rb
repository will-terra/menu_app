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
  end
end
