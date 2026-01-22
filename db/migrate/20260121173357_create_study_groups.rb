class CreateStudyGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :study_groups do |t|
      t.string :name, null: false
      t.text :description
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.boolean :is_public, default: true
      t.string :invite_code, null: false

      t.timestamps
    end

    add_index :study_groups, :invite_code, unique: true
    add_index :study_groups, :is_public
  end
end
