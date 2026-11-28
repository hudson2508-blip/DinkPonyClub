# frozen_string_literal: true

class PonyExpressResponse < ApplicationRecord
  DATES = {
    december26: Date.new(2026, 12, 26),
    january1: Date.new(2027, 1, 1),
    january2: Date.new(2027, 1, 2)
  }.freeze
  INTERESTS = %w[yes maybe no].freeze
  START_PREFERENCES = %w[either one two].freeze

  belongs_to :player

  validates :player_id, uniqueness: true
  validates :interest, inclusion: { in: INTERESTS }
  validates :start_preference, inclusion: { in: START_PREFERENCES }
  before_validation :clear_unavailable_dates

  scope :interested, -> { where(interest: %w[yes maybe]) }

  private

  def clear_unavailable_dates
    return unless interest == 'no'

    DATES.each_key { |key| self[key] = false }
    self.start_preference = 'either'
  end
end
