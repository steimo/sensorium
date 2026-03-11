class Settings::ExtensionsController < Settings::BaseController
  before_action :set_extension, only: %i[edit update destroy]

  def index
    @extensions = current_user.extensions.includes(:impacts, :senses)
    @senses = current_user.senses
    @extension = Extension.new
  end

  def edit
    render layout: "modal"
  end

  def create
    @extension = current_user.extensions.new(extension_params)

    if @extension.save
      redirect_to settings_extensions_path, notice: "Extension created."
    else
      @extensions = current_user.extensions.reload.includes(:impacts, :senses)
      @senses = current_user.senses
      render :index, status: :unprocessable_entity
    end
  end

  def update
    if @extension.update(extension_params)
      redirect_to settings_extensions_path, notice: "Extension updated."
    else
      render :edit, status: :unprocessable_entity, layout: "modal"
    end
  end

  def destroy
    @extension.destroy!
    redirect_to settings_extensions_path, notice: "Extension deleted.", status: :see_other
  end

  private

  def set_extension
    @extension = current_user.extensions.find(params.expect(:id))
  end

  def extension_params
    params.require(:extension).permit(:name, :description, :temperature, :enhances, :obsolesces, :retrieves, :reverses)
  end
end
