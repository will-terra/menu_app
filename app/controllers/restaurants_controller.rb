class RestaurantsController < ApplicationController
  # GET /restaurants - Lists all restaurants
  def index
    render json: Restaurant.all
  end

  # GET /restaurants/:id - Shows a specific restaurant with its menus
  def show
    restaurant = Restaurant.find(params[:id])
    render json: restaurant, include: :menus
  rescue ActiveRecord::RecordNotFound
    render json: { error: "restaurant_not_found" }, status: :not_found
  end

  # POST /restaurants - Creates a new restaurant
  # Returns status 201 (created) if successful or 422 if there are errors
  def create
    restaurant = Restaurant.new(restaurant_params)
    if restaurant.save
      render json: restaurant, status: :created
    else
      render json: { errors: restaurant.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  # Filter permitted parameters for restaurant creation
  def restaurant_params
    params.require(:restaurant).permit(:name, :address)
  end
end
