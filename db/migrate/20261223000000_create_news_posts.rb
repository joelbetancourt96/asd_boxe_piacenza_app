class CreateNewsPosts < ActiveRecord::Migration[8.1]
  def change
    create_table :news_posts do |t|
      t.string :title, null: false, limit: 120
      t.date :event_date, null: false
      t.text :description

      t.timestamps
    end

    add_index :news_posts, :event_date
  end
end
