-- DETECTOR TARGET: missing_clustering_key
-- A large UNCLUSTERED table. A single build should clear the 100 GiB / $50 thresholds and
-- trip the detector (it does not require repeated runs). Built once by run_history.sh — this
-- is the expensive step, so keep it out of the hot loop.
--
-- Reality check: the detector's default is >=100 GiB of ACTIVE (compressed) bytes in
-- ACCOUNT_USAGE.TABLES. If your trial's copy lands under that, it won't be silently dropped —
-- it shows up under the report's "Also considered (below threshold)" with its real size. Then
-- rerun with `loopcost report … --min-clustering-gib <that size>` to include it, and record the
-- real number as calibration for the default. Or bump LOOPCOST_TPCH_BIG_SCHEMA to a larger scale.
{{ config(materialized='table', cluster_by=['l_shipdate']) }}

select *
from {{ env_var('LOOPCOST_TPCH_BIG_SCHEMA', 'snowflake_sample_data.tpch_sf1000') }}.lineitem
