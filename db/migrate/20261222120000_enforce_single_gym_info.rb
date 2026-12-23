class EnforceSingleGymInfo < ActiveRecord::Migration[8.1]
  def change
    add_column :gym_infos, :singleton, :boolean, default: true, null: false
    add_index :gym_infos, :singleton, unique: true
  end
end
