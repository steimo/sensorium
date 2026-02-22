class Settings::SensesController < Settings::BaseController
  before_action :set_sense, only: %i[edit update destroy]

  def index
    @senses = current_user.senses
    @sense = Sense.new
  end

  def edit
    render layout: "modal"
  end

  def create
    @sense = current_user.senses.new(sense_params)

    if @sense.save
      redirect_to settings_senses_path, notice: "Sense created."
    else
      @senses = current_user.senses.reload
      render :index, status: :unprocessable_entity
    end
  end

  def update
    if @sense.update(sense_params)
      redirect_to settings_senses_path, notice: "Sense updated."
    else
      render :edit, status: :unprocessable_entity, layout: "modal"
    end
  end

  def destroy
    @sense.destroy!
    redirect_to settings_senses_path, notice: "Sense deleted.", status: :see_other
  end

  private

  def set_sense
    @sense = current_user.senses.find(params.expect(:id))
  end

  def sense_params
    params.require(:sense).permit(:name, :description, :color)
  end
end
