class Vehicle < ApplicationRecord
  belongs_to :user
  has_many :maintenance_records, dependent: :destroy
  has_many :reminders, dependent: :destroy

  validates :make, :model, :year, :license_plate, presence: true
  validates :current_mileage, numericality: { greater_than_or_equal_to: 0 }
  validates :year, numericality: { 
    only_integer: true, 
    greater_than_or_equal_to: 1900, 
    less_than_or_equal_to: Time.current.year + 1
  }

  def next_oil_change
    last_oil_change = maintenance_records.where(service_type: 'Oil Change')
                                         .order(date: :desc).first
    
    if last_oil_change.nil?
      return { mileage: current_mileage + 5000, date: 3.months.from_now.to_date }
    end
    
    {
      mileage: last_oil_change.mileage + 5000,
      date: last_oil_change.date + 3.months
    }
  end
  
  def next_service
    standard_service = maintenance_records.where(service_type: 'Standard Service')
                                          .order(date: :desc).first
    
    if standard_service.nil?
      return { mileage: current_mileage + 10000, date: 12.months.from_now.to_date }
    end
    
    {
      mileage: standard_service.mileage + 10000,
      date: standard_service.date + 12.months
    }
  end
  
  def maintenance_due?
    oil_change = next_oil_change
    service = next_service
    
    oil_due = current_mileage >= oil_change[:mileage] - 500 || Date.today >= oil_change[:date] - 14.days
    service_due = current_mileage >= service[:mileage] - 500 || Date.today >= service[:date] - 30.days
    
    oil_due || service_due
  end
end
