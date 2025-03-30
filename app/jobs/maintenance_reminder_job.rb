class MaintenanceReminderJob < ApplicationJob
    queue_as :default
  
    def perform
      # Check date-based reminders
      check_date_based_reminders
      
      # Check mileage-based reminders
      check_mileage_based_reminders
    end
    
    private
    
    def check_date_based_reminders
      upcoming_reminders = Reminder.includes(:vehicle)
                                  .where('reminder_date <= ? AND notification_sent = ?', 
                                          7.days.from_now, false)
      
      upcoming_reminders.find_each do |reminder|
        MaintenanceNotifierJob.perform_later(reminder.id)
      end
    end
    
    def check_mileage_based_reminders
      # This is a more complex check as we need to see if current mileage is close to threshold
      Reminder.includes(:vehicle)
             .where('mileage_threshold IS NOT NULL AND notification_sent = ?', false)
             .find_each do |reminder|
        
        if reminder.vehicle.current_mileage >= (reminder.mileage_threshold - 500)
          MaintenanceNotifierJob.perform_later(reminder.id)
        end
      end
    end
  end