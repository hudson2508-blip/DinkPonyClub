require 'test_helper'

class PonyExpressResponsesControllerTest < ActionDispatch::IntegrationTest
  test 'requires login to respond' do
    assert_no_difference('PonyExpressResponse.count') do
      patch pony_express_response_path, params: { pony_express_response: { interest: 'yes' } }
    end

    assert_redirected_to root_path
  end

  test 'binds response to signed in player and supports updates' do
    sign_in(players(:ada))
    patch pony_express_response_path, params: {
      pony_express_response: { interest: 'yes', january2: '1', january1: '1', player_id: players(:grace).id }
    }

    assert_equal players(:ada), PonyExpressResponse.sole.player
    assert PonyExpressResponse.sole.january2
    assert PonyExpressResponse.sole.january1
    patch pony_express_response_path, params: { pony_express_response: { interest: 'maybe', january2: '0' } }

    assert_equal 1, PonyExpressResponse.count
    assert_not PonyExpressResponse.sole.january2
  end

  test 'rejects invalid update and preserves saved answer' do
    sign_in(players(:ada))
    response = PonyExpressResponse.create!(player: players(:ada), interest: 'yes', january2: true)
    patch pony_express_response_path, params: { pony_express_response: { interest: 'invalid' } }

    assert_equal 'yes', response.reload.interest
    assert response.january2
    assert flash[:alert]
  end

  test 'home displays the saved selections without other player responses' do
    PonyExpressResponse.create!(player: players(:grace), interest: 'yes', january1: true)
    PonyExpressResponse.create!(player: players(:ada), interest: 'maybe', january2: true)
    sign_in(players(:ada))
    get root_path

    assert_select '#pony_express_response_interest_maybe[checked]'
    assert_select '#pony_express_response_january2[checked]'
    assert_select '#poll-results-heading', count: 0
    assert_select '#pony_express_response_december26', count: 0
    assert_select '#pony_express_response_start_preference', count: 0
  end

  test 'admin sees date totals and individual responses' do
    PonyExpressResponse.create!(player: players(:grace), interest: 'yes', january1: true)
    sign_in(players(:zoe))
    get root_path

    assert_select '#poll-results-heading'
    assert_select 'td', text: players(:grace).full_name
    assert_select 'p', text: '1 yes / 0 maybe'
  end

  private

  def sign_in(player)
    mock_google_auth(email: player.email)
    post '/auth/google_oauth2'
    follow_redirect!
  end
end
