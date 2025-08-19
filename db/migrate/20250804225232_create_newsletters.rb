class CreateNewsletters < ActiveRecord::Migration[8.0]
  def change
    create_table :newsletters do |t|
      t.string :title
      t.text :content
      t.datetime :scheduled_at
      t.datetime :sent_at
      t.string :status

      t.timestamps
    end
  end
end
