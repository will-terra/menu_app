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

  describe "POST /menus" do
    # Tests that the API can create a new menu with the provided parameters
    it "creates a menu" do
      post "/menus", params: { menu: { name: "Dinner", description: "Evening" } }
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['name']).to eq("Dinner")
    end
  end
end
