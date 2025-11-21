class CreateBooks < ActiveRecord::Migration[6.1]
  def change
    create_table :books do |t|
      t.string :isbn, null: false, index: { unique: true }
      t.string :title, null: false
      t.integer :publication_year
      t.integer :number_of_pages
      t.jsonb :raw_data, default: {}, null: false

      t.timestamps
    end
  end
end

