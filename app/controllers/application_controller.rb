class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :set_vehicles, if: :user_signed_in?
  
  private
  
  def set_vehicles
    @vehicles = current_user.vehicles if user_signed_in?
  end
end