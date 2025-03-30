set :output, "log/cron_log.log"
set :environment, "production"

every 1.day, at: '6:00 am' do
  runner "MaintenanceReminderJob.perform_now"
end

every 1.week do
  runner "MileageUpdateReminderJob.perform_now"
end
