require 'rails_helper'

# This spec tests the Restaurants API endpoints by making HTTP requests
# and verifying the responses match the expected behavior.
RSpec.describe "Restaurants API", type: :request do
  describe "GET /restaurants" do
    # Create test data
    let!(:restaurant1) { create(:restaurant, name: "Restaurant 1") }
    let!(:restaurant2) { create(:restaurant, name: "Restaurant 2") }
    
    it "returns all restaurants" do
      get "/restaurants"
      
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      
      expect(body).to be_an(Array)
      expect(body.length).to eq(2)
      expect(body.map { |r| r["name"] }).to include("Restaurant 1", "Restaurant 2")
    end
  end
  
  describe "GET /restaurants/:id" do
    # Create test data
    let!(:restaurant) { create(:restaurant) }
    let!(:menu) { create(:menu, restaurant: restaurant) }
    
    context "when the restaurant exists" do
      it "returns the restaurant with its menus" do
        get "/restaurants/#{restaurant.id}"
        
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        
        expect(body["id"]).to eq(restaurant.id)
        expect(body["name"]).to eq(restaurant.name)
        expect(body["menus"]).to be_an(Array)
        expect(body["menus"].length).to eq(1)
        expect(body["menus"].first["id"]).to eq(menu.id)
      end
    end
    
    context "when the restaurant does not exist" do
      it "returns a not found error" do
        get "/restaurants/9999"
        
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('restaurant_not_found')
      end
    end
  end
  
  describe "POST /restaurants" do
    it "creates a restaurant" do
      post "/restaurants", params: { restaurant: { name: "New Restaurant" } }
      
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["name"]).to eq("New Restaurant")
    end
    
    context "when parameters are invalid" do
      it "returns validation errors" do
        post "/restaurants", params: { restaurant: { name: "" } }
        
        expect(response).to have_http_status(:unprocessable_content)
        body = JSON.parse(response.body)
        expect(body).to have_key('errors')
      end
    end
  end
end