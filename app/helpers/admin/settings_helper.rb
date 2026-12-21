module Admin::SettingsHelper
  COURSE_WEEKDAYS = %i[monday tuesday wednesday thursday friday].freeze

  def admin_boxers_state(q: @search_query, sort: @sort_column, direction: @sort_direction, page: nil)
    state = {}
    state[:q] = q if q.present?
    state[:sort] = sort if sort.present? && sort != "last_name"
    state[:direction] = direction if direction.present? && direction != "asc"
    state[:page] = page if page.present? && page > 1
    state
  end

  def admin_settings_list_path(**state)
    admin_settings_path(**admin_boxers_state(**state), anchor: "pugili")
  end

  def admin_settings_sort_path(column)
    direction = @sort_column == column && @sort_direction == "asc" ? "desc" : "asc"
    admin_settings_list_path(sort: column, direction: direction)
  end

  def admin_course_days(course)
    labels = COURSE_WEEKDAYS.select { |day| course.public_send(day) }
                           .map { |day| t("courses.weekdays.#{day}") }

    labels.any? ? labels.join(" - ") : "—"
  end

  # Compact page list: first, last and a window around the current page,
  # with :gap markers for the skipped ranges. Keeps mobile pagination compact.
  def admin_boxers_pagination_items(current_page, total_pages)
    return (1..total_pages).to_a if total_pages <= 5

    window_start = [ current_page - 1, 1 ].max
    window_end = [ current_page + 1, total_pages ].min

    items = []
    items << 1 unless window_start <= 1
    items << :gap if window_start > 2
    items.concat((window_start..window_end).to_a)
    items << :gap if window_end < total_pages - 1
    items << total_pages unless window_end >= total_pages
    items
  end
end
