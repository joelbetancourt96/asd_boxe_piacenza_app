class AddBoxersListingIndexToProfiles < ActiveRecord::Migration[8.1]
  def change
    add_index :profiles, [ :profile_type, :last_name, :first_name ],
              name: "index_profiles_on_profile_type_and_names"
  end
end
