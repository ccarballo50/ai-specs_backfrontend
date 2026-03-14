CREATE OR REPLACE FUNCTION public.process_inbound_event_whatsapp(p_inbound_event_id uuid)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_inbound             inbound_event%ROWTYPE;
    v_raw                 jsonb;

    v_phone_number_id     text;
    v_provider_message_id text;

    -- inbound (messages)
    v_external_user_id    text;
    v_content             text;

    -- statuses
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
    v_receipt_inserted    int;
BEGIN
    SELECT *
      INTO v_inbound
      FROM inbound_event
     WHERE id = p_inbound_event_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Inbound event not found';
    END IF;

    IF v_inbound.status <> 'processing' THEN
        RETURN;
    END IF;

    v_raw := v_inbound.raw_payload;

    v_phone_number_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'metadata'->>'phone_number_id';

    IF v_phone_number_id IS NULL OR length(v_phone_number_id) = 0 THEN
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

    SELECT id
      INTO v_channel_account_id
      FROM channel_account
     WHERE tenant_id  = v_inbound.tenant_id
       AND identifier = v_phone_number_id
       AND channel    = 'whatsapp'
       AND status     = 'active'
     LIMIT 1;

    IF v_channel_account_id IS NULL THEN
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

    -- ✅ STATUSES BRANCH (8F_5)
    IF (v_raw->'entry'->0->'changes'->0->'value' ? 'statuses') THEN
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

        SELECT id, status, message_id
          INTO v_delivery_id, v_delivery_status, v_message_id
          FROM message_delivery
         WHERE tenant_id = v_inbound.tenant_id
           AND provider_message_id = v_provider_message_id
         FOR UPDATE;

        IF v_delivery_id IS NULL THEN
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
        
                -- 8F_6A STRONG IDEMPOTENCY RECEIPT
        INSERT INTO message_delivery_status_receipt (
            id,
            tenant_id,
            channel_account_id,
            provider_message_id,
            status,
            correlation_id
        )
        VALUES (
            gen_random_uuid(),
            v_inbound.tenant_id,
            v_channel_account_id,
            v_provider_message_id,
            v_new_status,
            v_inbound.correlation_id
        )
        ON CONFLICT DO NOTHING;

        GET DIAGNOSTICS v_receipt_inserted = ROW_COUNT;

        IF v_receipt_inserted = 0 THEN
            -- Duplicado exacto → salida limpia
            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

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

        IF v_incoming_rank <= v_current_rank THEN
            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;

        IF v_new_status = 'failed' AND v_delivery_status NOT IN ('pending','sending','sent') THEN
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

        -- ✅ OUTBOX EMIT (missing before)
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

        UPDATE inbound_event
           SET status = 'processed',
               processed_at = now()
         WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    -- ✅ INBOUND BRANCH (original behavior)
    v_provider_message_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'id';

    v_external_user_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'from';

    v_content :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'text';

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

-- 8F_6D — STOP/BAJA inbound ⇒ pausa automática del cliente
    IF v_content IS NOT NULL THEN
        IF upper(trim(regexp_replace(v_content, '\s+', ' ', 'g'))) IN ('STOP', 'BAJA') THEN

            UPDATE client
               SET messaging_paused = TRUE,
                   paused_at = now()
             WHERE id = v_client_id;

            INSERT INTO activity (
                id, tenant_id, client_id, type, payload, occurred_at, correlation_id
            )
            VALUES (
                gen_random_uuid(),
                v_inbound.tenant_id,
                v_client_id,
                'client.messaging.paused',
                json_build_object('reason','inbound_stop'),
                now(),
                v_inbound.correlation_id
            );

            UPDATE inbound_event
               SET status = 'processed',
                   processed_at = now()
             WHERE id = p_inbound_event_id;

            RETURN;
        END IF;
    END IF;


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

    INSERT INTO activity (
        id, tenant_id, client_id, type, payload, occurred_at, correlation_id
    )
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
$function$
