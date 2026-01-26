class ActivitiesController < ApplicationController
  before_action :set_activity, only: %i[ show edit update destroy ]
  before_action :set_sense, only: %i[ new_inline ]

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
  end

  # GET /activities/new_inline
  def new_inline
    @activity = Activity.new(sense: @sense, occurred_on: Date.today)
    # Pre-select extension if provided
    if params[:extension_id].present?
      @activity.extension_id = params[:extension_id]
    end
    @extensions = current_user.extensions
    render :inline_form, locals: { mode: :new }
  end

  # GET /activities/1/edit
  def edit
  end

  # POST /activities or /activities.json
  def create
    # Check if this is an inline form submission
    if params[:activity].present?
      @activity = current_user.activities.new(activity_params)
      
      respond_to do |format|
        if @activity.save
          format.html { redirect_to_sense_card(@activity.sense_id, "Activity added successfully!") }
          format.json { render :show, status: :created, location: @activity }
        else
          @sense = @activity.sense || current_user.senses.find(params[:activity][:sense_id])
          @extensions = current_user.extensions
          format.html { render :inline_form, locals: { mode: :new }, status: :unprocessable_entity }
          format.json { render json: @activity.errors, status: :unprocessable_entity }
        end
      end
    else
      # Legacy create action for backward compatibility
      @extension = current_user.extensions.find(params[:extension_id])
      @sense = current_user.senses.find(params[:sense_id])

      @activity = current_user.activities.find_or_initialize_by(
        extension: @extension,
        sense: @sense,
        occurred_on: Date.today
      )

      @activity.duration ||= 0
      @activity.duration += params[:duration].to_i

      if @activity.save
        redirect_to dashboard_path, notice: "Added time! Total today: #{@activity.duration}m"
      else
        redirect_to dashboard_path, alert: @activity.errors.full_messages.to_sentence
      end
    end
  end

  # PATCH/PUT /activities/1 or /activities/1.json
  def update
    respond_to do |format|
      if @activity.update(activity_params)
        format.html { redirect_to_sense_card(@activity.sense_id, "Activity was successfully updated.") }
        format.json { render :show, status: :ok, location: @activity }
      else
        @sense = @activity.sense
        @extensions = current_user.extensions
        format.html { render :inline_form, locals: { mode: :edit }, status: :unprocessable_entity }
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

  def set_sense
    @sense = current_user.senses.find(params[:sense_id])
  end

  # Only allow a list of trusted parameters through.
  def activity_params
    params.require(:activity).permit(:duration, :occurred_on, :extension_id, :sense_id, :notes)
  end

  # Helper to redirect to dashboard with sense card refresh
  def redirect_to_sense_card(sense_id, notice_message)
    redirect_to dashboard_path(sense_id: sense_id, refresh_card: true), notice: notice_message
  end
end
