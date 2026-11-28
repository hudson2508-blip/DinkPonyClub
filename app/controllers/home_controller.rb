# frozen_string_literal: true

class HomeController < ApplicationController
  include SeasonScoped
  include UpNext

  def index
    load_pony_express
    return unless signed_in? && current_season

    @season = current_season
    load_up_next(@season)
    @rows = Standings.new(@season).rows
  end

  private

  def load_pony_express
    return unless signed_in?

    @pony_response = current_player.pony_express_response || current_player.build_pony_express_response
    @pony_responses = PonyExpressResponse.includes(:player).order(:created_at).to_a if admin?
  end
end
