# frozen_string_literal: true

require_relative '../lib/stalled_deal_finder'
$fail = 0
def check(name, ok)
  puts "#{ok ? 'ok  ' : 'FAIL'} #{name}"
  $fail += 1 unless ok
end
S = StalledDealFinder
csv = "deal,stage,amount,stage_entered\nAcme,discovery,20000,2026-10-01\nBeta,proposal,\"50,000\",2026-11-10\nCobalt,proposal,30000,2026-10-20\nDelta,commit,10000,2026-11-20\n"
limits = S.parse_limits('discovery=14,proposal=21')
deals = S.from_csv(csv, Date.new(2026, 11, 28), limits)
check 'days in stage', deals[0].days == 58 && deals[1].days == 18
check 'limit per stage', deals[0].limit == 14 && deals[1].limit == 21 && deals[3].limit == 30
st = S.stalled(deals)
check 'stalled are Acme and Cobalt', st.map(&:name) == %w[Cobalt Acme] || st.map(&:name) == %w[Acme Cobalt]
check 'biggest first', st.first.name == 'Cobalt' ? st.first.amount >= st.last.amount : false
check 'exactly at the limit is not stalled', S.stalled(S.from_csv("deal,stage,amount,stage_entered\nA,x,1,2026-11-14\n", Date.new(2026, 11, 28), { 'x' => 14 })).empty?
check 'one day over is stalled', S.stalled(S.from_csv("deal,stage,amount,stage_entered\nA,x,1,2026-11-13\n", Date.new(2026, 11, 28), { 'x' => 14 })).size == 1
check 'thousands separator parsed', deals[1].amount == 50_000
check 'bad date raises', (begin; S.from_csv("deal,stage,amount,stage_entered\nA,x,1,soon\n", Date.today); false; rescue ArgumentError; true; end)
check 'missing column raises', (begin; S.from_csv("deal,stage\nA,x\n", Date.today); false; rescue ArgumentError; true; end)
check 'bad limit raises', (begin; S.parse_limits('proposal'); false; rescue ArgumentError; true; end)
check 'summary line', S.render(deals).include?('2 of 4 deals stalled, 50000 of 110000')
puts S.render(deals)
exit $fail
