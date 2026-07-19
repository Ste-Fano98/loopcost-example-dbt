# loopcost-example-dbt

A small dbt project used to demonstrate what [Loopcost](https://loopcost.dev) does. Three
models on Snowflake, built against `snowflake_sample_data`:

| model | shape | why it's here |
|---|---|---|
| `hot_orders` | full-refresh table, rebuilt often | should be incremental |
| `big_unclustered` | ~147 GiB table, no clustering key | should be clustered |
| `healthy_incremental` | incremental, clustered | control — nothing should fire on it |

These models were written to be found. That's the point of a fixture: the detectors have
something known to detect, so the end-to-end path can be checked against a real warehouse
rather than a mock.

## What Loopcost did with it

Loopcost read this account's query history, attributed warehouse spend to each model, and
opened a pull request against this repository. The interesting one is the clustering fix.

`missing_clustering_key` can tell from metadata alone that `big_unclustered` is large and
unclustered — but not *which* column to cluster on. That lives in the `WHERE` clauses of
the queries that read the table. Loopcost read those, ranked the columns by how many
distinct queries filter on each, and found:

```
l_shipdate    6 queries
l_returnflag  3
l_linestatus  2
l_shipmode    2
```

So the PR sets `cluster_by=['l_shipdate']` — a measured choice, not a guess. The report
states the evidence: *"6 queries in the window filter on `l_shipdate`, the strongest
clustering candidate."*

Where no evidence supports a fix, Loopcost abstains and says why rather than guessing. The
incremental conversion on `hot_orders`, for example, is applied **commented out** — flipping
a model to incremental without an `is_incremental()` filter makes it append-only and
duplicates every row on each run, which is not a change any tool should make for you.

## Running it yourself

```bash
export SNOWFLAKE_ACCOUNT=... SNOWFLAKE_USER=... SNOWFLAKE_PASSWORD=...
dbt build
```

`profiles.yml` is env-var driven; no credentials are committed here. `macros/loopcost.sql`
is the query-tag macro that maps warehouse jobs back to dbt nodes — it's the same file
Loopcost ships, copied in.

## Note on naming

Some node identifiers read `costloop_validation`, from the project's former name. The
rename is cosmetic and doesn't affect the measurements above.
