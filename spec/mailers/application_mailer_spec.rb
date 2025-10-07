require 'rails_helper'

# Tests for ApplicationMailer, the base class for all mailers in the application
RSpec.describe ApplicationMailer, type: :mailer do
  # Checks if the default sender email address is properly configured
  it 'sets the default from email address' do
    expect(ApplicationMailer.default[:from]).to eq("from@example.com")
  end

  # Confirms the mailer is using the correct layout to render email templates
  it 'uses the correct layout' do
    expect(ApplicationMailer._layout).to eq("mailer")
  end
end
