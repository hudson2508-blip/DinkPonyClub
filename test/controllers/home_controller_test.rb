require 'test_helper'

class HomeControllerTest < ActionDispatch::IntegrationTest
  include ActionView::RecordIdentifier

  test 'signed out shows a sign-in prompt and no league data' do
    get root_path

    assert_response :success
    assert_select 'a[href=?]', sign_in_path
    assert_select "##{dom_id(match_nights(:fall_upcoming))}", count: 0
    assert_select 'table', count: 0
  end

  test 'keeps match cards and availability off the homepage' do
    sign_in_as(players(:ada))

    get root_path

    assert_response :success
    assert_select '[id^=match_night_]', count: 0
    assert_select '#pony-express-poll'
  end

  test 'keeps standings off the homepage' do
    sign_in_as(players(:ada))

    get root_path

    assert_select 'tr[id^=standings_team_]', count: 0
    assert_select 'a[href=?]', season_standings_path(seasons(:fall))
  end

  test 'shows no card when nothing is coming up' do
    sign_in_as(players(:ada))

    travel_to(MatchNight.maximum(:played_on) + 1.day) { get root_path }

    assert_select '[id^=match_night_]', count: 0
    assert_select "tr##{dom_id(teams(:alpha), :standings)}", count: 0
  end

  test 'skips a canceled night when picking what is up next' do
    sign_in_as(players(:ada))
    match_nights(:fall_upcoming).update!(canceled: true)

    get root_path

    assert_select "##{dom_id(match_nights(:fall_upcoming))}", count: 0
  end

  test 'signed in sees Pony Express instead of the old lineups banner' do
    sign_in_as(players(:ada))

    get root_path

    assert_select 'img[alt=?]', I18n.t('pony_express.image_alt')
    assert_select 'img[alt=?]', I18n.t('home.index.banner_alt'), count: 0
  end

  test 'signed in during another season hides the lineups banner' do
    sign_in_as(players(:ada))

    get root_path(season: seasons(:summer))

    assert_select 'img[alt=?]', I18n.t('home.index.banner_alt'), count: 0
  end

  test 'signed out hides the lineups banner' do
    get root_path

    assert_select 'img[alt=?]', I18n.t('home.index.banner_alt'), count: 0
  end
end
