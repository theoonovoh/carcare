class MaintenanceMailer < ApplicationMailer
    def maintenance_reminder(reminder)
      @reminder = reminder
      @vehicle = reminder.vehicle
      @user = @vehicle.user
      
      mail(
        to: @user.email,
        subject: "Vehicle Maintenance Reminder: #{@reminder.title}"
      )
    end
    
    def mileage_update_reminder(vehicle)
      @vehicle = vehicle
      @user = vehicle.user
      @last_update = vehicle.updated_at
      
      mail(
        to: @user.email,
        subject: "Please update your vehicle's mileage"
      )
    end
  end