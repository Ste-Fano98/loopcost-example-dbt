-- NEGATIVE CONTROL: a healthy incremental model.
-- Only processes new rows on each run, so neither detector should fire on it — this is the
-- "we don't false-positive on good models" proof. If a detector DOES flag it, that's a real
-- finding to chase down.
{{ config(materialized='incremental', unique_key=['l_orderkey', 'l_linenumber']) }}

select
    l_orderkey,
    l_linenumber,
    l_partkey,
    l_suppkey,
    l_quantity,
    l_extendedprice,
    l_shipdate
from {{ env_var('LOOPCOST_TPCH_SCHEMA', 'snowflake_sample_data.tpch_sf100') }}.lineitem
{% if is_incremental() %}
where l_shipdate > (select coalesce(max(l_shipdate), '1990-01-01') from {{ this }})
{% endif %}
