module DashboardHelper
  def header_mapping
    {
      "today" => "Today's",
      "week" => "Weekly",
      "month" => "Monthly"
    }
  end

  def period_link(label, value)
    active =
      params[:period] == value ||
      (value == "today" && params[:period].blank?)

    classes = "px-2 py-1 transition-colors font-semibold " + active_nav_classes(active)

    link_to label, authenticated_root_path(period: value), class: classes
  end

  def date_nav_link(direction, period, start_date)
    target_date =
      case period
      when "week"  then direction == :prev ? start_date - 1.week  : start_date + 1.week
      when "month" then direction == :prev ? start_date - 1.month : start_date + 1.month
      else              direction == :prev ? start_date - 1.day   : start_date + 1.day
      end

    icon = direction == :prev ? "‹" : "›"
    arrow_classes = "px-1 py-1 transition-colors font-bold text-xl leading-none " \
                    "text-[var(--foreground-color)] hover:text-[var(--foreground-color-titles)]"

    link_to icon,
            authenticated_root_path(period: period, date: target_date.iso8601),
            class: arrow_classes
  end

  def formatted_display_date(period, start_date, end_date)
    case period
    when "week"  then "#{start_date.strftime("%b %-d")} – #{end_date.strftime("%b %-d")}"
    when "month" then start_date.strftime("%B %Y")
    else              start_date.strftime("%b %-d, %Y")
    end
  end
end
