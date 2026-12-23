class AddIsVisibleToNewsPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :news_posts, :is_visible, :boolean, default: true, null: false
    add_index :news_posts, [ :is_visible, :event_date ]
  end
end
