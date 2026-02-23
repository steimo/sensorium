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
end
