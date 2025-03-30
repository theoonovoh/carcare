class VehiclesController < ApplicationController

before_action :set_vehicle, only: [:show, :edit, :update, :destroy, :update_mileage]

  def index
    @vehicles = current_user.vehicles.order(created_at: :desc)
  end

  def show
    @maintenance_records = @vehicle.maintenance_records.order(date: :desc)
    @reminders = @vehicle.reminders.order(reminder_date: :asc)
    @upcoming_maintenance = determine_upcoming_maintenance
  end

  def new
    @vehicle = current_user.vehicles.build
  end

  def create
    @vehicle = current_user.vehicles.build(vehicle_params)
    
    if @vehicle.save
      # Create default reminders for new vehicle
      create_default_reminders
      redirect_to @vehicle, notice: 'Vehicle was successfully added.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @vehicle.update(vehicle_params)
      redirect_to @vehicle, notice: 'Vehicle was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @vehicle.destroy
    redirect_to vehicles_path, notice: 'Vehicle was successfully removed.'
  end

  def update_mileage
    if @vehicle.update(current_mileage: params[:vehicle][:current_mileage])
      # Check for mileage-based reminders
      check_mileage_reminders
      redirect_to @vehicle, notice: 'Mileage updated successfully.'
    else
      render :show
    end
  end

  private

  def set_vehicle
    @vehicle = current_user.vehicles.find(params[:id])
  end

  def vehicle_params
    params.require(:vehicle).permit(:make, :model, :year, :license_plate, :current_mileage, :vin, :purchase_date, :notes)
  end
  
  def determine_upcoming_maintenance
    next_oil_change = @vehicle.next_oil_change
    next_service = @vehicle.next_service
    
    {
      oil_change: {
        mileage: next_oil_change[:mileage],
        date: next_oil_change[:date],
        due: @vehicle.current_mileage >= next_oil_change[:mileage] - 500 || Date.today >= next_oil_change[:date] - 14.days
      },
      service: {
        mileage: next_service[:mileage],
        date: next_service[:date],
        due: @vehicle.current_mileage >= next_service[:mileage] - 500 || Date.today >= next_service[:date] - 30.days
      }
    }
  end
  
  def create_default_reminders
    # Oil change reminder - 3 months or 5000 miles
    @vehicle.reminders.create(
      reminder_type: :oil_change,
      title: 'Initial Oil Change',
      description: 'Your new vehicle is due for its first oil change',
      reminder_date: 3.months.from_now.to_date,
      mileage_threshold: @vehicle.current_mileage + 5000,
      is_recurring: true,
      recurrence_interval: 3,
      notification_sent: false
    )
    
    # Standard service - 1 year or 10000 miles
    @vehicle.reminders.create(
      reminder_type: :service,
      title: 'Initial Service Check',
      description: 'Your new vehicle is due for its first service check',
      reminder_date: 12.months.from_now.to_date,
      mileage_threshold: @vehicle.current_mileage + 10000,
      is_recurring: true,
      recurrence_interval: 12,
      notification_sent: false
    )
  end
  
  def check_mileage_reminders
    @vehicle.reminders.where(notification_sent: false).each do |reminder|
      next unless reminder.mileage_threshold.present?
      
      if @vehicle.current_mileage >= reminder.mileage_threshold
        # Send notification if not already sent
        MaintenanceNotifierJob.perform_later(reminder.id)
      end
    end
  end
end
