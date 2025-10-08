require 'rails_helper'

# This spec tests the MenuEntries API endpoints by making HTTP requests
# and verifying the responses match the expected behavior.
RSpec.describe "MenuEntries API", type: :request do
  # Create test data that will be available for all tests
  let!(:menu) { create(:menu) }
  let!(:menu_item) { create(:menu_item) }
  
  describe "GET /menus/:menu_id/menu_entries" do
    context "when the menu has entries" do
      let!(:menu_entry1) { create(:menu_entry, menu: menu, menu_item: menu_item) }
      let!(:menu_item2) { create(:menu_item, name: "Another Item") }
      let!(:menu_entry2) { create(:menu_entry, menu: menu, menu_item: menu_item2) }
      
      it "returns all menu entries for the specified menu" do
        get "/menus/#{menu.id}/menu_entries"
        
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        
        expect(body).to be_an(Array)
        expect(body.length).to eq(2)
        
        # Check that the response includes menu items
        menu_item_names = body.map { |entry| entry["menu_item"]["name"] }
        expect(menu_item_names).to include(menu_item.name, menu_item2.name)
      end
    end
    
    context "when the menu has no entries" do
      it "returns an empty array" do
        get "/menus/#{menu.id}/menu_entries"
        
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        
        expect(body).to eq([])
      end
    end
    
    context "when the menu does not exist" do
      it "returns a not found error" do
        get "/menus/9999/menu_entries"
        
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('menu_not_found')
      end
    end
  end
  
  describe "POST /menus/:menu_id/menu_entries" do
    context "when using an existing menu item" do
      it "creates a menu entry with menu_item_id" do
        post "/menus/#{menu.id}/menu_entries", params: { 
          menu_item_id: menu_item.id
        }
        
        expect(response).to have_http_status(:created)
        body = JSON.parse(response.body)
        expect(body['menu_item']['id']).to eq(menu_item.id)
      end
    end
    
    context "when creating with a new menu item name" do
      it "creates a menu entry with a new or existing menu item" do
        post "/menus/#{menu.id}/menu_entries", params: { 
          menu_item_name: "New Item" 
        }
        
        expect(response).to have_http_status(:created)
        body = JSON.parse(response.body)
        expect(body['menu_item']['name']).to eq("New Item")
      end
    end
    
    context "when the menu item does not exist" do
      it "returns a not found error" do
        post "/menus/#{menu.id}/menu_entries", params: { 
          menu_item_id: 9999 
        }
        
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('menu_item_not_found')
      end
    end
    
    context "when the menu does not exist" do
      it "returns a not found error" do
        post "/menus/9999/menu_entries", params: { 
          menu_item_id: menu_item.id 
        }
        
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('menu_not_found')
      end
    end
    
    context "when validation fails" do
      it "returns unprocessable_content status with validation errors" do
        # Criar primeiro uma entrada para o menu
        create(:menu_entry, menu: menu, menu_item: menu_item)
        
        # Tentar criar a mesma entrada novamente deve falhar devido à validação de unicidade
        post "/menus/#{menu.id}/menu_entries", params: { 
          menu_item_id: menu_item.id 
        }
        
        expect(response).to have_http_status(:unprocessable_content)
        body = JSON.parse(response.body)
        expect(body).to have_key('errors')
        expect(body['errors']).to be_an(Array)
        expect(body['errors'].first).to include("already been taken")
      end
    end
  end
  
  describe "DELETE /menus/:menu_id/menu_entries/:id" do
    let!(:menu_entry) { create(:menu_entry, menu: menu, menu_item: menu_item) }
    
    it "deletes the menu entry" do
      expect {
        delete "/menus/#{menu.id}/menu_entries/#{menu_entry.id}"
      }.to change(MenuEntry, :count).by(-1)
      
      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_empty
    end
    
    it "returns 404 when trying to delete a non-existent menu entry" do
      delete "/menus/#{menu.id}/menu_entries/9999"
      
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body['error']).to eq('menu_entry_not_found')
    end
    
    it "returns 404 when the menu doesn't exist" do
      delete "/menus/9999/menu_entries/#{menu_entry.id}"
      
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body['error']).to eq('menu_not_found')
    end
  end
end