class AddUniqueIndexToAthleteDetailsFpiCardId < ActiveRecord::Migration[8.1]
  def change
    add_index :athlete_details, :fpi_card_id, unique: true
  end
end
