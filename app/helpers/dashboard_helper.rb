module DashboardHelper
  def balance_title(view, date)
    today = Date.today
    case view
    when "week"
      if date.beginning_of_week == today.beginning_of_week
        "This Week's Balance"
      else
        "Balance for #{format_week_range(date.beginning_of_week, date.end_of_week)}"
      end
    when "month"
      if date.year == today.year && date.month == today.month
        "This Month's Balance"
      else
        "Balance for #{date.strftime('%B %Y')}"
      end
    else
      if date == today
        "Today's Balance"
      else
        "Balance for #{date.strftime('%b %-d, %Y')}"
      end
    end
  end

  def format_week_range(start_date, end_date)
    if start_date.year != end_date.year
      "#{start_date.strftime('%b %-d, %Y')} – #{end_date.strftime('%b %-d, %Y')}"
    elsif start_date.month == end_date.month
      "#{start_date.strftime('%b %-d')} – #{end_date.strftime('%-d, %Y')}"
    else
      "#{start_date.strftime('%b %-d')} – #{end_date.strftime('%b %-d, %Y')}"
    end
  end

  def view_link(label, value)
    active = params[:view] == value || (value == "today" && params[:view].blank?)
    classes = "px-2 py-1 transition-colors font-semibold " + active_nav_classes(active)
    link_to label, authenticated_root_path(view: value), class: classes
  end
end
