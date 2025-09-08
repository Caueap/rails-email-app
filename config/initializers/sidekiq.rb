require 'sidekiq/cron'

# Sidekiq configuration
Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch('REDIS_URL', 'redis://localhost:6379/0') }
  
  # Load cron jobs on server start
  config.on(:startup) do
    Sidekiq::Cron::Job.load_from_hash({
      'process_scheduled_newsletters' => {
        'cron' => '*/5 * * * *',  # Every 5 minutes
        'class' => 'ProcessScheduledNewslettersJob'
      }
    })
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch('REDIS_URL', 'redis://localhost:6379/0') }
end
