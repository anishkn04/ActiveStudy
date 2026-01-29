class CreateActivitySummaries < ActiveRecord::Migration[8.1]
  def change
    create_table :activity_summaries do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :period_start, null: false
      t.datetime :period_end, null: false
      t.jsonb :summary_data, default: {}
      t.boolean :read, default: false

      t.timestamps
    end

    add_index :activity_summaries, [ :user_id, :created_at ]
    add_index :activity_summaries, [ :user_id, :read ]
  end
end
