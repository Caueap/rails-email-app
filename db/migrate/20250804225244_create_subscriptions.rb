class CreateSubscriptions < ActiveRecord::Migration[8.0]
  def change
    create_table :subscriptions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :newsletter, null: false, foreign_key: true
      t.datetime :subscribed_at
      t.datetime :unsubscribed_at

      t.timestamps
    end
  end
end
