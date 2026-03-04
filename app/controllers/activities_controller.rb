class ActivitiesController < ApplicationController
  before_action :set_activity, only: %i[ show edit update destroy ]

  # GET /activities or /activities.json
  def index
    per_page = 10
    @current_page = (params[:page] || 1).to_i
    @current_page = 1 if @current_page < 1
    @activities = current_user.activities
                               .order(started_at: :desc, id: :desc)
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
    permitted = params.require(:activity).permit(:duration, :duration_unit, :started_at, :ended_at, :extension_id, :sense_id, :notes)
    started = permitted[:started_at].present? ? (Time.zone.parse(permitted[:started_at].to_s) rescue nil) : nil
    ended   = permitted[:ended_at].present?   ? (Time.zone.parse(permitted[:ended_at].to_s)   rescue nil) : nil
    permitted[:duration] = if started && ended
      (ended - started).to_i
    else
      case permitted[:duration_unit]
      when "hours"   then (permitted[:duration].to_f * 3600).round
      when "minutes" then (permitted[:duration].to_f * 60).round
      else                permitted[:duration].to_i
      end
    end
    permitted.except(:duration_unit)
  end

  def quick_add_activity
    extension = current_user.extensions.find_by(id: params[:extension_id])
    sense = current_user.senses.find_by(id: params[:sense_id])
    now = Time.current

    redirect_to(dashboard_path) and return unless extension && sense

    current_user.activities.create!(
      extension: extension,
      sense: sense,
      duration: params[:duration].to_i,
      started_at: now - params[:duration].to_i,
      ended_at: now
    )
    flash[:notice] = "Added time!"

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
