                  id                  |              tenant_id               |           conversation_id            | direction |     content     | sent_at | provider | provider_message_id | content_type | correlation_id | metadata 
--------------------------------------+--------------------------------------+--------------------------------------+-----------+-----------------+---------+----------+---------------------+--------------+----------------+----------
 aad457b2-5884-48b5-bdcf-cfe939b2e797 | 43d09991-bcba-4a0e-a4ed-dfaccf09bd3d | 959bd5c3-6a44-45e6-a5a2-d6e9f1cb4d50 | outbound  | CONSENT TEST V2 |         | whatsapp |                     | text         |                | {}
(1 row)

                  id                  |              tenant_id               |              message_id              |          channel_account_id          | status | attempt_count |      last_attempt_at       |               last_error_message               | provider_message_id |     sending_started_at     |  last_error_code  | next_attempt_at 
--------------------------------------+--------------------------------------+--------------------------------------+--------------------------------------+--------+---------------+----------------------------+------------------------------------------------+---------------------+----------------------------+-------------------+-----------------
 67f786b7-457e-4b12-a977-924e58eab693 | 43d09991-bcba-4a0e-a4ed-dfaccf09bd3d | aad457b2-5884-48b5-bdcf-cfe939b2e797 | 47b8640e-8c28-4eb0-9fba-831286c8880d | failed |             1 | 2026-03-03 01:43:27.499592 | conversation.external_user_identifier is empty |                     | 2026-03-03 01:43:27.499592 | missing_recipient | 
(1 row)

                  id                  |              tenant_id               |              client_id               |          channel_account_id          | status | channel | external_user_identifier |          created_at           |          updated_at           
--------------------------------------+--------------------------------------+--------------------------------------+--------------------------------------+--------+---------+--------------------------+-------------------------------+-------------------------------
 959bd5c3-6a44-45e6-a5a2-d6e9f1cb4d50 | 43d09991-bcba-4a0e-a4ed-dfaccf09bd3d | 5890c5aa-be08-48aa-982b-2e0bf3e22a94 | 47b8640e-8c28-4eb0-9fba-831286c8880d | open   |         |                          | 2026-02-23 08:53:38.202236+00 | 2026-02-23 08:53:38.206108+00
(1 row)

                  id                  |              tenant_id               | external_id | status | primary_responsible_id | consent_given | consent_at | messaging_paused | paused_at 
--------------------------------------+--------------------------------------+-------------+--------+------------------------+---------------+------------+------------------+-----------
 5890c5aa-be08-48aa-982b-2e0bf3e22a94 | 43d09991-bcba-4a0e-a4ed-dfaccf09bd3d | client_B    | active |                        | f             |            | f                | 
(1 row)

