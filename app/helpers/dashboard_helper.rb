module DashboardHelper
  def period_link(label, target_date)
    current_date = begin
      params[:date].present? ? Date.parse(params[:date]) : Date.current
    rescue ArgumentError, TypeError
      Date.current
    end
    active = current_date == target_date
    classes = "px-2 py-1 transition-colors font-semibold " + active_nav_classes(active)
    link_to label, authenticated_root_path(date: target_date.to_s), class: classes
  end

  def date_nav_title_parts(date)
    if date == Date.current
      {before: "", label: "Today's", after: "Balance"}
    else
      {before: "Balance for", label: date.strftime("%b %-d, %Y"), after: ""}
    end
  end
end
