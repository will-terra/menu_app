class MenusController < ApplicationController
  # Set up menu before executing show, update and destroy actions
  before_action :set_menu, only: [ :show, :update, :destroy ]

  # GET /menus - List all menus with their items
  # Uses includes to prevent N+1 queries when loading menu_items
  def index
    menus = Menu.includes(:menu_items).all
    render json: menus.as_json(
      only: [ :id, :name, :description ],
      include: { menu_items: { only: [ :id, :name, :description, :price ] } }
    )
  end

  # GET /menus/:id - Show a specific menu with its items
  def show
    render json: @menu.as_json(
      only: [ :id, :name, :description ],
      include: { menu_items: { only: [ :id, :name, :description, :price ] } }
    )
  end

  # POST /menus - Create a new menu
  # Returns status 201 (created) if successful or 422 if there are errors
  def create
    menu = Menu.new(menu_params)
    if menu.save
      render json: menu, status: :created
    else
      render json: { errors: menu.errors.full_messages }, status: :unprocessable_content
    end
  end

  # PATCH/PUT /menus/:id - Update an existing menu
  # Returns the updated menu or error messages
  def update
    if @menu.update(menu_params)
      render json: @menu
    else
      render json: { errors: @menu.errors.full_messages }, status: :unprocessable_content
    end
  end

  # DELETE /menus/:id - Remove a menu
  # Returns only status 204 (no content) after deletion
  def destroy
    @menu.destroy
    head :no_content
  end

  private

  # Locate the menu by ID or return 404 error if not found
  def set_menu
    @menu = Menu.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "menu_not_found" }, status: :not_found
  end

  # Filter permitted parameters for menu creation/update
  def menu_params
    params.require(:menu).permit(:name, :description)
  end
end
