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
      "#{start.strftime("%-d %b")} – #{finish.strftime("%-d %b %Y")}"
    when "month"
      date.strftime("%B %Y")
    else
      date.strftime("%-d %b %Y")
    end
  end
end
