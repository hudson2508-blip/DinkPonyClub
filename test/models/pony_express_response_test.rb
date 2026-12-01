require 'test_helper'

class PonyExpressResponseTest < ActiveSupport::TestCase
  test 'one response per player' do
    PonyExpressResponse.create!(player: players(:ada), interest: 'yes')
    duplicate = PonyExpressResponse.new(player: players(:ada), interest: 'maybe')

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:player_id], 'has already been taken'
  end

  test 'declining clears dates and time preferences' do
    response = PonyExpressResponse.create!(player: players(:ada), interest: 'no', december26: true,
                                           january1: true, january2: true, start_preference: 'one')

    assert_not response.december26
    assert_not response.january1
    assert_not response.january2
    assert_equal 'either', response.start_preference
  end

  test 'rejects unknown interest or start preference' do
    response = PonyExpressResponse.new(player: players(:ada), interest: 'other', start_preference: 'midnight')

    assert_not response.valid?
    assert_predicate response.errors[:interest], :any?
    assert_predicate response.errors[:start_preference], :any?
  end
end
