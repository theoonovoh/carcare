class ReminderService
    def self.create_standard_reminders(vehicle)
      # Create oil change reminder - typically every 3 months or 5000 miles
      vehicle.reminders.create(
        reminder_type: :oil_change,
        title: 'Oil Change Due',
        description: 'Your vehicle is due for an oil change',
        reminder_date: 3.months.from_now.to_date,
        mileage_threshold: vehicle.current_mileage + 5000,
        is_recurring: true,
        recurrence_interval: 3,
        notification_sent: false
      )
      
      # Create standard service reminder - typically yearly or 10000 miles
      vehicle.reminders.create(
        reminder_type: :service,
        title: 'Regular Maintenance Due',
        description: 'Your vehicle is due for regular maintenance service',
        reminder_date: 12.months.from_now.to_date,
        mileage_threshold: vehicle.current_mileage + 10000,
        is_recurring: true,
        recurrence_interval: 12,
        notification_sent: false
      )
      
      # Create tire rotation reminder - typically every 6 months or 6000-8000 miles
      vehicle.reminders.create(
        reminder_type: :tire_rotation,
        title: 'Tire Rotation Due',
        description: 'Your vehicle is due for a tire rotation',
        reminder_date: 6.months.from_now.to_date,
        mileage_threshold: vehicle.current_mileage + 6000,
        is_recurring: true,
        recurrence_interval: 6,
        notification_sent: false
      )
    end
  end
  