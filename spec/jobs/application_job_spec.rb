require 'rails_helper'

# Tests for ApplicationJob, the base class for all background jobs in the application
RSpec.describe ApplicationJob, type: :job do
  # Verifies that ApplicationJob inherits from ActiveJob::Base, confirming it's properly set up for background processing
  it 'is a subclass of ActiveJob::Base' do
    expect(ApplicationJob.superclass).to eq(ActiveJob::Base)
  end
end
