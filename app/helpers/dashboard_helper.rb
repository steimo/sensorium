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

    classes = "px-3 py-1 transition-colors " +
              (active ? "font-semibold text-[var(--foreground-color-titles)] underline decoration-2 underline-offset-4" : "font-semibold text-[var(--foreground-color)] hover:text-[var(--foreground-color-titles)]")

    link_to label, authenticated_root_path(period: value), class: classes
  end
end
