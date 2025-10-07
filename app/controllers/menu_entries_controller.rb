class MenuEntriesController < ApplicationController
  # Set up menu before executing any action in this controller
  before_action :set_menu

  # GET /menus/:menu_id/menu_entries - List all menu entries for a specific menu
  def index
    render json: @menu.menu_entries, include: :menu_item
  end

  # POST /menus/:menu_id/menu_entries - Create a new menu entry in a specific menu
  # Can receive either menu_item_id or menu_item_name to associate with an existing or new menu item
  def create
    # If a menu item name is provided, find or create the menu item
    if params[:menu_item_name].present?
      item = MenuItem.find_or_create_by!(name: params[:menu_item_name])
    else
      # Otherwise, find an existing menu item by ID
      item = MenuItem.find(params[:menu_item_id])
    end

    # Create a new entry associating the menu item with this menu
    entry = @menu.menu_entries.build(menu_item: item, price: params[:price])

    if entry.save
      render json: entry, include: :menu_item, status: :created
    else
      render json: { errors: entry.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_item_not_found" }, status: :not_found
  end

  # DELETE /menus/:menu_id/menu_entries/:id - Remove a menu entry from a menu
  def destroy
    entry = @menu.menu_entries.find(params[:id])
    entry.destroy
    head :no_content
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_entry_not_found" }, status: :not_found
  end

  private

  # Locate the parent menu by menu_id or return 404 error if not found
  def set_menu
    @menu = Menu.find(params[:menu_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_not_found" }, status: :not_found
  end
end
