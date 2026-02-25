class ActivitiesController < ApplicationController
  before_action :set_activity, only: %i[ show edit update destroy ]

  # GET /activities or /activities.json
  def index
    per_page = 10
    @current_page = (params[:page] || 1).to_i
    @current_page = 1 if @current_page < 1
    @activities = current_user.activities
                               .order(occurred_on: :desc, id: :desc)
                               .offset((@current_page - 1) * per_page)
                               .limit(per_page)
    @total_pages = (current_user.activities.count / per_page.to_f).ceil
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

    @extensions = extensions_for_sense(@activity.sense_id)
    render layout: 'modal'
  end

  # GET /activities/1/edit
  def edit
    @extensions = extensions_for_sense(@activity.sense_id)
    render layout: 'modal'
  end

  # POST /activities or /activities.json
  def create
    if params[:extension_id].present? && params[:activity].blank?
      quick_add_activity
    else
      @activity = current_user.activities.new(activity_params)

      if @activity.save
        flash[:notice] = "Activity added successfully!"
        respond_to do |format|
          format.turbo_stream
          format.html { redirect_to dashboard_path }
        end
      else
        @extensions = extensions_for_sense(@activity.sense_id)
        render :new, status: :unprocessable_entity, layout: "modal"
      end
    end
  end

  # PATCH/PUT /activities/1 or /activities/1.json
  def update
    if @activity.update(activity_params)
      flash[:notice] = "Activity updated successfully!"
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to dashboard_path }
      end
    else
      @extensions = extensions_for_sense(@activity.sense_id)
      render :edit, status: :unprocessable_entity, layout: "modal"
    end
  end

  # DELETE /activities/1 or /activities/1.json
  def destroy
    @activity.destroy!

    respond_to do |format|
      format.html { redirect_back_or_to activities_path, notice: "Activity was successfully destroyed.", status: :see_other }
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
    permitted = params.require(:activity).permit(:duration, :duration_unit, :occurred_on, :extension_id, :sense_id, :notes)
    if permitted[:duration_unit] == "hours"
      permitted[:duration] = (permitted[:duration].to_f * 60).round
    end
    permitted.except(:duration_unit)
  end

  def quick_add_activity
    extension_id = params[:extension_id].to_i
    sense_id = params[:sense_id].to_i
    duration = params[:duration].to_i

    extension = current_user.extensions.find_by(id: extension_id)
    sense = current_user.senses.find_by(id: sense_id)

    unless extension && sense
      redirect_to dashboard_path
      return
    end

    today = Date.today
    existing = current_user.activities.find_by(extension_id: extension_id, sense_id: sense_id, occurred_on: today)

    if existing
      new_duration = existing.duration + duration
      existing.update!(duration: new_duration)
      flash[:notice] = "Total today: #{new_duration}m"
    else
      current_user.activities.create!(
        extension: extension,
        sense: sense,
        duration: duration,
        occurred_on: today
      )
      flash[:notice] = "Added time!"
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to dashboard_path }
    end
  end

  def extensions_for_sense(sense_id)
    if sense_id.present?
      current_user.extensions.joins(:impacts).where(impacts: { sense_id: sense_id })
    else
      current_user.extensions
    end
  end
end
