class MileageUpdateReminderJob < ApplicationJob
    queue_as :default
  
    def perform
      # Find vehicles that haven't been updated in 30 days
      outdated_vehicles = Vehicle.where('updated_at < ?', 30.days.ago)
      
      outdated_vehicles.find_each do |vehicle|
        MaintenanceMailer.mileage_update_reminder(vehicle).deliver_now
      end
    end
  end