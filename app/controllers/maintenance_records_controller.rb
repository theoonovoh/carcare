class MaintenanceRecordsController < ApplicationController
  before_action :set_vehicle
  before_action :set_maintenance_record, only: [:show, :edit, :update, :destroy]

  def index
    @maintenance_records = @vehicle.maintenance_records.order(date: :desc)
  end

  def new
    @maintenance_record = @vehicle.maintenance_records.build
  end

  def create
    @maintenance_record = @vehicle.maintenance_records.build(maintenance_record_params)
    
    if @maintenance_record.save
      redirect_to vehicle_path(@vehicle), notice: 'Maintenance record was successfully added.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @maintenance_record.update(maintenance_record_params)
      redirect_to vehicle_path(@vehicle), notice: 'Maintenance record was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @maintenance_record.destroy
    redirect_to vehicle_path(@vehicle), notice: 'Maintenance record was successfully removed.'
  end

  private

  def set_vehicle
    @vehicle = current_user.vehicles.find(params[:vehicle_id])
  end

  def set_maintenance_record
    @maintenance_record = @vehicle.maintenance_records.find(params[:id])
  end

  def maintenance_record_params
    params.require(:maintenance_record).permit(:service_type, :date, :mileage, :cost, :performed_by, :notes)
  end
end