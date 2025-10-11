class MenuItemsController < ApplicationController
  # Set up the menu item before show, update and destroy actions
  before_action :set_menu_item, only: [ :show, :update, :destroy ]

  # GET /menu_items - Lists all menu items with their basic details and menu name
  def index
    render json: MenuItem.includes(:menu).as_json(
      only: [ :id, :name, :description, :price ],
      include: { menu: { only: [ :id, :name ] } }
    )
  end

  # GET /menu_items/:id - Shows details of a specific menu item
  def show
    render json: @menu_item.as_json(
      only: [ :id, :name, :description, :price ],
      include: { menu: { only: [ :id, :name ] } }
    )
  end

  # POST /menu_items - Creates a new menu item
  # Returns status 201 (created) if successful or 422 if there are errors
  def create
    item = MenuItem.new(menu_item_params)
    if item.save
      render json: item, status: :created
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_content
    end
  end

  # PATCH/PUT /menu_items/:id - Updates an existing menu item
  # Returns the updated menu item or error messages
  def update
    if @menu_item.update(menu_item_params)
      render json: @menu_item
    else
      render json: { errors: @menu_item.errors.full_messages }, status: :unprocessable_content
    end
  end

  # DELETE /menu_items/:id - Removes a menu item
  # Returns only status 204 (no content) after deletion
  def destroy
    @menu_item.destroy
    head :no_content
  end

  private

  # Locate the menu item by id or return 404 error if not found
  def set_menu_item
    @menu_item = MenuItem.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_item_not_found" }, status: :not_found
  end

  # Filter permitted parameters for menu item creation/update
  def menu_item_params
    params.require(:menu_item).permit(:name, :description, :price, :menu_id)
  end
end
