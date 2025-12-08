class AddBetAmountAndPlayerBalanceToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :bet_amount, :integer
    add_column :games, :player_balance, :integer
  end
end
