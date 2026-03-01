class Settings::ImpactsController < Settings::BaseController
  before_action :set_impact, only: %i[update destroy]

  def create
    extension = current_user.extensions.find(impact_params[:extension_id])
    primary = extension.impacts.empty?
    impact = extension.impacts.new(sense_id: impact_params[:sense_id], primary: primary)

    if impact.save
      redirect_to settings_extensions_path, notice: "Impact added."
    else
      redirect_to settings_extensions_path, alert: impact.errors.full_messages.to_sentence
    end
  end

  def update
    # Wrap in transaction so clearing primary and setting new primary are atomic
    ActiveRecord::Base.transaction do
      if ActiveModel::Type::Boolean.new.cast(impact_update_params[:primary])
        @impact.extension.impacts.update_all(primary: false)
        @impact.reload
      end

      @impact.update!(impact_update_params)
    end

    redirect_to settings_extensions_path, notice: "Impact updated."
  rescue ActiveRecord::RecordInvalid
    redirect_to settings_extensions_path, alert: @impact.errors.full_messages.to_sentence
  end

  def destroy
    @impact.destroy!
    redirect_to settings_extensions_path, notice: "Impact removed.", status: :see_other
  end

  private

  def set_impact
    @impact = Impact.joins(:extension)
                    .where(extensions: { user_id: current_user.id })
                    .find(params.expect(:id))
  end

  def impact_params
    params.require(:impact).permit(:sense_id, :extension_id)
  end

  def impact_update_params
    params.require(:impact).permit(:primary)
  end
end
