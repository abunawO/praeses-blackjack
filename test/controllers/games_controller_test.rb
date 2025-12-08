require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  test "rejects create when bet exceeds balance" do
    post games_path, params: { game: { bet_amount: 200, player_balance: 100 } }

    assert_redirected_to new_game_path
    follow_redirect!
    assert_select ".alert", /Bet must be positive and cannot exceed your balance/
  end
end
