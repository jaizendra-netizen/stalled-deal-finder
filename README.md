# stalled-deal-finder

A small Ruby command-line tool and library that finds the deals stuck in your [sales pipeline](https://www.onegtmlab.dev/glossary/sales-pipeline).
Give it a deals CSV with the date each deal entered its current stage and a day limit per stage; it lists every deal that has been in its stage longer than
the limit, biggest first, and shows how much of the pipeline value sits in stalled deals. Offline and deterministic.
Built by [OneGTMLab](https://www.onegtmlab.dev/glossary/sales-pipeline) (GTM engineering for B2B teams).

## Install

```bash
gem install stalled-deal-finder
```

## Use

```csv
deal,stage,amount,stage_entered
Acme,discovery,20000,2026-10-01
Beta,proposal,"50,000",2026-11-10
Cobalt,proposal,30000,2026-10-20
Delta,commit,10000,2026-11-20
```

```bash
stalled-deal-finder deals.csv --as-of 2026-11-28 --limits discovery=14,proposal=21
```

```
deal           stage          amount   days  limit
Cobalt         proposal        30000     39     21
Acme           discovery       20000     58     14
2 of 4 deals stalled, 50000 of 110000 in stalled deals (45.5%)
```

A stage without a limit uses `--default-days` (30). A deal exactly at its limit is not stalled; one day over is. `--as-of` defaults to today. A missing column, a
date that is not `YYYY-MM-DD` or a bad option stops with `error: ...` and exit code 1; no arguments prints usage and exits 2.

## Test

```bash
ruby test/run.rb
```

MIT licence.
