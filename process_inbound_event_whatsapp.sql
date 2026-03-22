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
    -- 🔥 LOAD + LOCK inbound_event
    SELECT *
    INTO v_inbound
    FROM inbound_event
    WHERE id = p_inbound_event_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Inbound event not found: %', p_inbound_event_id;
    END IF;

    -- 🔥 VALIDATE tenant_id
    IF v_inbound.tenant_id IS NULL THEN
        RAISE EXCEPTION 'tenant_id is NULL in inbound_event: %', p_inbound_event_id;
    END IF;

    -- 🔥 VALIDATE tenant exists
    PERFORM 1 FROM tenant WHERE id = v_inbound.tenant_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Invalid tenant_id: %', v_inbound.tenant_id;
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

    -- =============================
    -- INBOUND BRANCH
    -- =============================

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

    -- 🔥 VALIDATE client belongs to tenant
    PERFORM 1 FROM client WHERE id = v_client_id AND tenant_id = v_inbound.tenant_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'client_id % does not belong to tenant %', v_client_id, v_inbound.tenant_id;
    END IF;

    SELECT id
      INTO v_conversation_id
      FROM conversation
     WHERE tenant_id = v_inbound.tenant_id
       AND client_id = v_client_id
       AND channel_account_id = v_channel_account_id
       AND channel = 'whatsapp'
       AND status = 'open'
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

    -- 🔥 VALIDATE conversation tenant
    PERFORM 1 FROM conversation WHERE id = v_conversation_id AND tenant_id = v_inbound.tenant_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'conversation_id % invalid for tenant %', v_conversation_id, v_inbound.tenant_id;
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

    UPDATE inbound_event
       SET status = 'processed',
           processed_at = now()
     WHERE id = p_inbound_event_id;

END;
$function$;
