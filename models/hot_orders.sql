-- DETECTOR TARGET: no_incremental_on_hot_model
-- A full-refresh `table` rebuilt on every run (run_history.sh loops it with --full-refresh),
-- so each run reprocesses all history. Trips the detector once it clears $50 attributed
-- compute over >=20 runs. Clustered on o_orderdate so it does NOT also trip the clustering
-- detector — keeping the two signals on separate models.
--
-- Tune: raise LOOPCOST_TPCH_SCHEMA (…tpch_sf10 -> _sf100 -> _sf1000) or the loop count until
-- 20+ runs accumulate >$50 at your trial's credit rate.
{{ config(materialized='table', cluster_by=['o_orderdate']) }}

select
    o_orderkey,
    o_custkey,
    o_orderstatus,
    o_totalprice,
    o_orderdate,
    o_orderpriority,
    o_clerk
from {{ env_var('LOOPCOST_TPCH_SCHEMA', 'snowflake_sample_data.tpch_sf100') }}.orders
