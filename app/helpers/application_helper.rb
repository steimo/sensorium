module ApplicationHelper
  def active_nav_classes(active)
    if active
      "text-[var(--foreground-color-titles)] underline decoration-2 underline-offset-4"
    else
      "text-[var(--foreground-color)] hover:text-[var(--foreground-color-titles)]"
    end
  end
end
