# frozen_string_literal: true

class PonyExpressResponsesController < ApplicationController
  before_action :require_sign_in

  def update
    response = current_player.pony_express_response || current_player.build_pony_express_response
    if response.update(response_params)
      redirect_to root_path(anchor: 'pony-express-poll'), notice: t('.saved'), status: :see_other
    else
      redirect_to root_path(anchor: 'pony-express-poll'), alert: t('.invalid'), status: :see_other
    end
  end

  private

  def response_params
    params.expect(pony_express_response: %i[interest december26 january1 january2 start_preference])
  end
end
