{#
  loopcost.sql — copy into your dbt project's `macros/` directory.

  Loopcost attributes warehouse cost to dbt models by reading a node id off each query.
  Pick ONE of the two setups below. The Snowflake query tag is preferred: it is the
  highest-confidence mapping and survives the query-text truncation in ACCOUNT_USAGE.

  ── Option 1 (preferred, Snowflake) — session QUERY_TAG ──────────────────────────────
  In dbt_project.yml:

    models:
      +pre-hook: "alter session set query_tag = '{{ loopcost_query_tag() }}'"

  ── Option 2 (portable fallback, any warehouse) — query comment ──────────────────────
  Prepends a JSON comment to every compiled query. In dbt_project.yml:

    query-comment:
      comment: "{{ loopcost_query_comment(node) }}"
      append: false   # prepend, so the id survives if the warehouse truncates query text

  You do not need both. dbt's built-in query comment already includes a "node_id", so
  even with no setup Loopcost can often map via the comment path at lower confidence —
  installing Option 1 is what unlocks the high-confidence tag path.
#}

{% macro loopcost_query_tag() %}
  {{- tojson({"dbt_node_id": model.unique_id}) -}}
{% endmacro %}


{% macro loopcost_query_comment(node) %}
  {{- tojson({"app": "loopcost", "dbt_node_id": node.unique_id if node else none}) -}}
{% endmacro %}
