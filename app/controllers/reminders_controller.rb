class RemindersController < ApplicationController
  before_action :set_vehicle
  before_action :set_reminder, only: [:edit, :update, :destroy, :dismiss]

  def index
    @reminders = @vehicle.reminders.order(reminder_date: :asc)
  end

  def new
    @reminder = @vehicle.reminders.build
  end

  def create
    @reminder = @vehicle.reminders.build(reminder_params)
    
    if @reminder.save
      redirect_to vehicle_path(@vehicle), notice: 'Reminder was successfully created.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @reminder.update(reminder_params)
      redirect_to vehicle_path(@vehicle), notice: 'Reminder was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @reminder.destroy
    redirect_to vehicle_path(@vehicle), notice: 'Reminder was successfully removed.'
  end
  
  def dismiss
    if @reminder.update(notification_sent: true)
      # If recurring, create next reminder
      @reminder.create_next_reminder if @reminder.is_recurring
      
      redirect_to vehicle_path(@vehicle), notice: 'Reminder marked as completed.'
    else
      redirect_to vehicle_path(@vehicle), alert: 'Error updating reminder.'
    end
  end

  private

  def set_vehicle
    @vehicle = current_user.vehicles.find(params[:vehicle_id])
  end

  def set_reminder
    @reminder = @vehicle.reminders.find(params[:id])
  end

  def reminder_params
    params.require(:reminder).permit(:reminder_type, :title, :description, :reminder_date, 
                                     :mileage_threshold, :is_recurring, :recurrence_interval)
  end
end