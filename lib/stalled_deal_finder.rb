# frozen_string_literal: true

require 'csv'
require 'date'

# Finds open deals that have sat in their current stage longer than that stage allows.
module StalledDealFinder
  Deal = Struct.new(:name, :stage, :amount, :entered, :days, :limit, keyword_init: true)

  DEFAULT_LIMIT = 30

  module_function

  # "discovery=14,proposal=21" -> { 'discovery' => 14, 'proposal' => 21 }
  def parse_limits(text)
    text.to_s.split(',').to_h do |pair|
      k, v = pair.split('=', 2)
      raise ArgumentError, "bad limit #{pair.inspect}, use stage=days" if v.nil?

      [k.strip.downcase, Integer(v)]
    end
  end

  def number(value)
    Float(value.to_s.delete(',_ '))
  rescue ArgumentError
    0.0
  end

  def from_csv(text, as_of, limits = {}, default: DEFAULT_LIMIT)
    table = CSV.parse(text, headers: true, header_converters: ->(h) { h.to_s.strip.downcase })
    %w[deal stage stage_entered].each { |c| raise ArgumentError, "missing column #{c}" unless table.headers.include?(c) }
    table.map do |row|
      begin
        entered = Date.iso8601(row['stage_entered'].to_s.strip)
      rescue Date::Error
        raise ArgumentError, "bad date #{row['stage_entered'].inspect} for #{row['deal']}, use YYYY-MM-DD"
      end
      stage = row['stage'].to_s.strip.downcase
      Deal.new(name: row['deal'].to_s.strip, stage: stage, amount: number(row['amount']), entered: entered,
               days: (as_of - entered).to_i, limit: limits.fetch(stage, default))
    end
  end

  def stalled(deals)
    deals.select { |d| d.days > d.limit }.sort_by { |d| [-d.amount, -d.days] }
  end

  def render(deals)
    s = stalled(deals)
    out = +''
    out << format("%-14s %-10s %10s %6s %6s\n", 'deal', 'stage', 'amount', 'days', 'limit') unless s.empty?
    s.each { |d| out << format("%-14s %-10s %10.0f %6d %6d\n", d.name, d.stage, d.amount, d.days, d.limit) }
    total = deals.sum(&:amount)
    risk = s.sum(&:amount)
    out << "#{s.size} of #{deals.size} deals stalled, #{risk.round} of #{total.round} in stalled deals"
    out << format(' (%.1f%%)', total.zero? ? 0 : 100 * risk / total)
    out << "\n"
  end
end
