class AllowNullUserIdOnProfiles < ActiveRecord::Migration[8.1]
  def change
    change_column_null :profiles, :user_id, true
  end
end
