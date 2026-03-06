class TimelineController < ApplicationController
  def index
    year = parse_year(params[:year])
    date = parse_date(params[:date])
    service = TimelineService.new(current_user, year: year)

    render partial: "timeline/year", locals: {
      year: year,
      selected_date: date,
      active_dates: service.activity_dates.to_set
    }
  end

  private

  def parse_year(year_param)
    Integer(year_param.to_s)
  rescue ArgumentError, TypeError
    Date.today.year
  end

  def parse_date(date_param)
    Date.parse(date_param.to_s)
  rescue ArgumentError, TypeError
    nil
  end
end
