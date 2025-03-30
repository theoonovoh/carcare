class MaintenanceNotifierJob < ApplicationJob
    queue_as :critical
  
    def perform(reminder_id)
      reminder = Reminder.find_by(id: reminder_id)
      return unless reminder
      
      # Send email notification
      MaintenanceMailer.maintenance_reminder(reminder).deliver_now
      
      # Update reminder to prevent duplicate notifications
      reminder.update(notification_sent: true)
      
      # If reminder is recurring, create the next reminder
      reminder.create_next_reminder if reminder.is_recurring
    end
  end