# app/controllers/imports_controller.rb

# Controller responsible for handling JSON import operations
# Provides an endpoint to upload and process JSON files containing restaurant data
class ImportsController < ApplicationController
  # Handles the upload of a JSON file and delegates processing to the JsonImporter service
  # Expects a file to be uploaded with param name 'file'
  #
  # @return [JSON] Returns success status and logs of the import operation
  # @status 200 OK when import succeeds
  # @status 400 Bad Request when no file is provided
  # @status 422 Unprocessable Content when the import fails (parsing errors, validation errors, etc.)
  def create
    file = params[:file]

    # Validate file presence
    unless file
      return render json: { success: false, logs: [ "No file uploaded" ] }, status: :bad_request
    end

    # Initialize and execute the import service
    importer = JsonImporter.new(file.path)
    result = importer.call

    # Return appropriate response based on import results
    if result[:success]
      render json: result, status: :ok
    else
      render json: result, status: :unprocessable_content
    end
  end
end
