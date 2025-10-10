Rails.application.routes.draw do
  # Health check endpoint for monitoring
  get "up" => "rails/health#show", as: :rails_health_check

  # Restaurant routes with nested menus
  # GET /restaurants - list all restaurants
  # POST /restaurants - create new restaurant
  # GET /restaurants/:id/menus - list menus of a restaurant
  # POST /restaurants/:id/menus - create menu in a restaurant
  resources :restaurants do
    resources :menus, only: [ :index, :show, :create, :update, :destroy ]
  end

  # Menu routes with nested menu entries
  # GET /menus/:menu_id/menu_entries - list items in a menu
  # POST /menus/:menu_id/menu_entries - add item to a menu (with menu_item_id or menu_item_name)
  # DELETE /menus/:menu_id/menu_entries/:id - remove item from a menu
  resources :menus, only: [] do
    resources :menu_entries, only: [ :index, :create, :destroy ]
  end

  # Global catalog of menu items (independent of menus)
  # GET /menu_items - list all menu items
  # POST /menu_items - create new menu item
  # GET /menu_items/:id - show menu item details
  # PATCH/PUT /menu_items/:id - update menu item
  # DELETE /menu_items/:id - delete menu item
  resources :menu_items, only: [ :index, :show, :create, :update, :destroy ]


  # Import endpoint for JSON data
  # POST /import - Upload and process a JSON file with restaurant data
  post "/import", to: "imports#create"
end
