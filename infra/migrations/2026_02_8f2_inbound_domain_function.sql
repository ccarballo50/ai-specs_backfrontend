-- =====================================================
-- FASE 8F_2 — Inbound Domain Integration Function
-- =====================================================

CREATE OR REPLACE FUNCTION process_inbound_event_whatsapp(
    p_inbound_event_id uuid
)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    v_inbound            inbound_event%ROWTYPE;
    v_raw                jsonb;

    v_phone_number_id    text;
    v_provider_message_id text;
    v_external_user_id   text;
    v_content            text;

    v_channel_account_id uuid;
    v_client_id          uuid;
    v_conversation_id    uuid;
    v_message_id         uuid;
BEGIN

    -- Lock inbound_event
    SELECT *
    INTO v_inbound
    FROM inbound_event
    WHERE id = p_inbound_event_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Inbound event not found';
    END IF;

    IF v_inbound.status <> 'processing' THEN
        -- Only allow processing state
        RETURN;
    END IF;

    v_raw := v_inbound.raw_payload;

    -- Extract WhatsApp fields
    v_phone_number_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'metadata'->>'phone_number_id';

    v_provider_message_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'id';

    v_external_user_id :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'from';

    v_content :=
        v_raw->'entry'->0->'changes'->0->'value'->'messages'->0->>'text';

    -- Resolve channel_account
    SELECT id
    INTO v_channel_account_id
    FROM channel_account
    WHERE tenant_id = v_inbound.tenant_id
      AND identifier = v_phone_number_id
      AND channel = 'whatsapp'
      AND status = 'active'
    LIMIT 1;

    IF v_channel_account_id IS NULL THEN
        RAISE EXCEPTION 'Channel account not found';
    END IF;

    -- Resolve or create client (idempotent)
    INSERT INTO client (
        id,
        tenant_id,
        external_id,
        status
    )
    VALUES (
        gen_random_uuid(),
        v_inbound.tenant_id,
        v_external_user_id,
        'active'
    )
    ON CONFLICT (tenant_id, external_id)
    DO NOTHING
    RETURNING id
    INTO v_client_id;

    IF v_client_id IS NULL THEN
        SELECT id
        INTO v_client_id
        FROM client
        WHERE tenant_id = v_inbound.tenant_id
          AND external_id = v_external_user_id
        FOR UPDATE;
    END IF;

    -- Resolve or create conversation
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
            id,
            tenant_id,
            client_id,
            channel_account_id,
            channel,
            external_user_identifier,
            status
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
        RETURNING id
        INTO v_conversation_id;
    END IF;

    -- Insert inbound message (idempotent)
    INSERT INTO message (
        id,
        tenant_id,
        conversation_id,
        direction,
        provider,
        provider_message_id,
        content,
        content_type,
        correlation_id,
        sent_at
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
    DO NOTHING
    RETURNING id
    INTO v_message_id;

    IF v_message_id IS NULL THEN
        -- Already processed
        UPDATE inbound_event
        SET status = 'processed',
            processed_at = now()
        WHERE id = p_inbound_event_id;

        RETURN;
    END IF;

    -- Insert activity
    INSERT INTO activity (
        id,
        tenant_id,
        client_id,
        type,
        payload,
        occurred_at,
        correlation_id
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
        v_inbound.correlation_id::uuid
    );

    -- Emit outbox event
    INSERT INTO outbox_event (
        id,
        tenant_id,
        event_type,
        aggregate_type,
        aggregate_id,
        payload,
        correlation_id,
        status,
        created_at
    )
    VALUES (
        gen_random_uuid(),
        v_inbound.tenant_id,
        'message.inbound.received',
        'message',
        v_message_id,
        json_build_object(
            'message_id', v_message_id,
            'conversation_id', v_conversation_id,
            'provider_message_id', v_provider_message_id,
            'channel', 'whatsapp'
        ),
        v_inbound.correlation_id,
        'pending',
        now()
    );

    -- Mark inbound_event processed
    UPDATE inbound_event
    SET status = 'processed',
        processed_at = now()
    WHERE id = p_inbound_event_id;

END;
$$;
