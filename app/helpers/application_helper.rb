module ApplicationHelper
  def nav_link_classes(path, active_paths: [])
    base_classes = "pb-1 border-b-2 text-sm font-semibold tracking-wide transition-all duration-150"
    active_paths = Array(active_paths)
    active = current_page?(path) || active_paths.any? { |alternate| current_page?(alternate) }
    if active
      "#{base_classes} text-(--active-red) border-(--active-red)"
    else
      "#{base_classes} text-gray-500 border-transparent hover:text-(--active-red) hover:border-(--active-red)"
    end
  end
end
