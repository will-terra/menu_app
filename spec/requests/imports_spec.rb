# spec/requests/imports_spec.rb
require "rails_helper"

# Test suite for the imports API endpoint
# Verifies the functionality of importing restaurant data from JSON files
RSpec.describe "Imports API", type: :request do
  # Path to the sample JSON file used for testing
  let(:json_file) { Rails.root.join("spec/fixtures/files/restaurant_data.json") }

  # Create test data before each test
  # Sets up a sample JSON file with restaurant, menu, and menu item data
  before do
    FileUtils.mkdir_p(File.dirname(json_file))
    File.open(json_file, "w") do |f|
      f.write({
        restaurants: [
          {
            name: "Test Restaurant",
            address: "123 Main St",
            menus: [
              {
                name: "Dinner Menu",
                menu_items: [
                  { name: "Pizza", price: 12.0, description: "Cheese pizza" }
                ]
              }
            ]
          }
        ]
      }.to_json)
    end
  end

  # Tests for POST /import endpoint
  describe "POST /import" do
    # Tests successful import scenario
    # Verifies that the API can process an uploaded JSON file
    # and create the corresponding records in the database
    it "imports data from uploaded JSON" do
      # Simulate file upload by creating a fixture_file_upload
      file = fixture_file_upload(json_file, "application/json")

      # Make the API request
      post "/import", params: { file: file }

      # Verify successful response
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["success"]).to eq(true)
      expect(json["logs"]).to include("Restaurant: Test Restaurant imported.")

      # Verify database records were created
      expect(Restaurant.count).to eq(1)
      expect(MenuItem.count).to eq(1)
    end

    # Tests error handling when no file is provided
    # Verifies that the API returns appropriate error messages
    # when required parameters are missing
    it "returns error if no file is provided" do
      # Make API request without a file parameter
      post "/import"

      # Verify error response
      expect(response).to have_http_status(:bad_request)
      json = JSON.parse(response.body)
      expect(json["success"]).to eq(false)
      expect(json["logs"]).to include("No file uploaded")
    end

    # Tests error handling for invalid JSON file uploads
    # Verifies that the API properly handles malformed JSON data
    # and returns appropriate error responses
    it "handles invalid JSON files" do
      # Create an invalid JSON file
      invalid_file_path = Rails.root.join("spec/fixtures/files/invalid_data.json")
      File.open(invalid_file_path, "w") { |f| f.write("{invalid_json}") }

      # Upload the invalid file
      file = fixture_file_upload(invalid_file_path, "application/json")
      post "/import", params: { file: file }

      # Verify error response
      expect(response).to have_http_status(:unprocessable_content)
      json = JSON.parse(response.body)
      expect(json["success"]).to eq(false)
      expect(json["logs"].first).to match(/Invalid JSON/)
    end
  end
end
