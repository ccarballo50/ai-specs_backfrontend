BEGIN;

CREATE OR REPLACE FUNCTION public.process_inbound_event_whatsapp(p_inbound_event_id uuid)
RETURNS void
LANGUAGE plpgsql
AS $function$
DECLARE
    v_inbound             inbound_event%ROWTYPE;
    v_raw                 jsonb;

    v_phone_number_id     text;
    v_provider_message_id text;

    -- inbound (messages) fields
    v_external_user_id    text;
    v_content             text;

    -- status (statuses) fields
    v_new_status          text;
    v_provider_timestamp  text;

    v_channel_account_id  uuid;
    v_client_id           uuid;
    v_conversation_id     uuid;
    v_message_id          uuid;

    v_delivery_id         uuid;
    v_delivery_status     text;

    v_current_rank        int;
    v_incoming_rank       int;
BEGIN
    -- lock inbound_event row
    SELECT *
      INTO v_inbound
      FROM inbound_event
     WHERE id = p_inbound_event_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Inbound event not found';
    END IF;

    -- only process when worker has claimed it
    IF v_inbound.status <> 'processing' THEN
        RETURN;
    END IF;

    v_raw := v_inbound.raw_payload;

    -- phone_number_id is mandatory for both messages and statuses
    v_phone_number_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'metadata'->>'phone_number_id';

    IF v_phone_number_id IS NULL OR length(v_phone_number_id) = 0 THEN
        -- invalid payload: do not crash provider; mark processed and log activity
        INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            NULL,
            'provider.webhook.invalid_payload',
            json_build_object('reason','missing_phone_number_id'),
            now(),
            v_inbound.correlation_id
        );

        UPDATE inbound_event
           SET status = 'processed',
               processed_at = now()
         WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    -- tenant-safe channel_account resolution (tenant already fixed in inbound_event)
    SELECT id
      INTO v_channel_account_id
      FROM channel_account
     WHERE tenant_id  = v_inbound.tenant_id
       AND identifier = v_phone_number_id
       AND channel    = 'whatsapp'
       AND status     = 'active'
     LIMIT 1;

    IF v_channel_account_id IS NULL THEN
        -- do not raise: avoid retries storms; mark processed + activity
        INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            NULL,
            'provider.webhook.unknown_channel_account',
            json_build_object('phone_number_id', v_phone_number_id),
            now(),
            v_inbound.correlation_id
        );

        UPDATE inbound_event
           SET status = 'processed',
               processed_at = now()
         WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    -- ✅ Branching: statuses vs messages
    IF (v_raw->'entry'->0->'changes'->0->'value' ? 'statuses') THEN
        --------------------------------------------------------------------
        -- 8F_5: STATUS UPDATES (sent/delivered/read/failed)
        --------------------------------------------------------------------
        v_provider_message_id :=
            v_raw->'entry'->0->'changes'->0->'value'->'statuses'->0->>'id';

        v_new_status :=
            v_raw->'entry'->0->'changes'->0->'value'->'statuses'->0->>'status';

        v_provider_timestamp :=
            v_raw->'entry'->0->'changes'->0->'value'->'statuses'->0->>'timestamp';

        IF v_provider_message_id IS NULL OR length(v_provider_message_id) = 0
           OR v_new_status IS NULL OR length(v_new_status) = 0 THEN

            INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
            VALUES (
                gen_random_uuid(),
                v_inbound.tenant_id,
                NULL,
                'provider.webhook.invalid_payload',
                json_build_object('reason','missing_status_fields'),
                now(),
                v_inbound.correlation_id
            );

            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

        -- Find delivery row tenant-scoped and lock it
        SELECT id, status, message_id
          INTO v_delivery_id, v_delivery_status, v_message_id
          FROM message_delivery
         WHERE tenant_id = v_inbound.tenant_id
           AND provider_message_id = v_provider_message_id
         FOR UPDATE;

        IF v_delivery_id IS NULL THEN
            -- unknown message id: activity + processed; NO creation
            INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
            VALUES (
                gen_random_uuid(),
                v_inbound.tenant_id,
                NULL,
                'provider.webhook.unknown_message_id',
                json_build_object('provider_message_id', v_provider_message_id, 'status', v_new_status),
                now(),
                v_inbound.correlation_id
            );

            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

        -- ranking helper (pending=1, sending=2, sent=3, delivered=4, read=5, failed=99)
        v_current_rank := CASE v_delivery_status
            WHEN 'pending'   THEN 1
            WHEN 'sending'   THEN 2
            WHEN 'sent'      THEN 3
            WHEN 'delivered' THEN 4
            WHEN 'read'      THEN 5
            WHEN 'failed'    THEN 99
            ELSE 0
        END;

        v_incoming_rank := CASE v_new_status
            WHEN 'pending'   THEN 1
            WHEN 'sending'   THEN 2
            WHEN 'sent'      THEN 3
            WHEN 'delivered' THEN 4
            WHEN 'read'      THEN 5
            WHEN 'failed'    THEN 99
            ELSE 0
        END;

        -- unknown incoming status: log + processed, no mutation
        IF v_incoming_rank = 0 THEN
            INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
            VALUES (
                gen_random_uuid(),
                v_inbound.tenant_id,
                NULL,
                'provider.webhook.invalid_payload',
                json_build_object('reason','unknown_status', 'provider_message_id', v_provider_message_id, 'status', v_new_status),
                now(),
                v_inbound.correlation_id
            );

            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

        -- monotonicity: NO-OP if downgrade or duplicate
        IF v_incoming_rank <= v_current_rank THEN
            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

        -- failed special rule: only allowed from pending/sending/sent
        IF v_new_status = 'failed' AND v_delivery_status NOT IN ('pending','sending','sent') THEN
            -- log but do not downgrade successful states
            INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
            VALUES (
                gen_random_uuid(),
                v_inbound.tenant_id,
                NULL,
                'provider.webhook.failed_ignored',
                json_build_object('provider_message_id', v_provider_message_id, 'current_status', v_delivery_status),
                now(),
                v_inbound.correlation_id
            );

            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

        -- Apply update (monotonic)
        UPDATE message_delivery
           SET status = v_new_status,
               last_attempt_at = now()
         WHERE id = v_delivery_id;

        -- Activity append-only
        INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            NULL,
            'message.delivery.updated',
            json_build_object(
                'delivery_id', v_delivery_id,
                'message_id', v_message_id,
                'provider_message_id', v_provider_message_id,
                'new_status', v_new_status,
                'provider_timestamp', v_provider_timestamp
            ),
            now(),
            v_inbound.correlation_id
        );

        -- Outbox event
        INSERT INTO outbox_event (
            id, tenant_id, event_type, aggregate_type, aggregate_id,
            payload, correlation_id, status, created_at
        )
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            'message.delivery.updated',
            'message_delivery',
            v_delivery_id,
            jsonb_build_object(
                'message_id', v_message_id,
                'delivery_id', v_delivery_id,
                'provider_message_id', v_provider_message_id,
                'new_status', v_new_status,
                'provider_timestamp', v_provider_timestamp
            ),
            left(v_inbound.correlation_id, 64),
            'pending',
            now()
        );

        -- mark inbound_event processed
        UPDATE inbound_event
           SET status = 'processed',
               processed_at = now()
         WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    --------------------------------------------------------------------
    -- EXISTING FLOW: INBOUND MESSAGES (unchanged, plus metadata column exists but not used here)
    --------------------------------------------------------------------
    v_provider_message_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'id';

    v_external_user_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'from';

    v_content :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'text';

    IF v_provider_message_id IS NULL OR length(v_provider_message_id) = 0 THEN
        -- invalid payload, but do not crash provider
        INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            NULL,
            'provider.webhook.invalid_payload',
            json_build_object('reason','missing_message_id'),
            now(),
            v_inbound.correlation_id
        );

        UPDATE inbound_event
           SET status = 'processed',
               processed_at = now()
         WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    -- client upsert
    INSERT INTO client (id, tenant_id, external_id, status)
    VALUES (gen_random_uuid(), v_inbound.tenant_id, v_external_user_id, 'active')
    ON CONFLICT (tenant_id, external_id) DO NOTHING
    RETURNING id INTO v_client_id;

    IF v_client_id IS NULL THEN
        SELECT id
          INTO v_client_id
          FROM client
         WHERE tenant_id = v_inbound.tenant_id
           AND external_id = v_external_user_id
         FOR UPDATE;
    END IF;

    -- conversation lookup / create
    SELECT id
      INTO v_conversation_id
      FROM conversation
     WHERE tenant_id = v_inbound.tenant_id
       AND client_id = v_client_id
       AND channel_account_id = v_channel_account_id
       AND channel = 'whatsapp'
       AND status = 'open'
     ORDER BY created_at DESC
     LIMIT 1
     FOR UPDATE;

    IF v_conversation_id IS NULL THEN
        INSERT INTO conversation (
            id, tenant_id, client_id, channel_account_id, channel,
            external_user_identifier, status
        )
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            v_client_id,
            v_channel_account_id,
            'whatsapp',
            v_external_user_id,
            'open'
        )
        RETURNING id INTO v_conversation_id;
    END IF;

    -- insert message (inbound)
    INSERT INTO message (
        id, tenant_id, conversation_id, direction, provider,
        provider_message_id, content, content_type, correlation_id, sent_at
    )
    VALUES (
        gen_random_uuid(),
        v_inbound.tenant_id,
        v_conversation_id,
        'inbound',
        'whatsapp',
        v_provider_message_id,
        v_content,
        'text',
        v_inbound.correlation_id,
        now()
    )
    ON CONFLICT (tenant_id, provider, provider_message_id)
    WHERE direction = 'inbound'
    DO NOTHING
    RETURNING id INTO v_message_id;

    IF v_message_id IS NULL THEN
        UPDATE inbound_event
           SET status = 'processed',
               processed_at = now()
         WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    -- activity inbound
    INSERT INTO activity (id, tenant_id, client_id, type, payload, occurred_at, correlation_id)
    VALUES (
        gen_random_uuid(),
        v_inbound.tenant_id,
        v_client_id,
        'message.inbound',
        json_build_object(
            'message_id', v_message_id,
            'conversation_id', v_conversation_id,
            'provider_message_id', v_provider_message_id
        ),
        now(),
        v_inbound.correlation_id
    );

    -- outbox inbound event
    INSERT INTO outbox_event (
        id, tenant_id, event_type, aggregate_type, aggregate_id,
        payload, correlation_id, status, created_at
    )
    VALUES (
        gen_random_uuid(),
        v_inbound.tenant_id,
        'message.inbound.received',
        'message',
        v_message_id,
        jsonb_build_object(
            'message_id', v_message_id,
            'conversation_id', v_conversation_id,
            'provider_message_id', v_provider_message_id,
            'channel', 'whatsapp'
        ),
        left(v_inbound.correlation_id, 64),
        'pending',
        now()
    );

    UPDATE inbound_event
       SET status = 'processed',
           processed_at = now()
     WHERE id = p_inbound_event_id;

END;
$function$;

COMMIT;
