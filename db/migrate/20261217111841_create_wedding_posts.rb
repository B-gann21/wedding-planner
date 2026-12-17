class CreateWeddingPosts < ActiveRecord::Migration[8.1]
  def change
    create_table :wedding_posts do |t|
      t.string :title
      t.text :body
      t.string :location
      t.datetime :wedding_at
      t.datetime :wedding_ends_at
      t.datetime :rehearsal_at
      t.datetime :rehearsal_ends_at
      t.integer :singleton_key, null: false, default: 1

      t.timestamps
    end
    add_index :wedding_posts, :singleton_key, unique: true
  end
end
