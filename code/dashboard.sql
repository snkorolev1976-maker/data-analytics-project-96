/* сводный по utm_source*/ 
WITH tab AS (
    SELECT
        s.visitor_id,
        visit_date,
        source AS utm_source,
        medium AS utm_medium,
        campaign AS utm_campaign,
        lead_id,
        created_at,
        amount,
        closing_reason,
        status_id,
        ROW_NUMBER() OVER (
            PARTITION BY s.visitor_id
            ORDER BY visit_date DESC
        ) AS rn
    FROM sessions AS s
    LEFT JOIN leads AS l
        ON
            s.visitor_id = l.visitor_id
            AND s.visit_date <= l.created_at
    WHERE medium <> 'organic'
),

ls AS (
    SELECT
        visit_date::date,
        utm_source,
        utm_medium,
        utm_campaign,
        COUNT(DISTINCT visitor_id) AS visitors_count,
        COUNT(DISTINCT lead_id) AS leads_count,
        COUNT(
            CASE
                WHEN
                    closing_reason = 'Успешно реализовано' OR status_id = 142
                    THEN amount
                ELSE 0
            END
        ) AS purchases_count,
        SUM(
            CASE
                WHEN
                    closing_reason = 'Успешно реализовано' OR status_id = 142
                    THEN amount
                ELSE 0
            END
        ) AS revenue
    FROM tab
    WHERE rn = 1
    GROUP BY 1, 2, 3, 4
),

ads AS (
    SELECT
        campaign_date::date AS campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS cost
    FROM vk_ads
    GROUP BY 1, 2, 3, 4

    UNION ALL

    SELECT
        campaign_date::date AS campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS cost
    FROM ya_ads
    GROUP BY 1, 2, 3, 4
),

dash as (

SELECT
    ls.visit_date,
    visitors_count,
    ls.utm_source,
    ls.utm_medium,
    ls.utm_campaign,
    SUM(cost) AS total_cost,
    leads_count,
    purchases_count,
    revenue
FROM ls
LEFT JOIN ads
    ON
        ls.visit_date = ads.campaign_date
        AND ls.utm_source = ads.utm_source
        AND ls.utm_medium = ads.utm_medium
        AND ls.utm_campaign = ads.utm_campaign
GROUP BY 1, 2, 3, 4, 5, 7, 8, 9
ORDER BY
    revenue DESC NULLS LAST,
    visit_date ASC,
    visitors_count DESC,
    ls.utm_source ASC,
    ls.utm_medium ASC,
    ls.utm_campaign ASC
)

SELECT
    utm_source,
    SUM(total_cost) AS total_cost,
    SUM(visitors_count) AS visitors_count,
    SUM(leads_count) AS leads_count,
    SUM(purchases_count) AS purchases_count,
    SUM(revenue) AS revenue,
    ROUND(SUM(total_cost) / NULLIF(SUM(visitors_count), 0), 2) AS cpu,
    ROUND(SUM(total_cost) / NULLIF(SUM(leads_count), 0), 2) AS cpl,
    ROUND(SUM(total_cost) / NULLIF(SUM(purchases_count), 0), 2) AS cppu,
    ROUND((SUM(revenue) - SUM(total_cost)) * 100.0 / NULLIF(SUM(total_cost), 0), 2) AS roi,
    ROUND((SUM(leads_count)::numeric / NULLIF(SUM(visitors_count), 0)) * 100, 2) AS cr_click_to_lead,
    ROUND((SUM(purchases_count)::numeric / NULLIF(SUM(leads_count), 0)) * 100, 2) AS cr_lead_to_sale
FROM dash
GROUP BY utm_source
ORDER BY roi DESC NULLS LAST;




/* utm_medium */

WITH tab AS (
    SELECT
        s.visitor_id,
        visit_date,
        source AS utm_source,
        medium AS utm_medium,
        campaign AS utm_campaign,
        lead_id,
        created_at,
        amount,
        closing_reason,
        status_id,
        ROW_NUMBER() OVER (
            PARTITION BY s.visitor_id
            ORDER BY visit_date DESC
        ) AS rn
    FROM sessions AS s
    LEFT JOIN leads AS l
        ON
            s.visitor_id = l.visitor_id
            AND s.visit_date <= l.created_at
    WHERE medium <> 'organic'
),

ls AS (
    SELECT
        visit_date::date,
        utm_source,
        utm_medium,
        utm_campaign,
        COUNT(DISTINCT visitor_id) AS visitors_count,
        COUNT(DISTINCT lead_id) AS leads_count,
        COUNT(
            CASE
                WHEN
                    closing_reason = 'Успешно реализовано' OR status_id = 142
                    THEN amount
                ELSE 0
            END
        ) AS purchases_count,
        SUM(
            CASE
                WHEN
                    closing_reason = 'Успешно реализовано' OR status_id = 142
                    THEN amount
                ELSE 0
            END
        ) AS revenue
    FROM tab
    WHERE rn = 1
    GROUP BY 1, 2, 3, 4
),

ads AS (
    SELECT
        campaign_date::date AS campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS cost
    FROM vk_ads
    GROUP BY 1, 2, 3, 4

    UNION ALL

    SELECT
        campaign_date::date AS campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS cost
    FROM ya_ads
    GROUP BY 1, 2, 3, 4
),

