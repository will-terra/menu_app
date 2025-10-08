class MenusController < ApplicationController
  # Set up restaurant before executing any action in this controller
  before_action :set_restaurant

  # GET /restaurants/:restaurant_id/menus - List all menus for a specific restaurant
  def index
    render json: @restaurant.menus, include: :menu_items
  end

  # GET /restaurants/:restaurant_id/menus/:id - Show a specific menu with its items
  def show
    menu = @restaurant.menus.find(params[:id])
    render json: menu, include: :menu_items
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_not_found" }, status: :not_found
  end

  # POST /restaurants/:restaurant_id/menus - Create a new menu for a specific restaurant
  # Returns status 201 (created) if successful or 422 if there are errors
  def create
    menu = @restaurant.menus.build(menu_params)
    if menu.save
      render json: menu, status: :created
    else
      render json: { errors: menu.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  # Locate the parent restaurant by restaurant_id or return 404 error if not found
  def set_restaurant
    @restaurant = Restaurant.find(params[:restaurant_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "restaurant_not_found" }, status: :not_found
  end

  # Filter permitted parameters for menu creation
  def menu_params
    params.require(:menu).permit(:name)
  end
end
