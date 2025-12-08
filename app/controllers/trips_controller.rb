class TripsController < ApplicationController
  def index
  end

  def create
    @result = Openai::TravelCurator.new(trip_params).call

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to trips_path }
    end
  end

  private

  def trip_params
    params.except(:authenticity_token, :controller, :action).permit(:destination, :days, :budget, :trip_type)
  end
end

