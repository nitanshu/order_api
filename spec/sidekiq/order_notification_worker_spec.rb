require "rails_helper"

RSpec.describe OrderNotificationWorker do
  describe ".sidekiq_retries_exhausted_block" do
    it "logs an error alert with job metadata when retries are exhausted" do
      msg = { "jid" => "abc123", "args" => [ 42 ] }
      exception = Errno::ECONNREFUSED.new("Connection refused - connect(2) for \"localhost\" port 3001")

      allow(Rails.logger).to receive(:error)

      described_class.sidekiq_retries_exhausted_block.call(msg, exception)

      expect(Rails.logger).to have_received(:error).with(
        a_string_including(
          "[OrderNotificationWorker] Retries exhausted",
          "jid=abc123",
          "args=[42]",
          "Errno::ECONNREFUSED"
        )
      )
    end
  end
end
