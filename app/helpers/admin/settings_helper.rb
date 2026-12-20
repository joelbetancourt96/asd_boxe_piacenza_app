module Admin::SettingsHelper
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
end