dash as (

SELECT
    ls.visit_date,
    visitors_count,
    ls.utm_source,
    ls.utm_medium,
    ls.utm_campaign,
    SUM(cost) AS total_cost,
    leads_count,
    purchases_count,
    revenue
FROM ls
LEFT JOIN ads
    ON
        ls.visit_date = ads.campaign_date
        AND ls.utm_source = ads.utm_source
        AND ls.utm_medium = ads.utm_medium
        AND ls.utm_campaign = ads.utm_campaign
GROUP BY 1, 2, 3, 4, 5, 7, 8, 9
ORDER BY
    revenue DESC NULLS LAST,
    visit_date ASC,
    visitors_count DESC,
    ls.utm_source ASC,
    ls.utm_medium ASC,
    ls.utm_campaign ASC
)

SELECT
    utm_source,
    utm_medium,
    COUNT(DISTINCT utm_campaign) as count_utm_campaign,
    SUM(total_cost) AS total_cost,
    SUM(visitors_count) AS visitors_count,
    SUM(leads_count) AS leads_count,
    SUM(purchases_count) AS purchases_count,
    SUM(revenue) AS revenue,
    
    -- Считаем метрики
    ROUND(SUM(total_cost) / NULLIF(SUM(visitors_count), 0), 2) AS cpu,
    ROUND(SUM(total_cost) / NULLIF(SUM(leads_count), 0), 2) AS cpl,
    ROUND(SUM(total_cost) / NULLIF(SUM(purchases_count), 0), 2) AS cppu,
    ROUND((SUM(revenue) - SUM(total_cost)) * 100.0 / NULLIF(SUM(total_cost), 0), 2) AS roi,
    ROUND((SUM(leads_count)::numeric / NULLIF(SUM(visitors_count), 0)) * 100, 2) AS cr_click_to_lead,
    ROUND((SUM(purchases_count)::numeric / NULLIF(SUM(leads_count), 0)) * 100, 2) AS cr_lead_to_sale
FROM dash
GROUP BY utm_medium, utm_source
ORDER BY roi DESC NULLS LAST;



/* сводный по utm_campaign */

WITH tab AS (
    SELECT
        s.visitor_id,
        visit_date,
        source AS utm_source,
        medium AS utm_medium,
        campaign AS utm_campaign,
        lead_id,
        created_at,
        amount,
        closing_reason,
        status_id,
        ROW_NUMBER() OVER (
            PARTITION BY s.visitor_id
            ORDER BY visit_date DESC
        ) AS rn
    FROM sessions AS s
    LEFT JOIN leads AS l
        ON
            s.visitor_id = l.visitor_id
            AND s.visit_date <= l.created_at
    WHERE medium <> 'organic'
),

ls AS (
    SELECT
        visit_date::date,
        utm_source,
        utm_medium,
        utm_campaign,
        COUNT(DISTINCT visitor_id) AS visitors_count,
        COUNT(DISTINCT lead_id) AS leads_count,
        COUNT(
            CASE
                WHEN
                    closing_reason = 'Успешно реализовано' OR status_id = 142
                    THEN amount
                ELSE 0
            END
        ) AS purchases_count,
        SUM(
            CASE
                WHEN
                    closing_reason = 'Успешно реализовано' OR status_id = 142
                    THEN amount
                ELSE 0
            END
        ) AS revenue
    FROM tab
    WHERE rn = 1
    GROUP BY 1, 2, 3, 4
),

ads AS (
    SELECT
        campaign_date::date AS campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS cost
    FROM vk_ads
    GROUP BY 1, 2, 3, 4

    UNION ALL

    SELECT
        campaign_date::date AS campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS cost
    FROM ya_ads
    GROUP BY 1, 2, 3, 4
),

dash as (

SELECT
    ls.visit_date,
    visitors_count,
    ls.utm_source,
    ls.utm_medium,
    ls.utm_campaign,
    SUM(cost) AS total_cost,
    leads_count,
    purchases_count,
    revenue
FROM ls
LEFT JOIN ads
    ON
        ls.visit_date = ads.campaign_date
        AND ls.utm_source = ads.utm_source
        AND ls.utm_medium = ads.utm_medium
        AND ls.utm_campaign = ads.utm_campaign
GROUP BY 1, 2, 3, 4, 5, 7, 8, 9
ORDER BY
    revenue DESC NULLS LAST,
    visit_date ASC,
    visitors_count DESC,
    ls.utm_source ASC,
    ls.utm_medium ASC,
    ls.utm_campaign ASC
)

SELECT
    utm_source,
    utm_campaign,
    SUM(total_cost) AS total_cost,
    SUM(visitors_count) AS visitors_count,
    SUM(leads_count) AS leads_count,
    SUM(purchases_count) AS purchases_count,
    SUM(revenue) AS revenue,     
    ROUND(SUM(total_cost) / NULLIF(SUM(visitors_count), 0), 2) AS cpu,
    ROUND(SUM(total_cost) / NULLIF(SUM(leads_count), 0), 2) AS cpl,
    ROUND(SUM(total_cost) / NULLIF(SUM(purchases_count), 0), 2) AS cppu,
    ROUND((SUM(revenue) - SUM(total_cost)) * 100.0 / NULLIF(SUM(total_cost), 0), 2) AS roi,
    ROUND((SUM(leads_count)::numeric / NULLIF(SUM(visitors_count), 0)) * 100, 2) AS cr_click_to_lead,
    ROUND((SUM(purchases_count)::numeric / NULLIF(SUM(leads_count), 0)) * 100, 2) AS cr_lead_to_sale
FROM dash
GROUP BY utm_campaign, utm_source
ORDER BY roi DESC NULLS LAST;
