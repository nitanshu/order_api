# order_api/lib/tasks/sidekiq_dead.rake
require "sidekiq/api"

namespace :sidekiq do
  desc "Retry OrderNotificationWorker jobs from the Dead set"
  task retry_dead_notifications: :environment do
    dead_set = Sidekiq::DeadSet.new
    retried = 0

    dead_set.each do |job|
      next unless job.klass == "OrderNotificationWorker"

      # Skip permanent data/code bugs; only auto-retry network/outage failures
      error_class = job.item["error_class"]
      transient_errors = %w[
        Errno::ECONNREFUSED
        Net::OpenTimeout
        Net::ReadTimeout
        Errno::EHOSTUNREACH
      ]
      next unless transient_errors.include?(error_class)

      job.retry
      retried += 1
    end

    puts "Retried #{retried} dead OrderNotificationWorker job(s)."
  end
end