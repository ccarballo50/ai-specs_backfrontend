CREATE OR REPLACE VIEW core_dashboard.growth_metrics AS
SELECT

    snapshot_date,

    messages_sent,

    clients_contacted,

    LAG(messages_sent)
        OVER (ORDER BY snapshot_date) AS previous_messages,

    messages_sent
        - LAG(messages_sent)
        OVER (ORDER BY snapshot_date)
        AS growth_messages

FROM core_metrics.daily_snapshots
ORDER BY snapshot_date;
