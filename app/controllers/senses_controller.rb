class SensesController < ApplicationController
  before_action :set_sense, only: %i[ show edit update destroy ]

  # GET /senses or /senses.json
  def index
    @senses = Sense.all
  end

  # GET /senses/1 or /senses/1.json
  def show
  end

  # GET /senses/new
  def new
    @sense = Sense.new
  end

  # GET /senses/1/edit
  def edit
  end

  # POST /senses or /senses.json
  def create
    @sense = Sense.new(sense_params)

    respond_to do |format|
      if @sense.save
        format.html { redirect_to @sense, notice: "Sense was successfully created." }
        format.json { render :show, status: :created, location: @sense }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @sense.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /senses/1 or /senses/1.json
  def update
    respond_to do |format|
      if @sense.update(sense_params)
        format.html { redirect_to @sense, notice: "Sense was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @sense }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @sense.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /senses/1 or /senses/1.json
  def destroy
    @sense.destroy!

    respond_to do |format|
      format.html { redirect_to senses_path, notice: "Sense was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_sense
      @sense = Sense.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def sense_params
      params.fetch(:sense, {})
    end
end
