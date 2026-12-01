require 'application_system_test_case'

class HomeTest < ApplicationSystemTestCase
  test 'saving Pony Express availability keeps the response on the homepage' do
    sign_in_as players(:ada), return_to: root_path

    within('#pony-express-poll') do
      choose 'pony_express_response_interest_yes'
      check 'pony_express_response_january2'
      click_button 'Save my response'

      assert_text 'Response saved. Make changes below whenever your plans change.'
      assert_selector '#pony_express_response_interest_yes:checked'
      assert_selector '#pony_express_response_january2:checked'
    end

    assert_current_path root_path
  end
end
