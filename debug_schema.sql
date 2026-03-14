                                        Table "public.message"
       Column        |            Type             | Collation | Nullable |          Default          
---------------------+-----------------------------+-----------+----------+---------------------------
 id                  | uuid                        |           | not null | 
 tenant_id           | uuid                        |           |          | 
 conversation_id     | uuid                        |           |          | 
 direction           | character varying(20)       |           |          | 
 content             | text                        |           |          | 
 sent_at             | timestamp without time zone |           |          | 
 provider            | character varying(50)       |           |          | 
 provider_message_id | character varying(255)      |           |          | 
 content_type        | character varying(50)       |           |          | 'text'::character varying
 correlation_id      | character varying(100)      |           |          | 
 metadata            | jsonb                       |           | not null | '{}'::jsonb
Indexes:
    "message_pkey" PRIMARY KEY, btree (id)
    "uq_message_provider_inbound" UNIQUE, btree (tenant_id, provider, provider_message_id) WHERE direction::text = 'inbound'::text
Foreign-key constraints:
    "message_conversation_id_foreign" FOREIGN KEY (conversation_id) REFERENCES conversation(id)
    "message_tenant_id_foreign" FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
Referenced by:
    TABLE "attachment" CONSTRAINT "attachment_message_id_foreign" FOREIGN KEY (message_id) REFERENCES message(id) ON DELETE SET NULL
    TABLE "message_delivery" CONSTRAINT "message_delivery_message_id_foreign" FOREIGN KEY (message_id) REFERENCES message(id)

                                      Table "public.conversation"
          Column          |           Type           | Collation | Nullable |          Default          
--------------------------+--------------------------+-----------+----------+---------------------------
 id                       | uuid                     |           | not null | 
 tenant_id                | uuid                     |           |          | 
 client_id                | uuid                     |           |          | 
 channel_account_id       | uuid                     |           |          | 
 status                   | character varying(255)   |           |          | 'open'::character varying
 channel                  | character varying(50)    |           |          | 
 external_user_identifier | character varying(255)   |           |          | 
 created_at               | timestamp with time zone |           | not null | now()
 updated_at               | timestamp with time zone |           | not null | now()
Indexes:
    "conversation_pkey" PRIMARY KEY, btree (id)
    "idx_conversation_tenant_channel_user" btree (tenant_id, channel, external_user_identifier)
Foreign-key constraints:
    "conversation_channel_account_id_foreign" FOREIGN KEY (channel_account_id) REFERENCES channel_account(id)
    "conversation_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id)
    "conversation_tenant_id_foreign" FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
Referenced by:
    TABLE "message" CONSTRAINT "message_conversation_id_foreign" FOREIGN KEY (conversation_id) REFERENCES conversation(id)

                                         Table "public.client"
         Column         |           Type           | Collation | Nullable |           Default           
------------------------+--------------------------+-----------+----------+-----------------------------
 id                     | uuid                     |           | not null | 
 tenant_id              | uuid                     |           |          | 
 external_id            | character varying(255)   |           |          | 
 status                 | character varying(255)   |           |          | 'active'::character varying
 primary_responsible_id | uuid                     |           |          | 
 consent_given          | boolean                  |           | not null | false
 consent_at             | timestamp with time zone |           |          | 
 messaging_paused       | boolean                  |           | not null | false
 paused_at              | timestamp with time zone |           |          | 
Indexes:
    "client_pkey" PRIMARY KEY, btree (id)
    "ix_client_messaging_active" btree (tenant_id) WHERE consent_given = true AND messaging_paused = false
    "uq_client_tenant_external" UNIQUE, btree (tenant_id, external_id)
Foreign-key constraints:
    "client_primary_responsible_id_foreign" FOREIGN KEY (primary_responsible_id) REFERENCES responsible(id) ON DELETE SET NULL
    "client_tenant_id_foreign" FOREIGN KEY (tenant_id) REFERENCES tenant(id)
Referenced by:
    TABLE "activity" CONSTRAINT "activity_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE SET NULL
    TABLE "client_profile" CONSTRAINT "client_profile_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id)
    TABLE "client_tag" CONSTRAINT "client_tag_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id)
    TABLE "conversation" CONSTRAINT "conversation_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id)
    TABLE "note" CONSTRAINT "note_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id)
    TABLE "segment_membership" CONSTRAINT "segment_membership_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id)
    TABLE "task" CONSTRAINT "task_client_id_foreign" FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE SET NULL

                                     Table "public.message_delivery"
       Column        |            Type             | Collation | Nullable |           Default            
---------------------+-----------------------------+-----------+----------+------------------------------
 id                  | uuid                        |           | not null | 
 tenant_id           | uuid                        |           |          | 
 message_id          | uuid                        |           |          | 
 channel_account_id  | uuid                        |           |          | 
 status              | character varying(255)      |           |          | 'pending'::character varying
 attempt_count       | integer                     |           |          | 0
 last_attempt_at     | timestamp without time zone |           |          | 
 last_error_message  | text                        |           |          | 
 provider_message_id | character varying(255)      |           |          | 
 sending_started_at  | timestamp without time zone |           |          | 
 last_error_code     | character varying(50)       |           |          | 
 next_attempt_at     | timestamp without time zone |           |          | 
Indexes:
    "message_delivery_pkey" PRIMARY KEY, btree (id)
    "ix_md_channel_status_next" btree (channel_account_id, status, next_attempt_at)
    "ix_md_tenant_status_next" btree (tenant_id, status, next_attempt_at)
    "ix_message_delivery_channel_status" btree (channel_account_id, status)
    "ix_message_delivery_tenant_status_attempt" btree (tenant_id, status, last_attempt_at)
    "message_delivery_message_id_unique" UNIQUE CONSTRAINT, btree (message_id)
    "ux_message_delivery_provider" UNIQUE, btree (tenant_id, provider_message_id) WHERE provider_message_id IS NOT NULL
Foreign-key constraints:
    "message_delivery_channel_account_id_foreign" FOREIGN KEY (channel_account_id) REFERENCES channel_account(id)
    "message_delivery_message_id_foreign" FOREIGN KEY (message_id) REFERENCES message(id)
    "message_delivery_tenant_id_foreign" FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL

