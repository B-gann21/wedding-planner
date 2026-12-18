class AllowMultipleWeddingPosts < ActiveRecord::Migration[8.1]
  def change
    remove_index :wedding_posts, :singleton_key
    remove_column :wedding_posts, :singleton_key, :integer
  end
end
