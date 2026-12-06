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
)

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
LIMIT 15;
