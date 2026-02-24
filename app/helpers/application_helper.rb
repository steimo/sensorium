module ApplicationHelper
  def active_nav_classes(active)
    if active
      "text-[var(--foreground-color-titles)] underline decoration-2 underline-offset-4"
    else
      "text-[var(--foreground-color)] hover:text-[var(--foreground-color-titles)]"
    end
  end

  def format_duration(minutes)
    minutes = minutes.to_i
    return "0 min" if minutes <= 0

    hours = minutes / 60
    mins  = minutes % 60

    if hours > 0 && mins > 0
      "#{hours} hr #{mins} min"
    elsif hours > 0
      "#{hours} hr"
    else
      "#{mins} min"
    end
  end
end
