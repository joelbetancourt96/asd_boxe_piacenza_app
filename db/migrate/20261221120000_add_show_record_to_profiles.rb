class AddShowRecordToProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :profiles, :show_record, :boolean, default: false, null: false
  end
end
