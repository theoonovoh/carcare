class DashboardController < ApplicationController
def index
  @vehicles = current_user.vehicles.order(created_at: :desc)
  @upcoming_reminders = Reminder.includes(:vehicle)
                                .where(vehicle: @vehicles)
                                .upcoming
                                .order(reminder_date: :asc)
                                .limit(5)
end
end