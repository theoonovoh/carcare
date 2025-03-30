class MaintenanceRecord < ApplicationRecord
    belongs_to :vehicle
  
    validates :service_type, :mileage, :date, presence: true
    validates :mileage, numericality: { greater_than_or_equal_to: 0 }
    validates :cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
    STANDARD_SERVICES = [
      'Oil Change', 
      'Tire Rotation', 
      'Brake Inspection', 
      'Transmission Service',
      'Air Filter Replacement',
      'Standard Service',
      'Other'
    ]
    
    after_create :update_vehicle_mileage, :create_next_reminder
    
    def update_vehicle_mileage
      if vehicle.current_mileage < mileage
        vehicle.update(current_mileage: mileage)
      end
    end
    
    def create_next_reminder
      case service_type
      when 'Oil Change'
        vehicle.reminders.create(
          reminder_type: :oil_change,
          title: 'Oil Change Due',
          description: 'Your vehicle is due for an oil change',
          reminder_date: date + 3.months,
          mileage_threshold: mileage + 5000,
          is_recurring: true,
          recurrence_interval: 3,
          notification_sent: false
        )
      when 'Standard Service'
        vehicle.reminders.create(
          reminder_type: :service,
          title: 'Regular Maintenance Due',
          description: 'Your vehicle is due for regular maintenance service',
          reminder_date: date + 12.months,
          mileage_threshold: mileage + 10000,
          is_recurring: true,
          recurrence_interval: 12,
          notification_sent: false
        )
      end
    end
  end
  