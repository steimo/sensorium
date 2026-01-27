class ActivitiesController < ApplicationController
  before_action :set_activity, only: %i[ show edit update destroy ]

  # GET /activities or /activities.json
  def index
    @activities = Activity.all
  end

  # GET /activities/1 or /activities/1.json
  def show
  end

  # GET /activities/new
  def new
    @activity = Activity.new

    # Pre-populate sense if provided
    if params[:sense_id].present?
      @activity.sense_id = params[:sense_id]
      @sense = current_user.senses.find(params[:sense_id])
    end

    @extensions = current_user.extensions
    render layout: 'modal'
  end

  # GET /activities/1/edit
  def edit
  end

  # POST /activities or /activities.json
  def create
    @activity = current_user.activities.new(activity_params)

    if @activity.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.update('modal', ''), notice: "Activity added successfully!"
        end
        format.html { redirect_to dashboard_path, notice: "Activity added successfully!" }
      end
    else
      @extensions = current_user.extensions
      render :new, status: :unprocessable_entity, layout: "modal"
    end
  end

  # PATCH/PUT /activities/1 or /activities/1.json
  def update
    respond_to do |format|
      if @activity.update(activity_params)
        format.html { redirect_to @activity, notice: "Activity was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @activity }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @activity.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /activities/1 or /activities/1.json
  def destroy
    @activity.destroy!

    respond_to do |format|
      format.html { redirect_to activities_path, notice: "Activity was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_activity
    @activity = Activity.find(params.expect(:id))
  end

  # Only allow a list of trusted parameters through.
  def activity_params
    params.require(:activity).permit(:duration, :occurred_on, :extension_id, :sense_id, :notes)
  end
end
