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

  def date_nav_title_parts(period, date)
    today = Date.current
    current =
      case period
      when "week"  then today.beginning_of_week == date.beginning_of_week
      when "month" then today.year == date.year && today.month == date.month
      else              date == today
      end

    if current
      label = case period
              when "week"  then "This Week's"
              when "month" then "This Month's"
              else              "Today's"
              end
      {before: "", label: label, after: "Balance"}
    else
      {before: "Balance for", label: date_nav_label(period, date), after: ""}
    end
  end
end
