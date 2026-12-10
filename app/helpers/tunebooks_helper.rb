module TunebooksHelper
  def tunebook_sort_link(label, field, current_sort:, current_direction:)
    is_active = current_sort == field
    next_direction = is_active && current_direction == "asc" ? "desc" : "asc"
    indicator =
      if is_active
        current_direction == "asc" ? " ▲" : " ▼"
      else
        ""
      end

    link_to "#{label}#{indicator}",
            tunebook_path(sort: field, direction: next_direction, page: 1)
  end

  def tunebook_aria_sort(field, current_sort:, current_direction:)
    return "none" unless current_sort == field

    current_direction == "asc" ? "ascending" : "descending"
  end
end
