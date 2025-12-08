class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.string :state
      t.column :player_hand, :jsonb
      t.column :dealer_hand, :jsonb
      t.column :deck, :jsonb
      t.string :result

      t.timestamps
    end
  end
end
