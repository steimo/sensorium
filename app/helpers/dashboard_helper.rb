module DashboardHelper
  def header_mapping
    {
      "today" => "Today's",
      "week" => "Weekly",
      "month" => "Monthly"
    }
  end

  def period_link(label, value, date)
    active =
      params[:period] == value ||
      (value == "today" && params[:period].blank?)

    # "Today" always navigates to today; other periods preserve the reference date
    date_param = value == "today" ? nil : date.to_s

    classes = "px-2 py-1 transition-colors font-semibold " + active_nav_classes(active)

    link_to label, authenticated_root_path(period: value, date: date_param), class: classes
  end

  def prev_period_date(date, period)
    case period
    when "week"  then date - 7.days
    when "month" then date - 1.month
    else              date - 1.day
    end
  end

  def next_period_date(date, period)
    case period
    when "week"  then date + 7.days
    when "month" then date + 1.month
    else              date + 1.day
    end
  end

  def period_date_label(date, period, start_date, end_date)
    case period
    when "week"
      if start_date.month == end_date.month
        "#{start_date.strftime('%b %-d')} \u2013 #{end_date.strftime('%-d')}"
      else
        "#{start_date.strftime('%b %-d')} \u2013 #{end_date.strftime('%b %-d')}"
      end
    when "month"
      date.strftime("%B %Y")
    else
      date.strftime("%b %-d, %Y")
    end
  end
end
