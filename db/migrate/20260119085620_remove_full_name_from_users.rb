class RemoveFullNameFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :full_name, :string
  end
end
