class CreateTopics < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.string :title, null: false
      t.text :description
      t.references :study_group, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.integer :position, default: 0

      t.timestamps
    end

    add_index :topics, [ :study_group_id, :position ]
  end
end
