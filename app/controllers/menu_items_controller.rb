class MenuItemsController < ApplicationController
  # Set up the parent menu object before index and create actions
  before_action :set_menu, only: [ :index, :create ]
  # Set up the menu item before show action
  before_action :set_menu_item, only: [ :show ]

  # GET /menus/:menu_id/menu_items - Lists all menu items for a specific menu
  def index
    render json: @menu.menu_items.as_json(only: [ :id, :name, :description, :price ])
  end

  # POST /menus/:menu_id/menu_items - Creates a new menu item in a specific menu
  # Returns status 201 (created) if successful or 422 if there are errors
  def create
    item = @menu.menu_items.new(menu_item_params)
    if item.save
      render json: item, status: :created
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_content
    end
  end

  # GET /menu_items/:id - Shows details of a specific menu item
  def show
    render json: @menu_item.as_json(only: [ :id, :name, :description, :price ])
  end

  private

  # Locate the parent menu by menu_id or return 404 error if not found
  def set_menu
    @menu = Menu.find(params[:menu_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_not_found" }, status: :not_found
  end

  # Locate the menu item by id or return 404 error if not found
  def set_menu_item
    @menu_item = MenuItem.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_item_not_found" }, status: :not_found
  end

  # Filter permitted parameters for menu item creation
  def menu_item_params
    params.require(:menu_item).permit(:name, :description, :price)
  end
end
