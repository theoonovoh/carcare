class Reminder < ApplicationRecord
    belongs_to :vehicle
  
    enum reminder_type: {
      oil_change: 0, 
      service: 1, 
      registration: 2,
      inspection: 3,
      tire_rotation: 4,
      custom: 5
    }
  
    validates :title, :reminder_date, presence: true
    validates :mileage_threshold, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
    
    scope :upcoming, -> { where('reminder_date <= ? AND notification_sent = ?', 30.days.from_now, false) }
    scope :overdue, -> { where('reminder_date < ? AND notification_sent = ?', Date.today, false) }
    
    def due?
      return true if reminder_date <= Date.today
      return true if mileage_threshold.present? && vehicle.current_mileage >= mileage_threshold
      false
    end
    
    def create_next_reminder
      return unless is_recurring && recurrence_interval.present?
      
      vehicle.reminders.create(
        reminder_type: reminder_type,
        title: title,
        description: description,
        reminder_date: reminder_date + recurrence_interval.months,
        mileage_threshold: mileage_threshold.present? ? mileage_threshold + (reminder_type == 'oil_change' ? 5000 : 10000) : nil,
        is_recurring: true,
        recurrence_interval: recurrence_interval,
        notification_sent: false
      )
    end
  end