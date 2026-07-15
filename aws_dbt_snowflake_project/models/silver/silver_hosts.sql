{{config(materialized = 'incremental', key = 'host_id')}}

SELECT
    host_id,
    REPLACE(host_name,  ' ', '_') AS HOST_NAME,
    host_since as HOST_SINCE,
    IS_SUPERHOST as IS_SUPERHOST,
    RESPONSE_RATE as RESPONSE_RATE,
    CASE
    WHEN RESPONSE_RATE> 95 THEN 'Excellent'
    WHEN RESPONSE_RATE> 80 THEN 'Good'
    WHEN RESPONSE_RATE> 60 THEN 'Average'
    ELSE 'Poor'
    END AS response_rate_quality,
    CREATED_AT as CREATED_AT
FROM {{ ref('bronze_hosts') }}

{% if is_incremental() %}
    WHERE CREATED_AT > (SELECT COALESCE(MAX(CREATED_AT), '1900-01-01') FROM {{ this }})
{% endif %}