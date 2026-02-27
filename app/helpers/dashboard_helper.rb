module DashboardHelper
  def period_link(label, value)
    active =
      params[:period] == value ||
      (value == "today" && params[:period].blank?)

    classes = "px-2 py-1 transition-colors font-semibold " + active_nav_classes(active)

    link_to label, authenticated_root_path(period: value), class: classes
  end

  def date_nav_label(period, date)
    case period
    when "week"
      start  = date.beginning_of_week
      finish = date.end_of_week
      "#{start.strftime("%b %-d")} – #{finish.strftime("%b %-d, %Y")}"
    when "month"
      date.strftime("%B %Y")
    else
      date.strftime("%b %-d, %Y")
    end
  end

  def date_nav_title(period, date)
    today = Date.current
    current_day   = date == today
    current_week  = today.beginning_of_week == date.beginning_of_week
    current_month = today.year == date.year && today.month == date.month

    case period
    when "week"  then current_week  ? "This Week's Balance" : "Balance for #{date_nav_label(period, date)}"
    when "month" then current_month ? "This Month's Balance" : "Balance for #{date_nav_label(period, date)}"
    else              current_day   ? "Today's Balance"      : "Balance for #{date_nav_label(period, date)}"
    end
  end
end
