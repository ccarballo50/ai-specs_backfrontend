# CORE SAAS PLATFORM — PROJECT CONTEXT

Generated on: Fri Mar 13 18:15:00 UTC 2026

---

# CORE SAAS PLATFORM
# CORE SYSTEM CONTEXT

Este documento describe el estado completo del CORE SAAS PLATFORM.

Este archivo es generado automáticamente mediante scripts Bash.

NO debe editarse manualmente.

---

## REGENERACIÓN OBLIGATORIA DEL CONTEXTO

Este documento debe regenerarse ejecutando:

bash scripts/context/generate-core-context.sh

Cualquier sistema IA o desarrollador debe solicitar regenerar el documento cuando ocurra alguno de los siguientes cambios:

### Cierre de fase del proyecto
Ejemplo: FASE 8F, FASE 9, FASE 10, FASE 11

### Cambios en la base de datos
crear tabla, modificar tabla, añadir columna, índices o constraints

### Cambios en runtime
contenedores docker, docker-compose, Caddyfile, puertos

### Cambios en servicios o workers
nuevo worker, scheduler, webhook o servicio

### Cambios estructurales del repositorio
nuevas carpetas o reorganización de servicios

Cuando ocurra alguno de estos cambios, se debe ejecutar:

bash scripts/context/generate-core-context.sh

---

## SYSTEM INFORMATION

Generated:
Fri Mar 13 18:15:00 UTC 2026

Hostname:
core-vps-01

Kernel:
Linux core-vps-01 6.8.0-101-generic #101-Ubuntu SMP PREEMPT_DYNAMIC Mon Feb  9 10:15:05 UTC 2026 x86_64 x86_64 x86_64 GNU/Linux

Docker version:
29.1.5

---

## RUNTIME SERVICES

NAMES                  IMAGE                           STATUS                          PORTS
core_provider_worker   services-core-provider-worker   Up About an hour                
core_pg                postgres:16                     Up 33 hours (healthy)           5432/tcp
core_wrapper           infra-core-wrapper              Up 33 hours                     127.0.0.1:8081->8081/tcp
core_inbound_worker    services-core-inbound-worker    Up 33 hours                     
core_outbox_worker     services-core-outbox-worker     Up 33 hours                     
core_directus_clean    directus/directus:11.15.1       Restarting (1) 22 seconds ago   
core_caddy             caddy:2                         Restarting (1) 36 seconds ago   

---

## CORE REPOSITORY STRUCTURE

.
├── CORE_PROJECT_CONTEXT.md
├── apps
│   └── core-frontend
│       ├── README.md
│       ├── app
│       ├── eslint.config.mjs
│       ├── next-env.d.ts
│       ├── next.config.ts
│       ├── package-lock.json
│       ├── package.json
│       ├── postcss.config.mjs
│       ├── public
│       ├── src
│       └── tsconfig.json
├── backup_process_inbound_event_whatsapp__2026-02-26_193929.sql
├── caddy
│   ├── Caddyfile
│   └── docker-compose.yml
├── codex_debug_bundle.tar.gz
├── core_runtime_clean_snapshot.tar.gz
├── core_runtime_snapshot.tar.gz
├── debug_case.sql
├── debug_index.js
├── debug_schema.sql
├── docs
│   └── core
├── frontend-preview
├── infra
│   ├── docker-compose.yml
│   ├── letsencrypt  [error opening dir]
│   ├── migrations
│   │   ├── 20260302_8f6c1_add_half_open_inflight.sql
│   │   ├── 20260302_8f_6d_consent_stop.sql
│   │   ├── 2026_02_21_inbound_event_enhancement.sql
│   │   ├── 2026_02_8f2_client_idempotency.sql
│   │   ├── 2026_02_8f2_domain_extension.sql
│   │   ├── 2026_02_8f2_fix_activity_correlation_type.sql
│   │   ├── 2026_02_8f2_fix_message_on_conflict.sql
│   │   ├── 2026_02_8f2_inbound_domain_function.sql
│   │   ├── 8f_6c__tenant_channel_health.sql
│   │   ├── 8f_6e_1__observability_views_v2.sql
│   │   ├── 8f_6e_2__tenant_observability.sql
│   │   ├── 8f_6e_3__worker_observability.sql
│   │   ├── 8f_6e_4__business_observability.sql
│   │   ├── 8f_6e__observability_views.sql
│   │   ├── 9_0__create_core_metrics_schema.sql
│   │   ├── 9_1__read_client_base.sql
│   │   ├── 9_1__read_vertical_client_list.sql
│   │   ├── 9_2__vertical_dashboard_summary.sql
│   │   ├── 9_3__tenant_metrics_timeseries.sql
│   │   ├── 9_4__metrics_snapshot_insert.sql
│   │   ├── 9_5__read_tenant_metrics_timeseries_30d.sql
│   │   ├── 9_6_1__metrics_engine_hardening.sql
│   │   ├── 9_7__metrics_message_delivery_bridge.sql
│   │   ├── 9_7__observability_metrics_bridge.sql
│   │   ├── 9_7__read_tenant_messaging_metrics.sql
│   │   ├── 9_8__tenant_dashboard_read_model.sql
│   │   ├── 9_9__fix_circuit_breaker_null.sql
│   │   └── tmp_fn.sql
│   ├── payload.json
│   └── sql
│       ├── 8f_5_delivery_webhook_support.sql
│       └── 8f_5_patch_outbox_delivery_updated.sql
├── payload.json
├── payload_dup_delivered.json
├── process_inbound_event_whatsapp.sql
├── process_inbound_event_whatsapp__8f6a.sql
├── scripts
│   ├── context
│   │   ├── generate-core-context.sh
│   │   ├── generate_context.sh
│   │   ├── parts
│   │   └── watch_context.sh
│   └── test-core-whatsapp.sh
├── services
│   ├── =
│   ├── [internal]
│   ├── b640090f-3caf-457d-8391-01fc65e58862
│   ├── core-inbound-worker
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── src
│   ├── core-outbox-worker
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── src
│   ├── core-provider-worker
│   │   ├── Dockerfile
│   │   ├── index.js
│   │   ├── index_container.js
│   │   ├── index_host.js
│   │   ├── package-lock.json
│   │   ├── package.json
│   │   └── src
│   ├── core-wrapper
│   │   ├── Accept:
│   │   ├── Content-Type:
│   │   ├── Dockerfile
│   │   ├── Host:
│   │   ├── POST
│   │   ├── README.md
│   │   ├── User-Agent:
│   │   ├── app.js
│   │   ├── core-wrapper@1.0.0
│   │   ├── make-token.js
│   │   ├── node
│   │   ├── package-lock.json
│   │   ├── package.json
│   │   ├── payload.json
│   │   ├── server.js
│   │   ├── src
│   │   └── x-hub-signature-256:
│   ├── docker-compose.yml
│   ├── reading
│   └── transferring
└── tools
    ├── gen-app-token.sh
    └── gen-integration-token.sh

27 directories, 92 files
.:
CORE_PROJECT_CONTEXT.md
apps
backup_process_inbound_event_whatsapp__2026-02-26_193929.sql
caddy
codex_debug_bundle.tar.gz
core_runtime_clean_snapshot.tar.gz
core_runtime_snapshot.tar.gz
debug_case.sql
debug_index.js
debug_schema.sql
docs
frontend-preview
infra
payload.json
payload_dup_delivered.json
process_inbound_event_whatsapp.sql
process_inbound_event_whatsapp__8f6a.sql
scripts
services
tools

./apps:
core-frontend

./apps/core-frontend:
README.md
app
eslint.config.mjs
next-env.d.ts
next.config.ts
node_modules
package-lock.json
package.json
postcss.config.mjs
public
src
tsconfig.json

./apps/core-frontend/app:
debug
favicon.ico
globals.css
layout.tsx
page.tsx

./apps/core-frontend/app/debug:
page.tsx

./apps/core-frontend/node_modules:
@alloc
@babel
@emnapi
@eslint
@eslint-community
@humanfs
@humanwhocodes
@img
@jridgewell
@kurkle
@napi-rs
@next
@nodelib
@nolyfill
@rtsao
@swc
@tailwindcss
@tybys
@types
@typescript-eslint
@unrs
acorn
acorn-jsx
ajv
ansi-styles
argparse
aria-query
array-buffer-byte-length
array-includes
array.prototype.findlast
array.prototype.findlastindex
array.prototype.flat
array.prototype.flatmap
array.prototype.tosorted
arraybuffer.prototype.slice
ast-types-flow
async-function
available-typed-arrays
axe-core
axobject-query
balanced-match
baseline-browser-mapping
brace-expansion
braces
browserslist
call-bind
call-bind-apply-helpers
call-bound
callsites
caniuse-lite
chalk
chart.js
client-only
color-convert
color-name
concat-map
convert-source-map
cross-spawn
csstype
damerau-levenshtein
data-view-buffer
data-view-byte-length
data-view-byte-offset
debug
deep-is
define-data-property
define-properties
detect-libc
doctrine
dunder-proto
electron-to-chromium
emoji-regex
enhanced-resolve
es-abstract
es-define-property
es-errors
es-iterator-helpers
es-object-atoms
es-set-tostringtag
es-shim-unscopables
es-to-primitive
escalade
escape-string-regexp
eslint
eslint-config-next
eslint-import-resolver-node
eslint-import-resolver-typescript
eslint-module-utils
eslint-plugin-import
eslint-plugin-jsx-a11y
eslint-plugin-react
eslint-plugin-react-hooks
eslint-scope
eslint-visitor-keys
espree
esquery
esrecurse
estraverse
esutils
fast-deep-equal
fast-glob
fast-json-stable-stringify
fast-levenshtein
fastq
file-entry-cache
fill-range
find-up
flat-cache
flatted
for-each
function-bind
function.prototype.name
functions-have-names
generator-function
gensync
get-intrinsic
get-proto
get-symbol-description
get-tsconfig
glob-parent
globals
globalthis
gopd
graceful-fs
has-bigints
has-flag
has-property-descriptors
has-proto
has-symbols
has-tostringtag
hasown
hermes-estree
hermes-parser
ignore
import-fresh
imurmurhash
internal-slot
is-array-buffer
is-async-function
is-bigint
is-boolean-object
is-bun-module
is-callable
is-core-module
is-data-view
is-date-object
is-extglob
is-finalizationregistry
is-generator-function
is-glob

---


================================================
DATABASE STRUCTURE
================================================


## DATABASE TABLES

            table_name             
-----------------------------------
 activity
 attachment
 channel_account
 client
 client_profile
 client_tag
 conversation
 directus_access
 directus_activity
 directus_collections
 directus_comments
 directus_dashboards
 directus_deployment_projects
 directus_deployment_runs
 directus_deployments
 directus_extensions
 directus_fields
 directus_files
 directus_flows
 directus_folders
 directus_migrations
 directus_notifications
 directus_operations
 directus_panels
 directus_permissions
 directus_policies
 directus_presets
 directus_relations
 directus_revisions
 directus_roles
 directus_sessions
 directus_settings
 directus_shares
 directus_translations
 directus_users
 directus_versions
 inbound_event
 message
 message_delivery
 message_delivery_status_receipt
 note
 obs_active_tenants_24h
 obs_circuit_breaker_state
 obs_delivery_backlog_by_tenant
 obs_delivery_performance_24h
 obs_delivery_retry_queue
 obs_delivery_stuck_sending
 obs_delivery_success_rate_24h
 obs_message_volume_24h
 obs_platform_delivery_health
 obs_tenant_delivery_health
 obs_tenant_message_volume_24h
 obs_worker_activity
 outbox_event
 permission
 read_client_summary_card
 read_conversation_summary_card
 responsible
 role
 segment
 segment_membership
 tag
 task
 team
 team_member
 tenant
 tenant_channel_health
 tenant_settings
 user
 user_role
 v_circuit_breaker_state
 v_delivery_backlog_by_tenant
 v_delivery_latency_ms_p50_p95_24h
 v_delivery_retry_queue
 v_delivery_success_rate_24h
 v_unknown_message_id_rate_24h
(76 rows)


## DATABASE COLUMNS

            table_name             |           column_name            |          data_type          | is_nullable |                   column_default                   
-----------------------------------+----------------------------------+-----------------------------+-------------+----------------------------------------------------
 activity                          | id                               | uuid                        | NO          | 
 activity                          | tenant_id                        | uuid                        | YES         | 
 activity                          | client_id                        | uuid                        | YES         | 
 activity                          | type                             | character varying           | YES         | 
 activity                          | payload                          | json                        | YES         | 
 activity                          | occurred_at                      | timestamp without time zone | YES         | 
 activity                          | correlation_id                   | character varying           | YES         | 
 attachment                        | id                               | uuid                        | NO          | 
 attachment                        | tenant_id                        | uuid                        | YES         | 
 attachment                        | file_id                          | uuid                        | YES         | 
 attachment                        | message_id                       | uuid                        | YES         | 
 attachment                        | note_id                          | uuid                        | YES         | 
 attachment                        | type                             | character varying           | YES         | 
 channel_account                   | id                               | uuid                        | NO          | 
 channel_account                   | tenant_id                        | uuid                        | YES         | 
 channel_account                   | channel                          | character varying           | YES         | NULL::character varying
 channel_account                   | identifier                       | character varying           | YES         | NULL::character varying
 channel_account                   | status                           | character varying           | YES         | 'active'::character varying
 client                            | id                               | uuid                        | NO          | 
 client                            | tenant_id                        | uuid                        | YES         | 
 client                            | external_id                      | character varying           | YES         | 
 client                            | status                           | character varying           | YES         | 'active'::character varying
 client                            | primary_responsible_id           | uuid                        | YES         | 
 client                            | consent_given                    | boolean                     | NO          | false
 client                            | consent_at                       | timestamp with time zone    | YES         | 
 client                            | messaging_paused                 | boolean                     | NO          | false
 client                            | paused_at                        | timestamp with time zone    | YES         | 
 client_profile                    | id                               | uuid                        | NO          | 
 client_profile                    | tenant_id                        | uuid                        | YES         | 
 client_profile                    | client_id                        | uuid                        | YES         | 
 client_tag                        | id                               | uuid                        | NO          | 
 client_tag                        | tenant_id                        | uuid                        | YES         | 
 client_tag                        | client_id                        | uuid                        | YES         | 
 client_tag                        | tag_id                           | uuid                        | YES         | 
 client_tag                        | source                           | character varying           | YES         | 'manual'::character varying
 conversation                      | id                               | uuid                        | NO          | 
 conversation                      | tenant_id                        | uuid                        | YES         | 
 conversation                      | client_id                        | uuid                        | YES         | 
 conversation                      | channel_account_id               | uuid                        | YES         | 
 conversation                      | status                           | character varying           | YES         | 'open'::character varying
 conversation                      | channel                          | character varying           | YES         | 
 conversation                      | external_user_identifier         | character varying           | YES         | 
 conversation                      | created_at                       | timestamp with time zone    | NO          | now()
 conversation                      | updated_at                       | timestamp with time zone    | NO          | now()
 directus_access                   | id                               | uuid                        | NO          | 
 directus_access                   | role                             | uuid                        | YES         | 
 directus_access                   | user                             | uuid                        | YES         | 
 directus_access                   | policy                           | uuid                        | NO          | 
 directus_access                   | sort                             | integer                     | YES         | 
 directus_activity                 | id                               | integer                     | NO          | nextval('directus_activity_id_seq'::regclass)
 directus_activity                 | action                           | character varying           | NO          | 
 directus_activity                 | user                             | uuid                        | YES         | 
 directus_activity                 | timestamp                        | timestamp with time zone    | NO          | CURRENT_TIMESTAMP
 directus_activity                 | ip                               | character varying           | YES         | 
 directus_activity                 | user_agent                       | text                        | YES         | 
 directus_activity                 | collection                       | character varying           | NO          | 
 directus_activity                 | item                             | character varying           | NO          | 
 directus_activity                 | origin                           | character varying           | YES         | 
 directus_collections              | collection                       | character varying           | NO          | 
 directus_collections              | icon                             | character varying           | YES         | 
 directus_collections              | note                             | text                        | YES         | 
 directus_collections              | display_template                 | character varying           | YES         | 
 directus_collections              | hidden                           | boolean                     | NO          | false
 directus_collections              | singleton                        | boolean                     | NO          | false
 directus_collections              | translations                     | json                        | YES         | 
 directus_collections              | archive_field                    | character varying           | YES         | 
 directus_collections              | archive_app_filter               | boolean                     | NO          | true
 directus_collections              | archive_value                    | character varying           | YES         | 
 directus_collections              | unarchive_value                  | character varying           | YES         | 
 directus_collections              | sort_field                       | character varying           | YES         | 
 directus_collections              | accountability                   | character varying           | YES         | 'all'::character varying
 directus_collections              | color                            | character varying           | YES         | 
 directus_collections              | item_duplication_fields          | json                        | YES         | 
 directus_collections              | sort                             | integer                     | YES         | 
 directus_collections              | group                            | character varying           | YES         | 
 directus_collections              | collapse                         | character varying           | NO          | 'open'::character varying
 directus_collections              | preview_url                      | character varying           | YES         | 
 directus_collections              | versioning                       | boolean                     | NO          | false
 directus_comments                 | id                               | uuid                        | NO          | 
 directus_comments                 | collection                       | character varying           | NO          | 
 directus_comments                 | item                             | character varying           | NO          | 
 directus_comments                 | comment                          | text                        | NO          | 
 directus_comments                 | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_comments                 | date_updated                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_comments                 | user_created                     | uuid                        | YES         | 
 directus_comments                 | user_updated                     | uuid                        | YES         | 
 directus_dashboards               | id                               | uuid                        | NO          | 
 directus_dashboards               | name                             | character varying           | NO          | 
 directus_dashboards               | icon                             | character varying           | NO          | 'dashboard'::character varying
 directus_dashboards               | note                             | text                        | YES         | 
 directus_dashboards               | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_dashboards               | user_created                     | uuid                        | YES         | 
 directus_dashboards               | color                            | character varying           | YES         | 
 directus_deployment_projects      | id                               | uuid                        | NO          | 
 directus_deployment_projects      | deployment                       | uuid                        | NO          | 
 directus_deployment_projects      | external_id                      | character varying           | NO          | 
 directus_deployment_projects      | name                             | character varying           | NO          | 
 directus_deployment_projects      | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_deployment_projects      | user_created                     | uuid                        | YES         | 
 directus_deployment_runs          | id                               | uuid                        | NO          | 
 directus_deployment_runs          | project                          | uuid                        | NO          | 
 directus_deployment_runs          | external_id                      | character varying           | NO          | 
 directus_deployment_runs          | target                           | character varying           | NO          | 
 directus_deployment_runs          | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_deployment_runs          | user_created                     | uuid                        | YES         | 
 directus_deployments              | id                               | uuid                        | NO          | 
 directus_deployments              | provider                         | character varying           | NO          | 
 directus_deployments              | credentials                      | text                        | YES         | 
 directus_deployments              | options                          | text                        | YES         | 
 directus_deployments              | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_deployments              | user_created                     | uuid                        | YES         | 
 directus_extensions               | enabled                          | boolean                     | NO          | true
 directus_extensions               | id                               | uuid                        | NO          | 
 directus_extensions               | folder                           | character varying           | NO          | 
 directus_extensions               | source                           | character varying           | NO          | 
 directus_extensions               | bundle                           | uuid                        | YES         | 
 directus_fields                   | id                               | integer                     | NO          | nextval('directus_fields_id_seq'::regclass)
 directus_fields                   | collection                       | character varying           | NO          | 
 directus_fields                   | field                            | character varying           | NO          | 
 directus_fields                   | special                          | character varying           | YES         | 
 directus_fields                   | interface                        | character varying           | YES         | 
 directus_fields                   | options                          | json                        | YES         | 
 directus_fields                   | display                          | character varying           | YES         | 
 directus_fields                   | display_options                  | json                        | YES         | 
 directus_fields                   | readonly                         | boolean                     | NO          | false
 directus_fields                   | hidden                           | boolean                     | NO          | false
 directus_fields                   | sort                             | integer                     | YES         | 
 directus_fields                   | width                            | character varying           | YES         | 'full'::character varying
 directus_fields                   | translations                     | json                        | YES         | 
 directus_fields                   | note                             | text                        | YES         | 
 directus_fields                   | conditions                       | json                        | YES         | 
 directus_fields                   | required                         | boolean                     | YES         | false
 directus_fields                   | group                            | character varying           | YES         | 
 directus_fields                   | validation                       | json                        | YES         | 
 directus_fields                   | validation_message               | text                        | YES         | 
 directus_fields                   | searchable                       | boolean                     | NO          | true
 directus_files                    | id                               | uuid                        | NO          | 
 directus_files                    | storage                          | character varying           | NO          | 
 directus_files                    | filename_disk                    | character varying           | YES         | 
 directus_files                    | filename_download                | character varying           | NO          | 
 directus_files                    | title                            | character varying           | YES         | 
 directus_files                    | type                             | character varying           | YES         | 
 directus_files                    | folder                           | uuid                        | YES         | 
 directus_files                    | uploaded_by                      | uuid                        | YES         | 
 directus_files                    | created_on                       | timestamp with time zone    | NO          | CURRENT_TIMESTAMP
 directus_files                    | modified_by                      | uuid                        | YES         | 
 directus_files                    | modified_on                      | timestamp with time zone    | NO          | CURRENT_TIMESTAMP
 directus_files                    | charset                          | character varying           | YES         | 
 directus_files                    | filesize                         | bigint                      | YES         | 
 directus_files                    | width                            | integer                     | YES         | 
 directus_files                    | height                           | integer                     | YES         | 
 directus_files                    | duration                         | integer                     | YES         | 
 directus_files                    | embed                            | character varying           | YES         | 
 directus_files                    | description                      | text                        | YES         | 
 directus_files                    | location                         | text                        | YES         | 
 directus_files                    | tags                             | text                        | YES         | 
 directus_files                    | metadata                         | json                        | YES         | 
 directus_files                    | focal_point_x                    | integer                     | YES         | 
 directus_files                    | focal_point_y                    | integer                     | YES         | 
 directus_files                    | tus_id                           | character varying           | YES         | 
 directus_files                    | tus_data                         | json                        | YES         | 
 directus_files                    | uploaded_on                      | timestamp with time zone    | YES         | 
 directus_flows                    | id                               | uuid                        | NO          | 
 directus_flows                    | name                             | character varying           | NO          | 
 directus_flows                    | icon                             | character varying           | YES         | 
 directus_flows                    | color                            | character varying           | YES         | 
 directus_flows                    | description                      | text                        | YES         | 
 directus_flows                    | status                           | character varying           | NO          | 'active'::character varying
 directus_flows                    | trigger                          | character varying           | YES         | 
 directus_flows                    | accountability                   | character varying           | YES         | 'all'::character varying
 directus_flows                    | options                          | json                        | YES         | 
 directus_flows                    | operation                        | uuid                        | YES         | 
 directus_flows                    | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_flows                    | user_created                     | uuid                        | YES         | 
 directus_folders                  | id                               | uuid                        | NO          | 
 directus_folders                  | name                             | character varying           | NO          | 
 directus_folders                  | parent                           | uuid                        | YES         | 
 directus_migrations               | version                          | character varying           | NO          | 
 directus_migrations               | name                             | character varying           | NO          | 
 directus_migrations               | timestamp                        | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_notifications            | id                               | integer                     | NO          | nextval('directus_notifications_id_seq'::regclass)
 directus_notifications            | timestamp                        | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_notifications            | status                           | character varying           | YES         | 'inbox'::character varying
 directus_notifications            | recipient                        | uuid                        | NO          | 
 directus_notifications            | sender                           | uuid                        | YES         | 
 directus_notifications            | subject                          | character varying           | NO          | 
 directus_notifications            | message                          | text                        | YES         | 
 directus_notifications            | collection                       | character varying           | YES         | 
 directus_notifications            | item                             | character varying           | YES         | 
 directus_operations               | id                               | uuid                        | NO          | 
 directus_operations               | name                             | character varying           | YES         | 
 directus_operations               | key                              | character varying           | NO          | 
 directus_operations               | type                             | character varying           | NO          | 
 directus_operations               | position_x                       | integer                     | NO          | 
 directus_operations               | position_y                       | integer                     | NO          | 
 directus_operations               | options                          | json                        | YES         | 
 directus_operations               | resolve                          | uuid                        | YES         | 
 directus_operations               | reject                           | uuid                        | YES         | 
 directus_operations               | flow                             | uuid                        | NO          | 
 directus_operations               | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_operations               | user_created                     | uuid                        | YES         | 
 directus_panels                   | id                               | uuid                        | NO          | 
 directus_panels                   | dashboard                        | uuid                        | NO          | 
 directus_panels                   | name                             | character varying           | YES         | 
 directus_panels                   | icon                             | character varying           | YES         | NULL::character varying
 directus_panels                   | color                            | character varying           | YES         | 
 directus_panels                   | show_header                      | boolean                     | NO          | false
 directus_panels                   | note                             | text                        | YES         | 
 directus_panels                   | type                             | character varying           | NO          | 
 directus_panels                   | position_x                       | integer                     | NO          | 
 directus_panels                   | position_y                       | integer                     | NO          | 
 directus_panels                   | width                            | integer                     | NO          | 
 directus_panels                   | height                           | integer                     | NO          | 
 directus_panels                   | options                          | json                        | YES         | 
 directus_panels                   | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_panels                   | user_created                     | uuid                        | YES         | 
 directus_permissions              | id                               | integer                     | NO          | nextval('directus_permissions_id_seq'::regclass)
 directus_permissions              | collection                       | character varying           | NO          | 
 directus_permissions              | action                           | character varying           | NO          | 
 directus_permissions              | permissions                      | json                        | YES         | 
 directus_permissions              | validation                       | json                        | YES         | 
 directus_permissions              | presets                          | json                        | YES         | 
 directus_permissions              | fields                           | text                        | YES         | 
 directus_permissions              | policy                           | uuid                        | NO          | 
 directus_policies                 | id                               | uuid                        | NO          | 
 directus_policies                 | name                             | character varying           | NO          | 
 directus_policies                 | icon                             | character varying           | NO          | 'badge'::character varying
 directus_policies                 | description                      | text                        | YES         | 
 directus_policies                 | ip_access                        | text                        | YES         | 
 directus_policies                 | enforce_tfa                      | boolean                     | NO          | false
 directus_policies                 | admin_access                     | boolean                     | NO          | false
 directus_policies                 | app_access                       | boolean                     | NO          | false
 directus_presets                  | id                               | integer                     | NO          | nextval('directus_presets_id_seq'::regclass)
 directus_presets                  | bookmark                         | character varying           | YES         | 
 directus_presets                  | user                             | uuid                        | YES         | 
 directus_presets                  | role                             | uuid                        | YES         | 
 directus_presets                  | collection                       | character varying           | YES         | 
 directus_presets                  | search                           | character varying           | YES         | 
 directus_presets                  | layout                           | character varying           | YES         | 'tabular'::character varying
 directus_presets                  | layout_query                     | json                        | YES         | 
 directus_presets                  | layout_options                   | json                        | YES         | 
 directus_presets                  | refresh_interval                 | integer                     | YES         | 
 directus_presets                  | filter                           | json                        | YES         | 
 directus_presets                  | icon                             | character varying           | YES         | 'bookmark'::character varying
 directus_presets                  | color                            | character varying           | YES         | 
 directus_relations                | id                               | integer                     | NO          | nextval('directus_relations_id_seq'::regclass)
 directus_relations                | many_collection                  | character varying           | NO          | 
 directus_relations                | many_field                       | character varying           | NO          | 
 directus_relations                | one_collection                   | character varying           | YES         | 
 directus_relations                | one_field                        | character varying           | YES         | 
 directus_relations                | one_collection_field             | character varying           | YES         | 
 directus_relations                | one_allowed_collections          | text                        | YES         | 
 directus_relations                | junction_field                   | character varying           | YES         | 
 directus_relations                | sort_field                       | character varying           | YES         | 
 directus_relations                | one_deselect_action              | character varying           | NO          | 'nullify'::character varying
 directus_revisions                | id                               | integer                     | NO          | nextval('directus_revisions_id_seq'::regclass)
 directus_revisions                | activity                         | integer                     | NO          | 
 directus_revisions                | collection                       | character varying           | NO          | 
 directus_revisions                | item                             | character varying           | NO          | 
 directus_revisions                | data                             | json                        | YES         | 
 directus_revisions                | delta                            | json                        | YES         | 
 directus_revisions                | parent                           | integer                     | YES         | 
 directus_revisions                | version                          | uuid                        | YES         | 
 directus_roles                    | id                               | uuid                        | NO          | 
 directus_roles                    | name                             | character varying           | NO          | 
 directus_roles                    | icon                             | character varying           | NO          | 'supervised_user_circle'::character varying
 directus_roles                    | description                      | text                        | YES         | 
 directus_roles                    | parent                           | uuid                        | YES         | 
 directus_sessions                 | token                            | character varying           | NO          | 
 directus_sessions                 | user                             | uuid                        | YES         | 
 directus_sessions                 | expires                          | timestamp with time zone    | NO          | 
 directus_sessions                 | ip                               | character varying           | YES         | 
 directus_sessions                 | user_agent                       | text                        | YES         | 
 directus_sessions                 | share                            | uuid                        | YES         | 
 directus_sessions                 | origin                           | character varying           | YES         | 
 directus_sessions                 | next_token                       | character varying           | YES         | 
 directus_settings                 | id                               | integer                     | NO          | nextval('directus_settings_id_seq'::regclass)
 directus_settings                 | project_name                     | character varying           | NO          | 'Directus'::character varying
 directus_settings                 | project_url                      | character varying           | YES         | 
 directus_settings                 | project_color                    | character varying           | NO          | '#6644FF'::character varying
 directus_settings                 | project_logo                     | uuid                        | YES         | 
 directus_settings                 | public_foreground                | uuid                        | YES         | 
 directus_settings                 | public_background                | uuid                        | YES         | 
 directus_settings                 | public_note                      | text                        | YES         | 
 directus_settings                 | auth_login_attempts              | integer                     | YES         | 25
 directus_settings                 | auth_password_policy             | character varying           | YES         | 
 directus_settings                 | storage_asset_transform          | character varying           | YES         | 'all'::character varying
 directus_settings                 | storage_asset_presets            | json                        | YES         | 
 directus_settings                 | custom_css                       | text                        | YES         | 
 directus_settings                 | storage_default_folder           | uuid                        | YES         | 
 directus_settings                 | basemaps                         | json                        | YES         | 
 directus_settings                 | mapbox_key                       | character varying           | YES         | 
 directus_settings                 | module_bar                       | json                        | YES         | 
 directus_settings                 | project_descriptor               | character varying           | YES         | 
 directus_settings                 | default_language                 | character varying           | NO          | 'en-US'::character varying
 directus_settings                 | custom_aspect_ratios             | json                        | YES         | 
 directus_settings                 | public_favicon                   | uuid                        | YES         | 
 directus_settings                 | default_appearance               | character varying           | NO          | 'auto'::character varying
 directus_settings                 | default_theme_light              | character varying           | YES         | 
 directus_settings                 | theme_light_overrides            | json                        | YES         | 
 directus_settings                 | default_theme_dark               | character varying           | YES         | 
 directus_settings                 | theme_dark_overrides             | json                        | YES         | 
 directus_settings                 | report_error_url                 | character varying           | YES         | 
 directus_settings                 | report_bug_url                   | character varying           | YES         | 
 directus_settings                 | report_feature_url               | character varying           | YES         | 
 directus_settings                 | public_registration              | boolean                     | NO          | false
 directus_settings                 | public_registration_verify_email | boolean                     | NO          | true
 directus_settings                 | public_registration_role         | uuid                        | YES         | 
 directus_settings                 | public_registration_email_filter | json                        | YES         | 
 directus_settings                 | visual_editor_urls               | json                        | YES         | 
 directus_settings                 | project_id                       | uuid                        | YES         | 
 directus_settings                 | mcp_enabled                      | boolean                     | NO          | false
 directus_settings                 | mcp_allow_deletes                | boolean                     | NO          | false
 directus_settings                 | mcp_prompts_collection           | character varying           | YES         | NULL::character varying
 directus_settings                 | mcp_system_prompt_enabled        | boolean                     | NO          | true
 directus_settings                 | mcp_system_prompt                | text                        | YES         | 
 directus_settings                 | project_owner                    | character varying           | YES         | 
 directus_settings                 | project_usage                    | character varying           | YES         | 
 directus_settings                 | org_name                         | character varying           | YES         | 
 directus_settings                 | product_updates                  | boolean                     | YES         | 
 directus_settings                 | project_status                   | character varying           | YES         | 
 directus_settings                 | ai_openai_api_key                | text                        | YES         | 
 directus_settings                 | ai_anthropic_api_key             | text                        | YES         | 
 directus_settings                 | ai_system_prompt                 | text                        | YES         | 
 directus_settings                 | ai_google_api_key                | text                        | YES         | 
 directus_settings                 | ai_openai_compatible_api_key     | text                        | YES         | 
 directus_settings                 | ai_openai_compatible_base_url    | text                        | YES         | 
 directus_settings                 | ai_openai_compatible_name        | text                        | YES         | 
 directus_settings                 | ai_openai_compatible_models      | json                        | YES         | 
 directus_settings                 | ai_openai_compatible_headers     | json                        | YES         | 
 directus_settings                 | ai_openai_allowed_models         | json                        | YES         | 
 directus_settings                 | ai_anthropic_allowed_models      | json                        | YES         | 
 directus_settings                 | ai_google_allowed_models         | json                        | YES         | 
 directus_settings                 | collaborative_editing_enabled    | boolean                     | NO          | false
 directus_shares                   | id                               | uuid                        | NO          | 
 directus_shares                   | name                             | character varying           | YES         | 
 directus_shares                   | collection                       | character varying           | NO          | 
 directus_shares                   | item                             | character varying           | NO          | 
 directus_shares                   | role                             | uuid                        | YES         | 
 directus_shares                   | password                         | character varying           | YES         | 
 directus_shares                   | user_created                     | uuid                        | YES         | 
 directus_shares                   | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_shares                   | date_start                       | timestamp with time zone    | YES         | 
 directus_shares                   | date_end                         | timestamp with time zone    | YES         | 
 directus_shares                   | times_used                       | integer                     | YES         | 0
 directus_shares                   | max_uses                         | integer                     | YES         | 
 directus_translations             | id                               | uuid                        | NO          | 
 directus_translations             | language                         | character varying           | NO          | 
 directus_translations             | key                              | character varying           | NO          | 
 directus_translations             | value                            | text                        | NO          | 
 directus_users                    | id                               | uuid                        | NO          | 
 directus_users                    | first_name                       | character varying           | YES         | 
 directus_users                    | last_name                        | character varying           | YES         | 
 directus_users                    | email                            | character varying           | YES         | 
 directus_users                    | password                         | character varying           | YES         | 
 directus_users                    | location                         | character varying           | YES         | 
 directus_users                    | title                            | character varying           | YES         | 
 directus_users                    | description                      | text                        | YES         | 
 directus_users                    | tags                             | json                        | YES         | 
 directus_users                    | avatar                           | uuid                        | YES         | 
 directus_users                    | language                         | character varying           | YES         | NULL::character varying
 directus_users                    | tfa_secret                       | character varying           | YES         | 
 directus_users                    | status                           | character varying           | NO          | 'active'::character varying
 directus_users                    | role                             | uuid                        | YES         | 
 directus_users                    | token                            | character varying           | YES         | 
 directus_users                    | last_access                      | timestamp with time zone    | YES         | 
 directus_users                    | last_page                        | character varying           | YES         | 
 directus_users                    | provider                         | character varying           | NO          | 'default'::character varying
 directus_users                    | external_identifier              | character varying           | YES         | 
 directus_users                    | auth_data                        | json                        | YES         | 
 directus_users                    | email_notifications              | boolean                     | YES         | true
 directus_users                    | appearance                       | character varying           | YES         | 
 directus_users                    | theme_dark                       | character varying           | YES         | 
 directus_users                    | theme_light                      | character varying           | YES         | 
 directus_users                    | theme_light_overrides            | json                        | YES         | 
 directus_users                    | theme_dark_overrides             | json                        | YES         | 
 directus_users                    | text_direction                   | character varying           | NO          | 'auto'::character varying
 directus_versions                 | id                               | uuid                        | NO          | 
 directus_versions                 | key                              | character varying           | NO          | 
 directus_versions                 | name                             | character varying           | YES         | 
 directus_versions                 | collection                       | character varying           | NO          | 
 directus_versions                 | item                             | character varying           | NO          | 
 directus_versions                 | hash                             | character varying           | YES         | 
 directus_versions                 | date_created                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_versions                 | date_updated                     | timestamp with time zone    | YES         | CURRENT_TIMESTAMP
 directus_versions                 | user_created                     | uuid                        | YES         | 
 directus_versions                 | user_updated                     | uuid                        | YES         | 
 directus_versions                 | delta                            | json                        | YES         | 
 inbound_event                     | id                               | uuid                        | NO          | gen_random_uuid()
 inbound_event                     | tenant_id                        | uuid                        | NO          | 
 inbound_event                     | provider                         | text                        | NO          | 
 inbound_event                     | provider_message_id              | character varying           | NO          | 
 inbound_event                     | event_type                       | character varying           | NO          | 
 inbound_event                     | raw_payload                      | jsonb                       | NO          | 
 inbound_event                     | received_at                      | timestamp with time zone    | NO          | now()
 inbound_event                     | status                           | text                        | NO          | 
 inbound_event                     | processing_started_at            | timestamp with time zone    | YES         | 
 inbound_event                     | retry_count                      | integer                     | NO          | 0
 inbound_event                     | next_attempt_at                  | timestamp with time zone    | YES         | 
 inbound_event                     | correlation_id                   | character varying           | NO          | 'system'::character varying
 inbound_event                     | processed_at                     | timestamp with time zone    | YES         | 
 inbound_event                     | error_code                       | character varying           | YES         | 
 inbound_event                     | error_summary                    | text                        | YES         | 
 message                           | id                               | uuid                        | NO          | 
 message                           | tenant_id                        | uuid                        | YES         | 
 message                           | conversation_id                  | uuid                        | YES         | 
 message                           | direction                        | character varying           | YES         | 
 message                           | content                          | text                        | YES         | 
 message                           | sent_at                          | timestamp without time zone | YES         | 
 message                           | provider                         | character varying           | YES         | 
 message                           | provider_message_id              | character varying           | YES         | 
 message                           | content_type                     | character varying           | YES         | 'text'::character varying
 message                           | correlation_id                   | character varying           | YES         | 
 message                           | metadata                         | jsonb                       | NO          | '{}'::jsonb
 message_delivery                  | id                               | uuid                        | NO          | 
 message_delivery                  | tenant_id                        | uuid                        | YES         | 
 message_delivery                  | message_id                       | uuid                        | YES         | 
 message_delivery                  | channel_account_id               | uuid                        | YES         | 
 message_delivery                  | status                           | character varying           | YES         | 'pending'::character varying
 message_delivery                  | attempt_count                    | integer                     | YES         | 0
 message_delivery                  | last_attempt_at                  | timestamp without time zone | YES         | 
 message_delivery                  | last_error_message               | text                        | YES         | 
 message_delivery                  | provider_message_id              | character varying           | YES         | 
 message_delivery                  | sending_started_at               | timestamp without time zone | YES         | 
 message_delivery                  | last_error_code                  | character varying           | YES         | 
 message_delivery                  | next_attempt_at                  | timestamp without time zone | YES         | 
 message_delivery                  | created_at                       | timestamp without time zone | YES         | now()
 message_delivery_status_receipt   | id                               | uuid                        | NO          | 
 message_delivery_status_receipt   | tenant_id                        | uuid                        | NO          | 
 message_delivery_status_receipt   | channel_account_id               | uuid                        | NO          | 
 message_delivery_status_receipt   | provider_message_id              | character varying           | NO          | 
 message_delivery_status_receipt   | status                           | character varying           | NO          | 
 message_delivery_status_receipt   | received_at                      | timestamp without time zone | NO          | now()
 message_delivery_status_receipt   | correlation_id                   | character varying           | NO          | 
 note                              | id                               | uuid                        | NO          | 
 note                              | activity_OK                      | uuid                        | YES         | 
 note                              | client_id                        | uuid                        | YES         | 
 note                              | author_user_id                   | uuid                        | YES         | 
 note                              | content                          | text                        | YES         | 
 note                              | visibility                       | character varying           | YES         | 'team'::character varying
 obs_active_tenants_24h            | active_tenants                   | bigint                      | YES         | 
 obs_active_tenants_24h            | total_messages                   | bigint                      | YES         | 
 obs_circuit_breaker_state         | tenant_id                        | uuid                        | YES         | 
 obs_circuit_breaker_state         | channel                          | character varying           | YES         | 
 obs_circuit_breaker_state         | channel_account_id               | uuid                        | YES         | 
 obs_circuit_breaker_state         | state                            | character varying           | YES         | 
 obs_circuit_breaker_state         | failure_count                    | integer                     | YES         | 
 obs_circuit_breaker_state         | next_retry_at                    | timestamp with time zone    | YES         | 
 obs_circuit_breaker_state         | half_open_inflight               | boolean                     | YES         | 
 obs_circuit_breaker_state         | updated_at                       | timestamp with time zone    | YES         | 
 obs_delivery_backlog_by_tenant    | tenant_id                        | uuid                        | YES         | 
 obs_delivery_backlog_by_tenant    | channel_account_id               | uuid                        | YES         | 
 obs_delivery_backlog_by_tenant    | pending_messages                 | bigint                      | YES         | 
 obs_delivery_performance_24h      | success_rate                     | double precision            | YES         | 
 obs_delivery_performance_24h      | failure_rate                     | double precision            | YES         | 
 obs_delivery_retry_queue          | tenant_id                        | uuid                        | YES         | 
 obs_delivery_retry_queue          | channel_account_id               | uuid                        | YES         | 
 obs_delivery_retry_queue          | retry_ready                      | bigint                      | YES         | 
 obs_delivery_stuck_sending        | tenant_id                        | uuid                        | YES         | 
 obs_delivery_stuck_sending        | channel_account_id               | uuid                        | YES         | 
 obs_delivery_stuck_sending        | message_id                       | uuid                        | YES         | 
 obs_delivery_stuck_sending        | attempt_count                    | integer                     | YES         | 
 obs_delivery_stuck_sending        | last_attempt_at                  | timestamp without time zone | YES         | 
 obs_delivery_success_rate_24h     | tenant_id                        | uuid                        | YES         | 
 obs_delivery_success_rate_24h     | success_count                    | bigint                      | YES         | 
 obs_delivery_success_rate_24h     | failed_count                     | bigint                      | YES         | 
 obs_delivery_success_rate_24h     | total_events                     | bigint                      | YES         | 
 obs_message_volume_24h            | messages_created                 | bigint                      | YES         | 
 obs_message_volume_24h            | messages_sent                    | bigint                      | YES         | 
 obs_message_volume_24h            | messages_delivered               | bigint                      | YES         | 
 obs_message_volume_24h            | messages_failed                  | bigint                      | YES         | 
 obs_platform_delivery_health      | pending_total                    | bigint                      | YES         | 
 obs_platform_delivery_health      | sending_total                    | bigint                      | YES         | 
 obs_platform_delivery_health      | failed_24h                       | bigint                      | YES         | 
 obs_platform_delivery_health      | success_24h                      | bigint                      | YES         | 
 obs_platform_delivery_health      | breaker_open_total               | bigint                      | YES         | 
 obs_tenant_delivery_health        | tenant_id                        | uuid                        | YES         | 
 obs_tenant_delivery_health        | pending_messages                 | bigint                      | YES         | 
 obs_tenant_delivery_health        | sending_messages                 | bigint                      | YES         | 
 obs_tenant_delivery_health        | failed_24h                       | bigint                      | YES         | 
 obs_tenant_delivery_health        | success_24h                      | bigint                      | YES         | 
 obs_tenant_delivery_health        | circuit_breaker_state            | text                        | YES         | 
 obs_tenant_message_volume_24h     | tenant_id                        | uuid                        | YES         | 
 obs_tenant_message_volume_24h     | messages_total                   | bigint                      | YES         | 
 obs_tenant_message_volume_24h     | sent                             | bigint                      | YES         | 
 obs_tenant_message_volume_24h     | delivered                        | bigint                      | YES         | 
 obs_tenant_message_volume_24h     | failed                           | bigint                      | YES         | 
 obs_worker_activity               | messages_pending                 | bigint                      | YES         | 
 obs_worker_activity               | messages_sending                 | bigint                      | YES         | 
 obs_worker_activity               | messages_stuck                   | bigint                      | YES         | 
 obs_worker_activity               | last_worker_activity             | timestamp without time zone | YES         | 
 outbox_event                      | id                               | uuid                        | NO          | 
 outbox_event                      | tenant_id                        | uuid                        | NO          | 
 outbox_event                      | event_type                       | character varying           | NO          | 
 outbox_event                      | aggregate_type                   | character varying           | NO          | 
 outbox_event                      | aggregate_id                     | uuid                        | NO          | 
 outbox_event                      | payload                          | jsonb                       | NO          | 
 outbox_event                      | correlation_id                   | character varying           | NO          | 
 outbox_event                      | status                           | character varying           | NO          | 
 outbox_event                      | retry_count                      | integer                     | NO          | 0
 outbox_event                      | created_at                       | timestamp with time zone    | NO          | now()
 outbox_event                      | published_at                     | timestamp with time zone    | YES         | 
 outbox_event                      | next_attempt_at                  | timestamp with time zone    | YES         | 
 outbox_event                      | processing_started_at            | timestamp with time zone    | YES         | 
 permission                        | id                               | uuid                        | NO          | 
 permission                        | tenant_id                        | uuid                        | YES         | 
 read_client_summary_card          | id                               | uuid                        | NO          | 
 read_client_summary_card          | client_id                        | uuid                        | YES         | 
 read_client_summary_card          | display_name                     | character varying           | YES         | 
 read_client_summary_card          | status                           | character varying           | YES         | 
 read_client_summary_card          | tags                             | json                        | YES         | 
 read_client_summary_card          | assigned_responsible_ids         | json                        | YES         | 
 read_client_summary_card          | last_activity_at                 | timestamp without time zone | YES         | 
 read_client_summary_card          | engagement_level                 | character varying           | YES         | 
 read_conversation_summary_card    | tenant_id                        | uuid                        | YES         | 
 read_conversation_summary_card    | conversation_id                  | uuid                        | YES         | 
 read_conversation_summary_card    | client_id                        | uuid                        | YES         | 
 read_conversation_summary_card    | channel                          | character varying           | YES         | 
 read_conversation_summary_card    | status                           | character varying           | YES         | 
 read_conversation_summary_card    | channel_account_id               | uuid                        | YES         | 
 read_conversation_summary_card    | message_count                    | bigint                      | YES         | 
 read_conversation_summary_card    | last_message_id                  | uuid                        | YES         | 
 read_conversation_summary_card    | last_message_direction           | character varying           | YES         | 
 read_conversation_summary_card    | last_message_at                  | timestamp without time zone | YES         | 
 responsible                       | id                               | uuid                        | NO          | 
 responsible                       | tenant_id                        | uuid                        | YES         | 
 responsible                       | user_id                          | uuid                        | YES         | 
 role                              | id                               | uuid                        | NO          | 
 role                              | tenant_id                        | uuid                        | YES         | 
 segment                           | id                               | uuid                        | NO          | 
 segment                           | tenant_id                        | uuid                        | YES         | 
 segment                           | code                             | character varying           | YES         | NULL::character varying
 segment                           | label                            | character varying           | YES         | 
 segment_membership                | id                               | uuid                        | NO          | 
 segment_membership                | tenant_id                        | uuid                        | YES         | 
 segment_membership                | segment_id                       | uuid                        | YES         | 
 segment_membership                | client_id                        | uuid                        | YES         | 
 tag                               | id                               | uuid                        | NO          | 
 tag                               | tenant_id                        | uuid                        | YES         | 
 tag                               | code                             | character varying           | YES         | NULL::character varying
 tag                               | label                            | character varying           | YES         | 
 task                              | id                               | uuid                        | NO          | 
 task                              | tenant_id                        | uuid                        | YES         | 
 task                              | client_id                        | uuid                        | YES         | 
 task                              | assigned_user_id                 | uuid                        | YES         | 
 task                              | title                            | character varying           | YES         | 
 task                              | status                           | character varying           | YES         | 'open'::character varying
 task                              | due_at                           | timestamp without time zone | YES         | 
 team                              | id                               | uuid                        | NO          | 
 team                              | tenant_id                        | uuid                        | YES         | 
 team_member                       | id                               | uuid                        | NO          | 
 team_member                       | tenant_id                        | uuid                        | YES         | 
 team_member                       | team_id                          | uuid                        | YES         | 
 team_member                       | user_id                          | uuid                        | YES         | 
 team_member                       | responsible_id                   | uuid                        | YES         | 
 tenant                            | id                               | uuid                        | NO          | 
 tenant_channel_health             | id                               | uuid                        | NO          | gen_random_uuid()
 tenant_channel_health             | tenant_id                        | uuid                        | NO          | 
 tenant_channel_health             | channel_account_id               | uuid                        | NO          | 
 tenant_channel_health             | channel                          | character varying           | NO          | 
 tenant_channel_health             | state                            | character varying           | NO          | 'closed'::character varying
 tenant_channel_health             | failure_count                    | integer                     | NO          | 0
 tenant_channel_health             | last_failure_at                  | timestamp with time zone    | YES         | 
 tenant_channel_health             | next_retry_at                    | timestamp with time zone    | YES         | 
 tenant_channel_health             | last_error_code                  | character varying           | YES         | 
 tenant_channel_health             | last_error_message               | text                        | YES         | 
 tenant_channel_health             | updated_at                       | timestamp with time zone    | NO          | now()
 tenant_channel_health             | half_open_inflight               | boolean                     | NO          | false
 tenant_channel_health             | allow_send                       | boolean                     | YES         | true
 tenant_settings                   | id                               | uuid                        | NO          | 
 tenant_settings                   | tenant_id                        | uuid                        | NO          | 
 user                              | id                               | uuid                        | NO          | 
 user                              | tenant_id                        | uuid                        | YES         | 
 user_role                         | id                               | uuid                        | NO          | 
 user_role                         | tenant_id                        | uuid                        | YES         | 
 user_role                         | user_id                          | uuid                        | YES         | 
 user_role                         | role_id                          | uuid                        | YES         | 
 v_circuit_breaker_state           | tenant_id                        | uuid                        | YES         | 
 v_circuit_breaker_state           | channel                          | character varying           | YES         | 
 v_circuit_breaker_state           | channel_account_id               | uuid                        | YES         | 
 v_circuit_breaker_state           | state                            | character varying           | YES         | 
 v_circuit_breaker_state           | failure_count                    | integer                     | YES         | 
 v_circuit_breaker_state           | next_retry_at                    | timestamp with time zone    | YES         | 
 v_circuit_breaker_state           | half_open_inflight               | boolean                     | YES         | 
 v_circuit_breaker_state           | updated_at                       | timestamp with time zone    | YES         | 
 v_delivery_backlog_by_tenant      | tenant_id                        | uuid                        | YES         | 
 v_delivery_backlog_by_tenant      | channel_account_id               | uuid                        | YES         | 
 v_delivery_backlog_by_tenant      | pending_messages                 | bigint                      | YES         | 
 v_delivery_latency_ms_p50_p95_24h | tenant_id                        | uuid                        | YES         | 
 v_delivery_latency_ms_p50_p95_24h | latency_p50_ms                   | double precision            | YES         | 
 v_delivery_latency_ms_p50_p95_24h | latency_p95_ms                   | double precision            | YES         | 
 v_delivery_retry_queue            | tenant_id                        | uuid                        | YES         | 
 v_delivery_retry_queue            | channel_account_id               | uuid                        | YES         | 
 v_delivery_retry_queue            | retry_ready                      | bigint                      | YES         | 
 v_delivery_success_rate_24h       | tenant_id                        | uuid                        | YES         | 
 v_delivery_success_rate_24h       | success_count                    | bigint                      | YES         | 
 v_delivery_success_rate_24h       | failed_count                     | bigint                      | YES         | 
 v_delivery_success_rate_24h       | total_events                     | bigint                      | YES         | 
 v_unknown_message_id_rate_24h     | tenant_id                        | uuid                        | YES         | 
 v_unknown_message_id_rate_24h     | unknown_events                   | bigint                      | YES         | 
 v_unknown_message_id_rate_24h     | total_events                     | bigint                      | YES         | 
(601 rows)


## DATABASE INDEXES

            tablename            |                           indexname                            |                                                                                indexdef                                                                                 
---------------------------------+----------------------------------------------------------------+-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 activity                        | activity_pkey                                                  | CREATE UNIQUE INDEX activity_pkey ON public.activity USING btree (id)
 attachment                      | attachment_pkey                                                | CREATE UNIQUE INDEX attachment_pkey ON public.attachment USING btree (id)
 channel_account                 | channel_account_pkey                                           | CREATE UNIQUE INDEX channel_account_pkey ON public.channel_account USING btree (id)
 channel_account                 | ux_channel_account_identifier_global                           | CREATE UNIQUE INDEX ux_channel_account_identifier_global ON public.channel_account USING btree (identifier) WHERE (identifier IS NOT NULL)
 channel_account                 | channel_account_tenant_identifier_unique                       | CREATE UNIQUE INDEX channel_account_tenant_identifier_unique ON public.channel_account USING btree (tenant_id, identifier)
 channel_account                 | channel_account_tenant_channel_unique                          | CREATE UNIQUE INDEX channel_account_tenant_channel_unique ON public.channel_account USING btree (tenant_id, channel)
 client                          | ix_client_messaging_active                                     | CREATE INDEX ix_client_messaging_active ON public.client USING btree (tenant_id) WHERE ((consent_given = true) AND (messaging_paused = false))
 client                          | client_pkey                                                    | CREATE UNIQUE INDEX client_pkey ON public.client USING btree (id)
 client                          | uq_client_tenant_external                                      | CREATE UNIQUE INDEX uq_client_tenant_external ON public.client USING btree (tenant_id, external_id)
 client_profile                  | client_profile_client_id_unique                                | CREATE UNIQUE INDEX client_profile_client_id_unique ON public.client_profile USING btree (client_id)
 client_profile                  | client_profile_pkey                                            | CREATE UNIQUE INDEX client_profile_pkey ON public.client_profile USING btree (id)
 client_tag                      | client_tag_tag_id_unique                                       | CREATE UNIQUE INDEX client_tag_tag_id_unique ON public.client_tag USING btree (tag_id)
 client_tag                      | client_tag_client_id_unique                                    | CREATE UNIQUE INDEX client_tag_client_id_unique ON public.client_tag USING btree (client_id)
 client_tag                      | client_tag_pkey                                                | CREATE UNIQUE INDEX client_tag_pkey ON public.client_tag USING btree (id)
 client_tag                      | client_tag_tenant_id_unique                                    | CREATE UNIQUE INDEX client_tag_tenant_id_unique ON public.client_tag USING btree (tenant_id)
 conversation                    | idx_conversation_tenant_channel_user                           | CREATE INDEX idx_conversation_tenant_channel_user ON public.conversation USING btree (tenant_id, channel, external_user_identifier)
 conversation                    | conversation_pkey                                              | CREATE UNIQUE INDEX conversation_pkey ON public.conversation USING btree (id)
 directus_access                 | directus_access_pkey                                           | CREATE UNIQUE INDEX directus_access_pkey ON public.directus_access USING btree (id)
 directus_activity               | directus_activity_pkey                                         | CREATE UNIQUE INDEX directus_activity_pkey ON public.directus_activity USING btree (id)
 directus_activity               | directus_activity_timestamp_index                              | CREATE INDEX directus_activity_timestamp_index ON public.directus_activity USING btree ("timestamp")
 directus_collections            | directus_collections_pkey                                      | CREATE UNIQUE INDEX directus_collections_pkey ON public.directus_collections USING btree (collection)
 directus_comments               | directus_comments_pkey                                         | CREATE UNIQUE INDEX directus_comments_pkey ON public.directus_comments USING btree (id)
 directus_dashboards             | directus_dashboards_pkey                                       | CREATE UNIQUE INDEX directus_dashboards_pkey ON public.directus_dashboards USING btree (id)
 directus_deployment_projects    | directus_deployment_projects_deployment_external_id_unique     | CREATE UNIQUE INDEX directus_deployment_projects_deployment_external_id_unique ON public.directus_deployment_projects USING btree (deployment, external_id)
 directus_deployment_projects    | directus_deployment_projects_pkey                              | CREATE UNIQUE INDEX directus_deployment_projects_pkey ON public.directus_deployment_projects USING btree (id)
 directus_deployment_runs        | directus_deployment_runs_pkey                                  | CREATE UNIQUE INDEX directus_deployment_runs_pkey ON public.directus_deployment_runs USING btree (id)
 directus_deployments            | directus_deployments_pkey                                      | CREATE UNIQUE INDEX directus_deployments_pkey ON public.directus_deployments USING btree (id)
 directus_deployments            | directus_deployments_provider_unique                           | CREATE UNIQUE INDEX directus_deployments_provider_unique ON public.directus_deployments USING btree (provider)
 directus_extensions             | directus_extensions_pkey                                       | CREATE UNIQUE INDEX directus_extensions_pkey ON public.directus_extensions USING btree (id)
 directus_fields                 | directus_fields_pkey                                           | CREATE UNIQUE INDEX directus_fields_pkey ON public.directus_fields USING btree (id)
 directus_files                  | directus_files_pkey                                            | CREATE UNIQUE INDEX directus_files_pkey ON public.directus_files USING btree (id)
 directus_flows                  | directus_flows_operation_unique                                | CREATE UNIQUE INDEX directus_flows_operation_unique ON public.directus_flows USING btree (operation)
 directus_flows                  | directus_flows_pkey                                            | CREATE UNIQUE INDEX directus_flows_pkey ON public.directus_flows USING btree (id)
 directus_folders                | directus_folders_pkey                                          | CREATE UNIQUE INDEX directus_folders_pkey ON public.directus_folders USING btree (id)
 directus_migrations             | directus_migrations_pkey                                       | CREATE UNIQUE INDEX directus_migrations_pkey ON public.directus_migrations USING btree (version)
 directus_notifications          | directus_notifications_pkey                                    | CREATE UNIQUE INDEX directus_notifications_pkey ON public.directus_notifications USING btree (id)
 directus_operations             | directus_operations_reject_unique                              | CREATE UNIQUE INDEX directus_operations_reject_unique ON public.directus_operations USING btree (reject)
 directus_operations             | directus_operations_resolve_unique                             | CREATE UNIQUE INDEX directus_operations_resolve_unique ON public.directus_operations USING btree (resolve)
 directus_operations             | directus_operations_pkey                                       | CREATE UNIQUE INDEX directus_operations_pkey ON public.directus_operations USING btree (id)
 directus_panels                 | directus_panels_pkey                                           | CREATE UNIQUE INDEX directus_panels_pkey ON public.directus_panels USING btree (id)
 directus_permissions            | directus_permissions_pkey                                      | CREATE UNIQUE INDEX directus_permissions_pkey ON public.directus_permissions USING btree (id)
 directus_policies               | directus_policies_pkey                                         | CREATE UNIQUE INDEX directus_policies_pkey ON public.directus_policies USING btree (id)
 directus_presets                | directus_presets_pkey                                          | CREATE UNIQUE INDEX directus_presets_pkey ON public.directus_presets USING btree (id)
 directus_relations              | directus_relations_pkey                                        | CREATE UNIQUE INDEX directus_relations_pkey ON public.directus_relations USING btree (id)
 directus_revisions              | directus_revisions_pkey                                        | CREATE UNIQUE INDEX directus_revisions_pkey ON public.directus_revisions USING btree (id)
 directus_revisions              | directus_revisions_activity_index                              | CREATE INDEX directus_revisions_activity_index ON public.directus_revisions USING btree (activity)
 directus_revisions              | directus_revisions_parent_index                                | CREATE INDEX directus_revisions_parent_index ON public.directus_revisions USING btree (parent)
 directus_roles                  | directus_roles_pkey                                            | CREATE UNIQUE INDEX directus_roles_pkey ON public.directus_roles USING btree (id)
 directus_sessions               | directus_sessions_pkey                                         | CREATE UNIQUE INDEX directus_sessions_pkey ON public.directus_sessions USING btree (token)
 directus_settings               | directus_settings_pkey                                         | CREATE UNIQUE INDEX directus_settings_pkey ON public.directus_settings USING btree (id)
 directus_shares                 | directus_shares_pkey                                           | CREATE UNIQUE INDEX directus_shares_pkey ON public.directus_shares USING btree (id)
 directus_translations           | directus_translations_pkey                                     | CREATE UNIQUE INDEX directus_translations_pkey ON public.directus_translations USING btree (id)
 directus_users                  | directus_users_email_unique                                    | CREATE UNIQUE INDEX directus_users_email_unique ON public.directus_users USING btree (email)
 directus_users                  | directus_users_pkey                                            | CREATE UNIQUE INDEX directus_users_pkey ON public.directus_users USING btree (id)
 directus_users                  | directus_users_token_unique                                    | CREATE UNIQUE INDEX directus_users_token_unique ON public.directus_users USING btree (token)
 directus_users                  | directus_users_external_identifier_unique                      | CREATE UNIQUE INDEX directus_users_external_identifier_unique ON public.directus_users USING btree (external_identifier)
 directus_versions               | directus_versions_pkey                                         | CREATE UNIQUE INDEX directus_versions_pkey ON public.directus_versions USING btree (id)
 inbound_event                   | inbound_event_pkey                                             | CREATE UNIQUE INDEX inbound_event_pkey ON public.inbound_event USING btree (id)
 inbound_event                   | inbound_event_idx_received_at                                  | CREATE INDEX inbound_event_idx_received_at ON public.inbound_event USING btree (received_at)
 inbound_event                   | inbound_event_uq_tenant_provider_msg                           | CREATE UNIQUE INDEX inbound_event_uq_tenant_provider_msg ON public.inbound_event USING btree (tenant_id, provider_message_id)
 inbound_event                   | inbound_event_idx_tenant_status_next_attempt                   | CREATE INDEX inbound_event_idx_tenant_status_next_attempt ON public.inbound_event USING btree (tenant_id, status, next_attempt_at)
 message                         | message_pkey                                                   | CREATE UNIQUE INDEX message_pkey ON public.message USING btree (id)
 message                         | uq_message_provider_inbound                                    | CREATE UNIQUE INDEX uq_message_provider_inbound ON public.message USING btree (tenant_id, provider, provider_message_id) WHERE ((direction)::text = 'inbound'::text)
 message_delivery                | message_delivery_message_id_unique                             | CREATE UNIQUE INDEX message_delivery_message_id_unique ON public.message_delivery USING btree (message_id)
 message_delivery                | ix_md_channel_status_next                                      | CREATE INDEX ix_md_channel_status_next ON public.message_delivery USING btree (channel_account_id, status, next_attempt_at)
 message_delivery                | ix_md_tenant_status_next                                       | CREATE INDEX ix_md_tenant_status_next ON public.message_delivery USING btree (tenant_id, status, next_attempt_at)
 message_delivery                | ux_message_delivery_provider                                   | CREATE UNIQUE INDEX ux_message_delivery_provider ON public.message_delivery USING btree (tenant_id, provider_message_id) WHERE (provider_message_id IS NOT NULL)
 message_delivery                | ix_message_delivery_channel_status                             | CREATE INDEX ix_message_delivery_channel_status ON public.message_delivery USING btree (channel_account_id, status)
 message_delivery                | ix_message_delivery_tenant_status_attempt                      | CREATE INDEX ix_message_delivery_tenant_status_attempt ON public.message_delivery USING btree (tenant_id, status, last_attempt_at)
 message_delivery                | message_delivery_pkey                                          | CREATE UNIQUE INDEX message_delivery_pkey ON public.message_delivery USING btree (id)
 message_delivery_status_receipt | uq_md_status_receipt                                           | CREATE UNIQUE INDEX uq_md_status_receipt ON public.message_delivery_status_receipt USING btree (tenant_id, channel_account_id, provider_message_id, status)
 message_delivery_status_receipt | message_delivery_status_receipt_pkey                           | CREATE UNIQUE INDEX message_delivery_status_receipt_pkey ON public.message_delivery_status_receipt USING btree (id)
 message_delivery_status_receipt | ix_md_status_receipt_lookup                                    | CREATE INDEX ix_md_status_receipt_lookup ON public.message_delivery_status_receipt USING btree (tenant_id, channel_account_id, provider_message_id)
 note                            | note_pkey                                                      | CREATE UNIQUE INDEX note_pkey ON public.note USING btree (id)
 outbox_event                    | ix_outbox_aggregate                                            | CREATE INDEX ix_outbox_aggregate ON public.outbox_event USING btree (aggregate_type, aggregate_id)
 outbox_event                    | ix_outbox_aggregate_created                                    | CREATE INDEX ix_outbox_aggregate_created ON public.outbox_event USING btree (aggregate_type, aggregate_id, created_at)
 outbox_event                    | ix_outbox_tenant                                               | CREATE INDEX ix_outbox_tenant ON public.outbox_event USING btree (tenant_id)
 outbox_event                    | ix_outbox_status                                               | CREATE INDEX ix_outbox_status ON public.outbox_event USING btree (status, created_at)
 outbox_event                    | ix_outbox_tenant_status                                        | CREATE INDEX ix_outbox_tenant_status ON public.outbox_event USING btree (tenant_id, status, created_at)
 outbox_event                    | outbox_event_pkey                                              | CREATE UNIQUE INDEX outbox_event_pkey ON public.outbox_event USING btree (id)
 permission                      | permission_pkey                                                | CREATE UNIQUE INDEX permission_pkey ON public.permission USING btree (id)
 read_client_summary_card        | read_client_summary_card_pkey                                  | CREATE UNIQUE INDEX read_client_summary_card_pkey ON public.read_client_summary_card USING btree (id)
 responsible                     | responsible_pkey                                               | CREATE UNIQUE INDEX responsible_pkey ON public.responsible USING btree (id)
 role                            | role_pkey                                                      | CREATE UNIQUE INDEX role_pkey ON public.role USING btree (id)
 segment                         | segment_code_unique                                            | CREATE UNIQUE INDEX segment_code_unique ON public.segment USING btree (code)
 segment                         | segment_tenant_id_unique                                       | CREATE UNIQUE INDEX segment_tenant_id_unique ON public.segment USING btree (tenant_id)
 segment                         | segment_pkey                                                   | CREATE UNIQUE INDEX segment_pkey ON public.segment USING btree (id)
 segment_membership              | segment_membership_pkey                                        | CREATE UNIQUE INDEX segment_membership_pkey ON public.segment_membership USING btree (id)
 segment_membership              | segment_membership_client_id_unique                            | CREATE UNIQUE INDEX segment_membership_client_id_unique ON public.segment_membership USING btree (client_id)
 segment_membership              | segment_membership_segment_id_unique                           | CREATE UNIQUE INDEX segment_membership_segment_id_unique ON public.segment_membership USING btree (segment_id)
 segment_membership              | segment_membership_tenant_id_unique                            | CREATE UNIQUE INDEX segment_membership_tenant_id_unique ON public.segment_membership USING btree (tenant_id)
 tag                             | tag_code_unique                                                | CREATE UNIQUE INDEX tag_code_unique ON public.tag USING btree (code)
 tag                             | tag_pkey                                                       | CREATE UNIQUE INDEX tag_pkey ON public.tag USING btree (id)
 tag                             | tag_tenant_id_unique                                           | CREATE UNIQUE INDEX tag_tenant_id_unique ON public.tag USING btree (tenant_id)
 task                            | task_pkey                                                      | CREATE UNIQUE INDEX task_pkey ON public.task USING btree (id)
 team                            | team_pkey                                                      | CREATE UNIQUE INDEX team_pkey ON public.team USING btree (id)
 team_member                     | team_member_pkey                                               | CREATE UNIQUE INDEX team_member_pkey ON public.team_member USING btree (id)
 tenant                          | tenant_pkey                                                    | CREATE UNIQUE INDEX tenant_pkey ON public.tenant USING btree (id)
 tenant_channel_health           | tenant_channel_health_tenant_id_channel_account_id_channel_key | CREATE UNIQUE INDEX tenant_channel_health_tenant_id_channel_account_id_channel_key ON public.tenant_channel_health USING btree (tenant_id, channel_account_id, channel)
 tenant_channel_health           | ix_tch_state_retry                                             | CREATE INDEX ix_tch_state_retry ON public.tenant_channel_health USING btree (state, next_retry_at)
 tenant_channel_health           | tenant_channel_health_pkey                                     | CREATE UNIQUE INDEX tenant_channel_health_pkey ON public.tenant_channel_health USING btree (id)
 tenant_settings                 | tenant_settings_pkey                                           | CREATE UNIQUE INDEX tenant_settings_pkey ON public.tenant_settings USING btree (id)
 tenant_settings                 | tenant_settings_tenant_id_unique                               | CREATE UNIQUE INDEX tenant_settings_tenant_id_unique ON public.tenant_settings USING btree (tenant_id)
 user                            | user_pkey                                                      | CREATE UNIQUE INDEX user_pkey ON public."user" USING btree (id)
 user_role                       | user_role_pkey                                                 | CREATE UNIQUE INDEX user_role_pkey ON public.user_role USING btree (id)
 user_role                       | user_role_tenant_id_unique                                     | CREATE UNIQUE INDEX user_role_tenant_id_unique ON public.user_role USING btree (tenant_id)
(106 rows)


## DATABASE CONSTRAINTS

                            conname                             |                 table                  |                                                                             pg_get_constraintdef                                                                             
----------------------------------------------------------------+----------------------------------------+------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 yes_or_no_check                                                | -                                      | CHECK (((VALUE)::text = ANY ((ARRAY['YES'::character varying, 'NO'::character varying])::text[])))
 cardinal_number_domain_check                                   | -                                      | CHECK ((VALUE >= 0))
 activity_client_id_foreign                                     | activity                               | FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE SET NULL
 activity_pkey                                                  | activity                               | PRIMARY KEY (id)
 activity_tenant_id_foreign                                     | activity                               | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 attachment_message_id_foreign                                  | attachment                             | FOREIGN KEY (message_id) REFERENCES message(id) ON DELETE SET NULL
 attachment_file_id_foreign                                     | attachment                             | FOREIGN KEY (file_id) REFERENCES directus_files(id)
 attachment_pkey                                                | attachment                             | PRIMARY KEY (id)
 attachment_tenant_id_foreign                                   | attachment                             | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 attachment_note_id_foreign                                     | attachment                             | FOREIGN KEY (note_id) REFERENCES note(id) ON DELETE SET NULL
 channel_account_pkey                                           | channel_account                        | PRIMARY KEY (id)
 channel_account_tenant_identifier_unique                       | channel_account                        | UNIQUE (tenant_id, identifier)
 channel_account_tenant_id_foreign                              | channel_account                        | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 channel_account_tenant_channel_unique                          | channel_account                        | UNIQUE (tenant_id, channel)
 client_tenant_id_foreign                                       | client                                 | FOREIGN KEY (tenant_id) REFERENCES tenant(id)
 client_primary_responsible_id_foreign                          | client                                 | FOREIGN KEY (primary_responsible_id) REFERENCES responsible(id) ON DELETE SET NULL
 client_pkey                                                    | client                                 | PRIMARY KEY (id)
 client_profile_client_id_unique                                | client_profile                         | UNIQUE (client_id)
 client_profile_client_id_foreign                               | client_profile                         | FOREIGN KEY (client_id) REFERENCES client(id)
 client_profile_pkey                                            | client_profile                         | PRIMARY KEY (id)
 client_profile_tenant_id_foreign                               | client_profile                         | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 client_tag_client_id_foreign                                   | client_tag                             | FOREIGN KEY (client_id) REFERENCES client(id)
 client_tag_tag_id_foreign                                      | client_tag                             | FOREIGN KEY (tag_id) REFERENCES tag(id)
 client_tag_tag_id_unique                                       | client_tag                             | UNIQUE (tag_id)
 client_tag_client_id_unique                                    | client_tag                             | UNIQUE (client_id)
 client_tag_tenant_id_unique                                    | client_tag                             | UNIQUE (tenant_id)
 client_tag_tenant_id_foreign                                   | client_tag                             | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 client_tag_pkey                                                | client_tag                             | PRIMARY KEY (id)
 conversation_client_id_foreign                                 | conversation                           | FOREIGN KEY (client_id) REFERENCES client(id)
 conversation_tenant_id_foreign                                 | conversation                           | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 conversation_channel_account_id_foreign                        | conversation                           | FOREIGN KEY (channel_account_id) REFERENCES channel_account(id)
 conversation_pkey                                              | conversation                           | PRIMARY KEY (id)
 tenant_metrics_timeseries_pkey                                 | core_metrics.tenant_metrics_timeseries | PRIMARY KEY (snapshot_date, tenant_id)
 directus_access_user_foreign                                   | directus_access                        | FOREIGN KEY ("user") REFERENCES directus_users(id) ON DELETE CASCADE
 directus_access_pkey                                           | directus_access                        | PRIMARY KEY (id)
 directus_access_role_foreign                                   | directus_access                        | FOREIGN KEY (role) REFERENCES directus_roles(id) ON DELETE CASCADE
 directus_access_policy_foreign                                 | directus_access                        | FOREIGN KEY (policy) REFERENCES directus_policies(id) ON DELETE CASCADE
 directus_activity_pkey                                         | directus_activity                      | PRIMARY KEY (id)
 directus_collections_group_foreign                             | directus_collections                   | FOREIGN KEY ("group") REFERENCES directus_collections(collection)
 directus_collections_pkey                                      | directus_collections                   | PRIMARY KEY (collection)
 directus_comments_pkey                                         | directus_comments                      | PRIMARY KEY (id)
 directus_comments_user_updated_foreign                         | directus_comments                      | FOREIGN KEY (user_updated) REFERENCES directus_users(id)
 directus_comments_user_created_foreign                         | directus_comments                      | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_dashboards_pkey                                       | directus_dashboards                    | PRIMARY KEY (id)
 directus_dashboards_user_created_foreign                       | directus_dashboards                    | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_deployment_projects_deployment_foreign                | directus_deployment_projects           | FOREIGN KEY (deployment) REFERENCES directus_deployments(id) ON DELETE CASCADE
 directus_deployment_projects_pkey                              | directus_deployment_projects           | PRIMARY KEY (id)
 directus_deployment_projects_deployment_external_id_unique     | directus_deployment_projects           | UNIQUE (deployment, external_id)
 directus_deployment_projects_user_created_foreign              | directus_deployment_projects           | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_deployment_runs_user_created_foreign                  | directus_deployment_runs               | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_deployment_runs_pkey                                  | directus_deployment_runs               | PRIMARY KEY (id)
 directus_deployment_runs_project_foreign                       | directus_deployment_runs               | FOREIGN KEY (project) REFERENCES directus_deployment_projects(id) ON DELETE CASCADE
 directus_deployments_provider_unique                           | directus_deployments                   | UNIQUE (provider)
 directus_deployments_user_created_foreign                      | directus_deployments                   | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_deployments_pkey                                      | directus_deployments                   | PRIMARY KEY (id)
 directus_extensions_pkey                                       | directus_extensions                    | PRIMARY KEY (id)
 directus_fields_pkey                                           | directus_fields                        | PRIMARY KEY (id)
 directus_files_pkey                                            | directus_files                         | PRIMARY KEY (id)
 directus_files_uploaded_by_foreign                             | directus_files                         | FOREIGN KEY (uploaded_by) REFERENCES directus_users(id)
 directus_files_modified_by_foreign                             | directus_files                         | FOREIGN KEY (modified_by) REFERENCES directus_users(id)
 directus_files_folder_foreign                                  | directus_files                         | FOREIGN KEY (folder) REFERENCES directus_folders(id) ON DELETE SET NULL
 directus_flows_pkey                                            | directus_flows                         | PRIMARY KEY (id)
 directus_flows_user_created_foreign                            | directus_flows                         | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_flows_operation_unique                                | directus_flows                         | UNIQUE (operation)
 directus_folders_pkey                                          | directus_folders                       | PRIMARY KEY (id)
 directus_folders_parent_foreign                                | directus_folders                       | FOREIGN KEY (parent) REFERENCES directus_folders(id)
 directus_migrations_pkey                                       | directus_migrations                    | PRIMARY KEY (version)
 directus_notifications_recipient_foreign                       | directus_notifications                 | FOREIGN KEY (recipient) REFERENCES directus_users(id) ON DELETE CASCADE
 directus_notifications_sender_foreign                          | directus_notifications                 | FOREIGN KEY (sender) REFERENCES directus_users(id)
 directus_notifications_pkey                                    | directus_notifications                 | PRIMARY KEY (id)
 directus_operations_pkey                                       | directus_operations                    | PRIMARY KEY (id)
 directus_operations_resolve_unique                             | directus_operations                    | UNIQUE (resolve)
 directus_operations_user_created_foreign                       | directus_operations                    | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_operations_reject_foreign                             | directus_operations                    | FOREIGN KEY (reject) REFERENCES directus_operations(id)
 directus_operations_reject_unique                              | directus_operations                    | UNIQUE (reject)
 directus_operations_resolve_foreign                            | directus_operations                    | FOREIGN KEY (resolve) REFERENCES directus_operations(id)
 directus_operations_flow_foreign                               | directus_operations                    | FOREIGN KEY (flow) REFERENCES directus_flows(id) ON DELETE CASCADE
 directus_panels_user_created_foreign                           | directus_panels                        | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_panels_dashboard_foreign                              | directus_panels                        | FOREIGN KEY (dashboard) REFERENCES directus_dashboards(id) ON DELETE CASCADE
 directus_panels_pkey                                           | directus_panels                        | PRIMARY KEY (id)
 directus_permissions_policy_foreign                            | directus_permissions                   | FOREIGN KEY (policy) REFERENCES directus_policies(id) ON DELETE CASCADE
 directus_permissions_pkey                                      | directus_permissions                   | PRIMARY KEY (id)
 directus_policies_pkey                                         | directus_policies                      | PRIMARY KEY (id)
 directus_presets_pkey                                          | directus_presets                       | PRIMARY KEY (id)
 directus_presets_role_foreign                                  | directus_presets                       | FOREIGN KEY (role) REFERENCES directus_roles(id) ON DELETE CASCADE
 directus_presets_user_foreign                                  | directus_presets                       | FOREIGN KEY ("user") REFERENCES directus_users(id) ON DELETE CASCADE
 directus_relations_pkey                                        | directus_relations                     | PRIMARY KEY (id)
 directus_revisions_activity_foreign                            | directus_revisions                     | FOREIGN KEY (activity) REFERENCES directus_activity(id) ON DELETE CASCADE
 directus_revisions_parent_foreign                              | directus_revisions                     | FOREIGN KEY (parent) REFERENCES directus_revisions(id)
 directus_revisions_pkey                                        | directus_revisions                     | PRIMARY KEY (id)
 directus_revisions_version_foreign                             | directus_revisions                     | FOREIGN KEY (version) REFERENCES directus_versions(id) ON DELETE CASCADE
 directus_roles_parent_foreign                                  | directus_roles                         | FOREIGN KEY (parent) REFERENCES directus_roles(id)
 directus_roles_pkey                                            | directus_roles                         | PRIMARY KEY (id)
 directus_sessions_user_foreign                                 | directus_sessions                      | FOREIGN KEY ("user") REFERENCES directus_users(id) ON DELETE CASCADE
 directus_sessions_pkey                                         | directus_sessions                      | PRIMARY KEY (token)
 directus_sessions_share_foreign                                | directus_sessions                      | FOREIGN KEY (share) REFERENCES directus_shares(id) ON DELETE CASCADE
 directus_settings_public_foreground_foreign                    | directus_settings                      | FOREIGN KEY (public_foreground) REFERENCES directus_files(id)
 directus_settings_pkey                                         | directus_settings                      | PRIMARY KEY (id)
 directus_settings_storage_default_folder_foreign               | directus_settings                      | FOREIGN KEY (storage_default_folder) REFERENCES directus_folders(id) ON DELETE SET NULL
 directus_settings_public_favicon_foreign                       | directus_settings                      | FOREIGN KEY (public_favicon) REFERENCES directus_files(id)
 directus_settings_public_registration_role_foreign             | directus_settings                      | FOREIGN KEY (public_registration_role) REFERENCES directus_roles(id) ON DELETE SET NULL
 directus_settings_public_background_foreign                    | directus_settings                      | FOREIGN KEY (public_background) REFERENCES directus_files(id)
 directus_settings_project_logo_foreign                         | directus_settings                      | FOREIGN KEY (project_logo) REFERENCES directus_files(id)
 directus_shares_user_created_foreign                           | directus_shares                        | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_shares_role_foreign                                   | directus_shares                        | FOREIGN KEY (role) REFERENCES directus_roles(id) ON DELETE CASCADE
 directus_shares_collection_foreign                             | directus_shares                        | FOREIGN KEY (collection) REFERENCES directus_collections(collection) ON DELETE CASCADE
 directus_shares_pkey                                           | directus_shares                        | PRIMARY KEY (id)
 directus_translations_pkey                                     | directus_translations                  | PRIMARY KEY (id)
 directus_users_token_unique                                    | directus_users                         | UNIQUE (token)
 directus_users_external_identifier_unique                      | directus_users                         | UNIQUE (external_identifier)
 directus_users_email_unique                                    | directus_users                         | UNIQUE (email)
 directus_users_role_foreign                                    | directus_users                         | FOREIGN KEY (role) REFERENCES directus_roles(id) ON DELETE SET NULL
 directus_users_pkey                                            | directus_users                         | PRIMARY KEY (id)
 directus_versions_user_created_foreign                         | directus_versions                      | FOREIGN KEY (user_created) REFERENCES directus_users(id) ON DELETE SET NULL
 directus_versions_collection_foreign                           | directus_versions                      | FOREIGN KEY (collection) REFERENCES directus_collections(collection) ON DELETE CASCADE
 directus_versions_pkey                                         | directus_versions                      | PRIMARY KEY (id)
 directus_versions_user_updated_foreign                         | directus_versions                      | FOREIGN KEY (user_updated) REFERENCES directus_users(id)
 inbound_event_pkey                                             | inbound_event                          | PRIMARY KEY (id)
 inbound_event_provider_check                                   | inbound_event                          | CHECK ((provider = 'whatsapp'::text))
 inbound_event_status_check                                     | inbound_event                          | CHECK ((status = ANY (ARRAY['pending'::text, 'processing'::text, 'processed'::text, 'failed'::text])))
 message_tenant_id_foreign                                      | message                                | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 message_pkey                                                   | message                                | PRIMARY KEY (id)
 message_conversation_id_foreign                                | message                                | FOREIGN KEY (conversation_id) REFERENCES conversation(id)
 message_delivery_tenant_id_foreign                             | message_delivery                       | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 message_delivery_pkey                                          | message_delivery                       | PRIMARY KEY (id)
 message_delivery_message_id_unique                             | message_delivery                       | UNIQUE (message_id)
 message_delivery_message_id_foreign                            | message_delivery                       | FOREIGN KEY (message_id) REFERENCES message(id)
 message_delivery_channel_account_id_foreign                    | message_delivery                       | FOREIGN KEY (channel_account_id) REFERENCES channel_account(id)
 message_delivery_status_receipt_pkey                           | message_delivery_status_receipt        | PRIMARY KEY (id)
 note_author_user_id_foreign                                    | note                                   | FOREIGN KEY (author_user_id) REFERENCES "user"(id)
 note_pkey                                                      | note                                   | PRIMARY KEY (id)
 note_activity_ok_foreign                                       | note                                   | FOREIGN KEY ("activity_OK") REFERENCES tenant(id) ON DELETE SET NULL
 note_client_id_foreign                                         | note                                   | FOREIGN KEY (client_id) REFERENCES client(id)
 outbox_event_status_check                                      | outbox_event                           | CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'processing'::character varying, 'published'::character varying, 'failed'::character varying])::text[])))
 outbox_event_pkey                                              | outbox_event                           | PRIMARY KEY (id)
 permission_tenant_id_foreign                                   | permission                             | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 permission_pkey                                                | permission                             | PRIMARY KEY (id)
 pg_aggregate_fnoid_index                                       | pg_aggregate                           | PRIMARY KEY (aggfnoid)
 pg_am_oid_index                                                | pg_am                                  | PRIMARY KEY (oid)
 pg_am_name_index                                               | pg_am                                  | UNIQUE (amname)
 pg_amop_fam_strat_index                                        | pg_amop                                | UNIQUE (amopfamily, amoplefttype, amoprighttype, amopstrategy)
 pg_amop_oid_index                                              | pg_amop                                | PRIMARY KEY (oid)
 pg_amop_opr_fam_index                                          | pg_amop                                | UNIQUE (amopopr, amoppurpose, amopfamily)
 pg_amproc_oid_index                                            | pg_amproc                              | PRIMARY KEY (oid)
 pg_amproc_fam_proc_index                                       | pg_amproc                              | UNIQUE (amprocfamily, amproclefttype, amprocrighttype, amprocnum)
 pg_attrdef_oid_index                                           | pg_attrdef                             | PRIMARY KEY (oid)
 pg_attrdef_adrelid_adnum_index                                 | pg_attrdef                             | UNIQUE (adrelid, adnum)
 pg_attribute_relid_attnam_index                                | pg_attribute                           | UNIQUE (attrelid, attname)
 pg_attribute_relid_attnum_index                                | pg_attribute                           | PRIMARY KEY (attrelid, attnum)
 pg_authid_rolname_index                                        | pg_authid                              | UNIQUE (rolname)
 pg_authid_oid_index                                            | pg_authid                              | PRIMARY KEY (oid)
 pg_auth_members_oid_index                                      | pg_auth_members                        | PRIMARY KEY (oid)
 pg_auth_members_member_role_index                              | pg_auth_members                        | UNIQUE (member, roleid, grantor)
 pg_auth_members_role_member_index                              | pg_auth_members                        | UNIQUE (roleid, member, grantor)
 pg_cast_oid_index                                              | pg_cast                                | PRIMARY KEY (oid)
 pg_cast_source_target_index                                    | pg_cast                                | UNIQUE (castsource, casttarget)
 pg_class_oid_index                                             | pg_class                               | PRIMARY KEY (oid)
 pg_class_relname_nsp_index                                     | pg_class                               | UNIQUE (relname, relnamespace)
 pg_collation_name_enc_nsp_index                                | pg_collation                           | UNIQUE (collname, collencoding, collnamespace)
 pg_collation_oid_index                                         | pg_collation                           | PRIMARY KEY (oid)
 pg_constraint_oid_index                                        | pg_constraint                          | PRIMARY KEY (oid)
 pg_constraint_conrelid_contypid_conname_index                  | pg_constraint                          | UNIQUE (conrelid, contypid, conname)
 pg_conversion_oid_index                                        | pg_conversion                          | PRIMARY KEY (oid)
 pg_conversion_default_index                                    | pg_conversion                          | UNIQUE (connamespace, conforencoding, contoencoding, oid)
 pg_conversion_name_nsp_index                                   | pg_conversion                          | UNIQUE (conname, connamespace)
 pg_database_oid_index                                          | pg_database                            | PRIMARY KEY (oid)
 pg_database_datname_index                                      | pg_database                            | UNIQUE (datname)
 pg_db_role_setting_databaseid_rol_index                        | pg_db_role_setting                     | PRIMARY KEY (setdatabase, setrole)
 pg_default_acl_role_nsp_obj_index                              | pg_default_acl                         | UNIQUE (defaclrole, defaclnamespace, defaclobjtype)
 pg_default_acl_oid_index                                       | pg_default_acl                         | PRIMARY KEY (oid)
 pg_description_o_c_o_index                                     | pg_description                         | PRIMARY KEY (objoid, classoid, objsubid)
 pg_enum_oid_index                                              | pg_enum                                | PRIMARY KEY (oid)
 pg_enum_typid_sortorder_index                                  | pg_enum                                | UNIQUE (enumtypid, enumsortorder)
 pg_enum_typid_label_index                                      | pg_enum                                | UNIQUE (enumtypid, enumlabel)
 pg_event_trigger_evtname_index                                 | pg_event_trigger                       | UNIQUE (evtname)
 pg_event_trigger_oid_index                                     | pg_event_trigger                       | PRIMARY KEY (oid)
 pg_extension_name_index                                        | pg_extension                           | UNIQUE (extname)
 pg_extension_oid_index                                         | pg_extension                           | PRIMARY KEY (oid)
 pg_foreign_data_wrapper_oid_index                              | pg_foreign_data_wrapper                | PRIMARY KEY (oid)
 pg_foreign_data_wrapper_name_index                             | pg_foreign_data_wrapper                | UNIQUE (fdwname)
 pg_foreign_server_name_index                                   | pg_foreign_server                      | UNIQUE (srvname)
 pg_foreign_server_oid_index                                    | pg_foreign_server                      | PRIMARY KEY (oid)
 pg_foreign_table_relid_index                                   | pg_foreign_table                       | PRIMARY KEY (ftrelid)
 pg_index_indexrelid_index                                      | pg_index                               | PRIMARY KEY (indexrelid)
 pg_inherits_relid_seqno_index                                  | pg_inherits                            | PRIMARY KEY (inhrelid, inhseqno)
 pg_init_privs_o_c_o_index                                      | pg_init_privs                          | PRIMARY KEY (objoid, classoid, objsubid)
 pg_language_name_index                                         | pg_language                            | UNIQUE (lanname)
 pg_language_oid_index                                          | pg_language                            | PRIMARY KEY (oid)
 pg_largeobject_loid_pn_index                                   | pg_largeobject                         | PRIMARY KEY (loid, pageno)
 pg_largeobject_metadata_oid_index                              | pg_largeobject_metadata                | PRIMARY KEY (oid)
 pg_namespace_oid_index                                         | pg_namespace                           | PRIMARY KEY (oid)
 pg_namespace_nspname_index                                     | pg_namespace                           | UNIQUE (nspname)
 pg_opclass_am_name_nsp_index                                   | pg_opclass                             | UNIQUE (opcmethod, opcname, opcnamespace)
 pg_opclass_oid_index                                           | pg_opclass                             | PRIMARY KEY (oid)
 pg_operator_oid_index                                          | pg_operator                            | PRIMARY KEY (oid)
 pg_operator_oprname_l_r_n_index                                | pg_operator                            | UNIQUE (oprname, oprleft, oprright, oprnamespace)
 pg_opfamily_oid_index                                          | pg_opfamily                            | PRIMARY KEY (oid)
 pg_opfamily_am_name_nsp_index                                  | pg_opfamily                            | UNIQUE (opfmethod, opfname, opfnamespace)
 pg_parameter_acl_parname_index                                 | pg_parameter_acl                       | UNIQUE (parname)
 pg_parameter_acl_oid_index                                     | pg_parameter_acl                       | PRIMARY KEY (oid)
 pg_partitioned_table_partrelid_index                           | pg_partitioned_table                   | PRIMARY KEY (partrelid)
 pg_policy_oid_index                                            | pg_policy                              | PRIMARY KEY (oid)
 pg_policy_polrelid_polname_index                               | pg_policy                              | UNIQUE (polrelid, polname)
 pg_proc_oid_index                                              | pg_proc                                | PRIMARY KEY (oid)
 pg_proc_proname_args_nsp_index                                 | pg_proc                                | UNIQUE (proname, proargtypes, pronamespace)
 pg_publication_pubname_index                                   | pg_publication                         | UNIQUE (pubname)
 pg_publication_oid_index                                       | pg_publication                         | PRIMARY KEY (oid)
 pg_publication_namespace_oid_index                             | pg_publication_namespace               | PRIMARY KEY (oid)
 pg_publication_namespace_pnnspid_pnpubid_index                 | pg_publication_namespace               | UNIQUE (pnnspid, pnpubid)
 pg_publication_rel_prrelid_prpubid_index                       | pg_publication_rel                     | UNIQUE (prrelid, prpubid)
 pg_publication_rel_oid_index                                   | pg_publication_rel                     | PRIMARY KEY (oid)
 pg_range_rngtypid_index                                        | pg_range                               | PRIMARY KEY (rngtypid)
 pg_range_rngmultitypid_index                                   | pg_range                               | UNIQUE (rngmultitypid)
 pg_replication_origin_roiident_index                           | pg_replication_origin                  | PRIMARY KEY (roident)
 pg_replication_origin_roname_index                             | pg_replication_origin                  | UNIQUE (roname)
 pg_rewrite_oid_index                                           | pg_rewrite                             | PRIMARY KEY (oid)
 pg_rewrite_rel_rulename_index                                  | pg_rewrite                             | UNIQUE (ev_class, rulename)
 pg_seclabel_object_index                                       | pg_seclabel                            | PRIMARY KEY (objoid, classoid, objsubid, provider)
 pg_sequence_seqrelid_index                                     | pg_sequence                            | PRIMARY KEY (seqrelid)
 pg_shdescription_o_c_index                                     | pg_shdescription                       | PRIMARY KEY (objoid, classoid)
 pg_shseclabel_object_index                                     | pg_shseclabel                          | PRIMARY KEY (objoid, classoid, provider)
 pg_statistic_relid_att_inh_index                               | pg_statistic                           | PRIMARY KEY (starelid, staattnum, stainherit)
 pg_statistic_ext_oid_index                                     | pg_statistic_ext                       | PRIMARY KEY (oid)
 pg_statistic_ext_name_index                                    | pg_statistic_ext                       | UNIQUE (stxname, stxnamespace)
 pg_statistic_ext_data_stxoid_inh_index                         | pg_statistic_ext_data                  | PRIMARY KEY (stxoid, stxdinherit)
 pg_subscription_oid_index                                      | pg_subscription                        | PRIMARY KEY (oid)
 pg_subscription_subname_index                                  | pg_subscription                        | UNIQUE (subdbid, subname)
 pg_subscription_rel_srrelid_srsubid_index                      | pg_subscription_rel                    | PRIMARY KEY (srrelid, srsubid)
 pg_tablespace_oid_index                                        | pg_tablespace                          | PRIMARY KEY (oid)
 pg_tablespace_spcname_index                                    | pg_tablespace                          | UNIQUE (spcname)
 pg_transform_type_lang_index                                   | pg_transform                           | UNIQUE (trftype, trflang)
 pg_transform_oid_index                                         | pg_transform                           | PRIMARY KEY (oid)
 pg_trigger_oid_index                                           | pg_trigger                             | PRIMARY KEY (oid)
 pg_trigger_tgrelid_tgname_index                                | pg_trigger                             | UNIQUE (tgrelid, tgname)
 pg_ts_config_cfgname_index                                     | pg_ts_config                           | UNIQUE (cfgname, cfgnamespace)
 pg_ts_config_oid_index                                         | pg_ts_config                           | PRIMARY KEY (oid)
 pg_ts_config_map_index                                         | pg_ts_config_map                       | PRIMARY KEY (mapcfg, maptokentype, mapseqno)
 pg_ts_dict_dictname_index                                      | pg_ts_dict                             | UNIQUE (dictname, dictnamespace)
 pg_ts_dict_oid_index                                           | pg_ts_dict                             | PRIMARY KEY (oid)
 pg_ts_parser_oid_index                                         | pg_ts_parser                           | PRIMARY KEY (oid)
 pg_ts_parser_prsname_index                                     | pg_ts_parser                           | UNIQUE (prsname, prsnamespace)
 pg_ts_template_tmplname_index                                  | pg_ts_template                         | UNIQUE (tmplname, tmplnamespace)
 pg_ts_template_oid_index                                       | pg_ts_template                         | PRIMARY KEY (oid)
 pg_type_typname_nsp_index                                      | pg_type                                | UNIQUE (typname, typnamespace)
 pg_type_oid_index                                              | pg_type                                | PRIMARY KEY (oid)
 pg_user_mapping_user_server_index                              | pg_user_mapping                        | UNIQUE (umuser, umserver)
 pg_user_mapping_oid_index                                      | pg_user_mapping                        | PRIMARY KEY (oid)
 read_client_summary_card_pkey                                  | read_client_summary_card               | PRIMARY KEY (id)
 responsible_user_id_foreign                                    | responsible                            | FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE SET NULL
 responsible_tenant_id_foreign                                  | responsible                            | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 responsible_pkey                                               | responsible                            | PRIMARY KEY (id)
 role_pkey                                                      | role                                   | PRIMARY KEY (id)
 role_tenant_id_foreign                                         | role                                   | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 segment_code_unique                                            | segment                                | UNIQUE (code)
 segment_tenant_id_foreign                                      | segment                                | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 segment_pkey                                                   | segment                                | PRIMARY KEY (id)
 segment_tenant_id_unique                                       | segment                                | UNIQUE (tenant_id)
 segment_membership_segment_id_foreign                          | segment_membership                     | FOREIGN KEY (segment_id) REFERENCES segment(id)
 segment_membership_pkey                                        | segment_membership                     | PRIMARY KEY (id)
 segment_membership_tenant_id_foreign                           | segment_membership                     | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 segment_membership_tenant_id_unique                            | segment_membership                     | UNIQUE (tenant_id)
 segment_membership_segment_id_unique                           | segment_membership                     | UNIQUE (segment_id)
 segment_membership_client_id_unique                            | segment_membership                     | UNIQUE (client_id)
 segment_membership_client_id_foreign                           | segment_membership                     | FOREIGN KEY (client_id) REFERENCES client(id)
 tag_pkey                                                       | tag                                    | PRIMARY KEY (id)
 tag_tenant_id_foreign                                          | tag                                    | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 tag_code_unique                                                | tag                                    | UNIQUE (code)
 tag_tenant_id_unique                                           | tag                                    | UNIQUE (tenant_id)
 task_assigned_user_id_foreign                                  | task                                   | FOREIGN KEY (assigned_user_id) REFERENCES "user"(id) ON DELETE SET NULL
 task_pkey                                                      | task                                   | PRIMARY KEY (id)
 task_tenant_id_foreign                                         | task                                   | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 task_client_id_foreign                                         | task                                   | FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE SET NULL
 team_pkey                                                      | team                                   | PRIMARY KEY (id)
 team_tenant_id_foreign                                         | team                                   | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 team_member_tenant_id_foreign                                  | team_member                            | FOREIGN KEY (tenant_id) REFERENCES tenant(id) ON DELETE SET NULL
 team_member_user_id_foreign                                    | team_member                            | FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE SET NULL
 team_member_responsible_id_foreign                             | team_member                            | FOREIGN KEY (responsible_id) REFERENCES responsible(id) ON DELETE SET NULL
 team_member_pkey                                               | team_member                            | PRIMARY KEY (id)
 team_member_team_id_foreign                                    | team_member                            | FOREIGN KEY (team_id) REFERENCES team(id) ON DELETE SET NULL
 tenant_pkey                                                    | tenant                                 | PRIMARY KEY (id)
 tenant_channel_health_pkey                                     | tenant_channel_health                  | PRIMARY KEY (id)
 tenant_channel_health_tenant_id_channel_account_id_channel_key | tenant_channel_health                  | UNIQUE (tenant_id, channel_account_id, channel)
 tenant_settings_pkey                                           | tenant_settings                        | PRIMARY KEY (id)
 tenant_settings_tenant_id_unique                               | tenant_settings                        | UNIQUE (tenant_id)
 tenant_settings_tenant_id_foreign                              | tenant_settings                        | FOREIGN KEY (tenant_id) REFERENCES tenant(id)
 user_tenant_id_foreign                                         | "user"                                 | FOREIGN KEY (tenant_id) REFERENCES tenant(id)
 user_pkey                                                      | "user"                                 | PRIMARY KEY (id)
 user_role_user_id_foreign                                      | user_role                              | FOREIGN KEY (user_id) REFERENCES "user"(id)
 user_role_tenant_id_foreign                                    | user_role                              | FOREIGN KEY (tenant_id) REFERENCES tenant(id)
 user_role_pkey                                                 | user_role                              | PRIMARY KEY (id)
 user_role_tenant_id_unique                                     | user_role                              | UNIQUE (tenant_id)
 user_role_role_id_foreign                                      | user_role                              | FOREIGN KEY (role_id) REFERENCES role(id)
(292 rows)


## DATABASE FOREIGN KEYS

         source_table         |      source_column       |         target_table         | target_column 
------------------------------+--------------------------+------------------------------+---------------
 activity                     | tenant_id                | tenant                       | id
 activity                     | client_id                | client                       | id
 attachment                   | message_id               | message                      | id
 attachment                   | file_id                  | directus_files               | id
 attachment                   | note_id                  | note                         | id
 attachment                   | tenant_id                | tenant                       | id
 channel_account              | tenant_id                | tenant                       | id
 client                       | primary_responsible_id   | responsible                  | id
 client                       | tenant_id                | tenant                       | id
 client_profile               | client_id                | client                       | id
 client_profile               | tenant_id                | tenant                       | id
 client_tag                   | client_id                | client                       | id
 client_tag                   | tag_id                   | tag                          | id
 client_tag                   | tenant_id                | tenant                       | id
 conversation                 | client_id                | client                       | id
 conversation                 | tenant_id                | tenant                       | id
 conversation                 | channel_account_id       | channel_account              | id
 directus_access              | role                     | directus_roles               | id
 directus_access              | policy                   | directus_policies            | id
 directus_access              | user                     | directus_users               | id
 directus_collections         | group                    | directus_collections         | collection
 directus_comments            | user_updated             | directus_users               | id
 directus_comments            | user_created             | directus_users               | id
 directus_dashboards          | user_created             | directus_users               | id
 directus_deployment_projects | deployment               | directus_deployments         | id
 directus_deployment_projects | user_created             | directus_users               | id
 directus_deployment_runs     | project                  | directus_deployment_projects | id
 directus_deployment_runs     | user_created             | directus_users               | id
 directus_deployments         | user_created             | directus_users               | id
 directus_files               | folder                   | directus_folders             | id
 directus_files               | uploaded_by              | directus_users               | id
 directus_files               | modified_by              | directus_users               | id
 directus_flows               | user_created             | directus_users               | id
 directus_folders             | parent                   | directus_folders             | id
 directus_notifications       | recipient                | directus_users               | id
 directus_notifications       | sender                   | directus_users               | id
 directus_operations          | resolve                  | directus_operations          | id
 directus_operations          | reject                   | directus_operations          | id
 directus_operations          | flow                     | directus_flows               | id
 directus_operations          | user_created             | directus_users               | id
 directus_panels              | user_created             | directus_users               | id
 directus_panels              | dashboard                | directus_dashboards          | id
 directus_permissions         | policy                   | directus_policies            | id
 directus_presets             | role                     | directus_roles               | id
 directus_presets             | user                     | directus_users               | id
 directus_revisions           | version                  | directus_versions            | id
 directus_revisions           | activity                 | directus_activity            | id
 directus_revisions           | parent                   | directus_revisions           | id
 directus_roles               | parent                   | directus_roles               | id
 directus_sessions            | user                     | directus_users               | id
 directus_sessions            | share                    | directus_shares              | id
 directus_settings            | public_foreground        | directus_files               | id
 directus_settings            | project_logo             | directus_files               | id
 directus_settings            | public_favicon           | directus_files               | id
 directus_settings            | storage_default_folder   | directus_folders             | id
 directus_settings            | public_registration_role | directus_roles               | id
 directus_settings            | public_background        | directus_files               | id
 directus_shares              | role                     | directus_roles               | id
 directus_shares              | collection               | directus_collections         | collection
 directus_shares              | user_created             | directus_users               | id
 directus_users               | role                     | directus_roles               | id
 directus_versions            | user_updated             | directus_users               | id
 directus_versions            | collection               | directus_collections         | collection
 directus_versions            | user_created             | directus_users               | id
 message                      | tenant_id                | tenant                       | id
 message                      | conversation_id          | conversation                 | id
 message_delivery             | message_id               | message                      | id
 message_delivery             | channel_account_id       | channel_account              | id
 message_delivery             | tenant_id                | tenant                       | id
 note                         | activity_OK              | tenant                       | id
 note                         | client_id                | client                       | id
 note                         | author_user_id           | user                         | id
 permission                   | tenant_id                | tenant                       | id
 responsible                  | tenant_id                | tenant                       | id
 responsible                  | user_id                  | user                         | id
 role                         | tenant_id                | tenant                       | id
 segment                      | tenant_id                | tenant                       | id
 segment_membership           | segment_id               | segment                      | id
 segment_membership           | tenant_id                | tenant                       | id
 segment_membership           | client_id                | client                       | id
 tag                          | tenant_id                | tenant                       | id
 task                         | tenant_id                | tenant                       | id
 task                         | assigned_user_id         | user                         | id
 task                         | client_id                | client                       | id
 team                         | tenant_id                | tenant                       | id
 team_member                  | tenant_id                | tenant                       | id
 team_member                  | responsible_id           | responsible                  | id
 team_member                  | user_id                  | user                         | id
 team_member                  | team_id                  | team                         | id
 tenant_settings              | tenant_id                | tenant                       | id
 user                         | tenant_id                | tenant                       | id
 user_role                    | user_id                  | user                         | id
 user_role                    | tenant_id                | tenant                       | id
 user_role                    | role_id                  | role                         | id
(94 rows)


----------------------------------------

## DATABASE INDEXES


---

## DATABASE CONSTRAINTS

                    conname                     |          table           |                                        pg_get_constraintdef                                        
------------------------------------------------+--------------------------+----------------------------------------------------------------------------------------------------
 yes_or_no_check                                | -                        | CHECK (((VALUE)::text = ANY ((ARRAY['YES'::character varying, 'NO'::character varying])::text[])))
 cardinal_number_domain_check                   | -                        | CHECK ((VALUE >= 0))
 pg_aggregate_fnoid_index                       | pg_aggregate             | PRIMARY KEY (aggfnoid)
 pg_am_name_index                               | pg_am                    | UNIQUE (amname)
 pg_am_oid_index                                | pg_am                    | PRIMARY KEY (oid)
 pg_amop_fam_strat_index                        | pg_amop                  | UNIQUE (amopfamily, amoplefttype, amoprighttype, amopstrategy)
 pg_amop_oid_index                              | pg_amop                  | PRIMARY KEY (oid)
 pg_amop_opr_fam_index                          | pg_amop                  | UNIQUE (amopopr, amoppurpose, amopfamily)
 pg_amproc_fam_proc_index                       | pg_amproc                | UNIQUE (amprocfamily, amproclefttype, amprocrighttype, amprocnum)
 pg_amproc_oid_index                            | pg_amproc                | PRIMARY KEY (oid)
 pg_attrdef_adrelid_adnum_index                 | pg_attrdef               | UNIQUE (adrelid, adnum)
 pg_attrdef_oid_index                           | pg_attrdef               | PRIMARY KEY (oid)
 pg_attribute_relid_attnum_index                | pg_attribute             | PRIMARY KEY (attrelid, attnum)
 pg_attribute_relid_attnam_index                | pg_attribute             | UNIQUE (attrelid, attname)
 pg_authid_rolname_index                        | pg_authid                | UNIQUE (rolname)
 pg_authid_oid_index                            | pg_authid                | PRIMARY KEY (oid)
 pg_auth_members_member_role_index              | pg_auth_members          | UNIQUE (member, roleid, grantor)
 pg_auth_members_role_member_index              | pg_auth_members          | UNIQUE (roleid, member, grantor)
 pg_auth_members_oid_index                      | pg_auth_members          | PRIMARY KEY (oid)
 pg_cast_oid_index                              | pg_cast                  | PRIMARY KEY (oid)
 pg_cast_source_target_index                    | pg_cast                  | UNIQUE (castsource, casttarget)
 pg_class_oid_index                             | pg_class                 | PRIMARY KEY (oid)
 pg_class_relname_nsp_index                     | pg_class                 | UNIQUE (relname, relnamespace)
 pg_collation_oid_index                         | pg_collation             | PRIMARY KEY (oid)
 pg_collation_name_enc_nsp_index                | pg_collation             | UNIQUE (collname, collencoding, collnamespace)
 pg_constraint_conrelid_contypid_conname_index  | pg_constraint            | UNIQUE (conrelid, contypid, conname)
 pg_constraint_oid_index                        | pg_constraint            | PRIMARY KEY (oid)
 pg_conversion_oid_index                        | pg_conversion            | PRIMARY KEY (oid)
 pg_conversion_default_index                    | pg_conversion            | UNIQUE (connamespace, conforencoding, contoencoding, oid)
 pg_conversion_name_nsp_index                   | pg_conversion            | UNIQUE (conname, connamespace)
 pg_database_oid_index                          | pg_database              | PRIMARY KEY (oid)
 pg_database_datname_index                      | pg_database              | UNIQUE (datname)
 pg_db_role_setting_databaseid_rol_index        | pg_db_role_setting       | PRIMARY KEY (setdatabase, setrole)
 pg_default_acl_role_nsp_obj_index              | pg_default_acl           | UNIQUE (defaclrole, defaclnamespace, defaclobjtype)
 pg_default_acl_oid_index                       | pg_default_acl           | PRIMARY KEY (oid)
 pg_description_o_c_o_index                     | pg_description           | PRIMARY KEY (objoid, classoid, objsubid)
 pg_enum_oid_index                              | pg_enum                  | PRIMARY KEY (oid)
 pg_enum_typid_sortorder_index                  | pg_enum                  | UNIQUE (enumtypid, enumsortorder)
 pg_enum_typid_label_index                      | pg_enum                  | UNIQUE (enumtypid, enumlabel)
 pg_event_trigger_evtname_index                 | pg_event_trigger         | UNIQUE (evtname)
 pg_event_trigger_oid_index                     | pg_event_trigger         | PRIMARY KEY (oid)
 pg_extension_oid_index                         | pg_extension             | PRIMARY KEY (oid)
 pg_extension_name_index                        | pg_extension             | UNIQUE (extname)
 pg_foreign_data_wrapper_name_index             | pg_foreign_data_wrapper  | UNIQUE (fdwname)
 pg_foreign_data_wrapper_oid_index              | pg_foreign_data_wrapper  | PRIMARY KEY (oid)
 pg_foreign_server_oid_index                    | pg_foreign_server        | PRIMARY KEY (oid)
 pg_foreign_server_name_index                   | pg_foreign_server        | UNIQUE (srvname)
 pg_foreign_table_relid_index                   | pg_foreign_table         | PRIMARY KEY (ftrelid)
 pg_index_indexrelid_index                      | pg_index                 | PRIMARY KEY (indexrelid)
 pg_inherits_relid_seqno_index                  | pg_inherits              | PRIMARY KEY (inhrelid, inhseqno)
 pg_init_privs_o_c_o_index                      | pg_init_privs            | PRIMARY KEY (objoid, classoid, objsubid)
 pg_language_name_index                         | pg_language              | UNIQUE (lanname)
 pg_language_oid_index                          | pg_language              | PRIMARY KEY (oid)
 pg_largeobject_loid_pn_index                   | pg_largeobject           | PRIMARY KEY (loid, pageno)
 pg_largeobject_metadata_oid_index              | pg_largeobject_metadata  | PRIMARY KEY (oid)
 pg_namespace_oid_index                         | pg_namespace             | PRIMARY KEY (oid)
 pg_namespace_nspname_index                     | pg_namespace             | UNIQUE (nspname)
 pg_opclass_oid_index                           | pg_opclass               | PRIMARY KEY (oid)
 pg_opclass_am_name_nsp_index                   | pg_opclass               | UNIQUE (opcmethod, opcname, opcnamespace)
 pg_operator_oprname_l_r_n_index                | pg_operator              | UNIQUE (oprname, oprleft, oprright, oprnamespace)
 pg_operator_oid_index                          | pg_operator              | PRIMARY KEY (oid)
 pg_opfamily_am_name_nsp_index                  | pg_opfamily              | UNIQUE (opfmethod, opfname, opfnamespace)
 pg_opfamily_oid_index                          | pg_opfamily              | PRIMARY KEY (oid)
 pg_parameter_acl_oid_index                     | pg_parameter_acl         | PRIMARY KEY (oid)
 pg_parameter_acl_parname_index                 | pg_parameter_acl         | UNIQUE (parname)
 pg_partitioned_table_partrelid_index           | pg_partitioned_table     | PRIMARY KEY (partrelid)
 pg_policy_polrelid_polname_index               | pg_policy                | UNIQUE (polrelid, polname)
 pg_policy_oid_index                            | pg_policy                | PRIMARY KEY (oid)
 pg_proc_proname_args_nsp_index                 | pg_proc                  | UNIQUE (proname, proargtypes, pronamespace)
 pg_proc_oid_index                              | pg_proc                  | PRIMARY KEY (oid)
 pg_publication_pubname_index                   | pg_publication           | UNIQUE (pubname)
 pg_publication_oid_index                       | pg_publication           | PRIMARY KEY (oid)
 pg_publication_namespace_pnnspid_pnpubid_index | pg_publication_namespace | UNIQUE (pnnspid, pnpubid)
 pg_publication_namespace_oid_index             | pg_publication_namespace | PRIMARY KEY (oid)
 pg_publication_rel_oid_index                   | pg_publication_rel       | PRIMARY KEY (oid)
 pg_publication_rel_prrelid_prpubid_index       | pg_publication_rel       | UNIQUE (prrelid, prpubid)
 pg_range_rngmultitypid_index                   | pg_range                 | UNIQUE (rngmultitypid)
 pg_range_rngtypid_index                        | pg_range                 | PRIMARY KEY (rngtypid)
 pg_replication_origin_roname_index             | pg_replication_origin    | UNIQUE (roname)
 pg_replication_origin_roiident_index           | pg_replication_origin    | PRIMARY KEY (roident)
 pg_rewrite_oid_index                           | pg_rewrite               | PRIMARY KEY (oid)
 pg_rewrite_rel_rulename_index                  | pg_rewrite               | UNIQUE (ev_class, rulename)
 pg_seclabel_object_index                       | pg_seclabel              | PRIMARY KEY (objoid, classoid, objsubid, provider)
 pg_sequence_seqrelid_index                     | pg_sequence              | PRIMARY KEY (seqrelid)
 pg_shdescription_o_c_index                     | pg_shdescription         | PRIMARY KEY (objoid, classoid)
 pg_shseclabel_object_index                     | pg_shseclabel            | PRIMARY KEY (objoid, classoid, provider)
 pg_statistic_relid_att_inh_index               | pg_statistic             | PRIMARY KEY (starelid, staattnum, stainherit)
 pg_statistic_ext_name_index                    | pg_statistic_ext         | UNIQUE (stxname, stxnamespace)
 pg_statistic_ext_oid_index                     | pg_statistic_ext         | PRIMARY KEY (oid)
 pg_statistic_ext_data_stxoid_inh_index         | pg_statistic_ext_data    | PRIMARY KEY (stxoid, stxdinherit)
 pg_subscription_subname_index                  | pg_subscription          | UNIQUE (subdbid, subname)
 pg_subscription_oid_index                      | pg_subscription          | PRIMARY KEY (oid)
 pg_subscription_rel_srrelid_srsubid_index      | pg_subscription_rel      | PRIMARY KEY (srrelid, srsubid)
 pg_tablespace_oid_index                        | pg_tablespace            | PRIMARY KEY (oid)
 pg_tablespace_spcname_index                    | pg_tablespace            | UNIQUE (spcname)
 pg_transform_type_lang_index                   | pg_transform             | UNIQUE (trftype, trflang)
 pg_transform_oid_index                         | pg_transform             | PRIMARY KEY (oid)
 pg_trigger_tgrelid_tgname_index                | pg_trigger               | UNIQUE (tgrelid, tgname)
 pg_trigger_oid_index                           | pg_trigger               | PRIMARY KEY (oid)
 pg_ts_config_cfgname_index                     | pg_ts_config             | UNIQUE (cfgname, cfgnamespace)
 pg_ts_config_oid_index                         | pg_ts_config             | PRIMARY KEY (oid)
 pg_ts_config_map_index                         | pg_ts_config_map         | PRIMARY KEY (mapcfg, maptokentype, mapseqno)
 pg_ts_dict_oid_index                           | pg_ts_dict               | PRIMARY KEY (oid)
 pg_ts_dict_dictname_index                      | pg_ts_dict               | UNIQUE (dictname, dictnamespace)
 pg_ts_parser_oid_index                         | pg_ts_parser             | PRIMARY KEY (oid)
 pg_ts_parser_prsname_index                     | pg_ts_parser             | UNIQUE (prsname, prsnamespace)
 pg_ts_template_oid_index                       | pg_ts_template           | PRIMARY KEY (oid)
 pg_ts_template_tmplname_index                  | pg_ts_template           | UNIQUE (tmplname, tmplnamespace)
 pg_type_oid_index                              | pg_type                  | PRIMARY KEY (oid)
 pg_type_typname_nsp_index                      | pg_type                  | UNIQUE (typname, typnamespace)
 pg_user_mapping_oid_index                      | pg_user_mapping          | PRIMARY KEY (oid)
 pg_user_mapping_user_server_index              | pg_user_mapping          | UNIQUE (umuser, umserver)
(112 rows)


---

## SQL WORKFLOW (CORE PLATFORM)


The CORE platform does NOT interact with PostgreSQL directly.
All SQL operations are executed from the host using Docker.

Database container:

core_pg

Main database:

postgres

All commands must be executed through docker exec.

----------------------------------------
CONNECT TO DATABASE
----------------------------------------

docker exec -it core_pg psql -U core_user -d core


----------------------------------------
LIST TABLES
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "\dt"


----------------------------------------
DESCRIBE TABLE
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "\d table_name"


----------------------------------------
RUN QUERY
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "SELECT * FROM message LIMIT 10;"


----------------------------------------
RUN SQL FILE
----------------------------------------

docker exec -i core_pg psql -U core_user -d core < file.sql


----------------------------------------
EXPORT QUERY
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "COPY (SELECT * FROM message) TO STDOUT WITH CSV HEADER" > output.csv


----------------------------------------
IMPORTANT RULE

Never connect directly to PostgreSQL from the host system.
Always use the container interface.


---

## CADDY RUNTIME (REVERSE PROXY)


The CORE platform uses Caddy as the reverse proxy.

Caddy is NOT deployed as a Docker container.
It runs as a binary on the host system.

----------------------------------------
LOCATION
----------------------------------------

Caddy binary:

~/core/caddy/caddy

Configuration:

~/core/caddy/Caddyfile


----------------------------------------
START CADDY
----------------------------------------

cd ~/core/caddy

./caddy run --config Caddyfile


----------------------------------------
RELOAD CONFIG
----------------------------------------

./caddy reload --config Caddyfile


----------------------------------------
STOP CADDY
----------------------------------------

pkill caddy


----------------------------------------
CHECK RUNNING PROCESS
----------------------------------------

ps aux | grep caddy


----------------------------------------
ROLE IN THE PLATFORM
----------------------------------------

Caddy handles:

• HTTPS termination
• domain routing
• routing to wrapper services
• routing to frontend

Typical routing example:

domain.com → frontend-preview
api.domain.com → core-wrapper

----------------------------------------
IMPORTANT RULE

Caddy must always be running before exposing the platform.


---

## CORE WORKERS OVERVIEW


The CORE platform uses background workers to process asynchronous operations.

Workers run as independent Node services inside Docker containers.

They are responsible for message processing, provider communication, and event ingestion.

----------------------------------------
MAIN WORKERS
----------------------------------------

1) PROVIDER WORKER

Container:

core_provider_worker

Role:

• polls pending messages from message_delivery
• claims messages
• sends them to the external provider
• handles retries
• updates delivery status

Core tables involved:

message_delivery
tenant_channel_health


----------------------------------------

2) INBOUND WORKER

Container:

core_inbound_worker

Role:

• processes inbound provider events
• receives webhook payloads
• writes inbound_event records
• triggers message state updates

Core tables involved:

inbound_event
message
conversation


----------------------------------------

3) OUTBOX WORKER

Container:

core_outbox_worker

Role:

• processes domain events
• dispatches integration events
• maintains eventual consistency

Core tables involved:

outbox_event


----------------------------------------
WORKER ARCHITECTURE PRINCIPLE
----------------------------------------

Workers implement asynchronous processing to keep the API stateless.

Wrapper services only enqueue work.

Workers execute the heavy operations.


----------------------------------------
IMPORTANT RULE

Never execute provider calls directly from the wrapper.

All external communication must pass through workers.


---

## CORE KEY FILES OVERVIEW


This section describes the most important files in the CORE platform.

These files define the runtime behaviour of the system.

----------------------------------------
WRAPPER SERVICE
----------------------------------------

Location:

services/core-wrapper/

Main file:

services/core-wrapper/src/server.js

Role:

• exposes the public API
• implements OpenAPI contract
• validates requests
• writes commands to the database
• never performs heavy operations

The wrapper is stateless.

All asynchronous operations are delegated to workers.


----------------------------------------
PROVIDER WORKER
----------------------------------------

Location:

services/core-provider-worker/

Role:

• polls pending deliveries
• claims messages
• calls external providers
• manages retries
• updates delivery state


----------------------------------------
INBOUND EVENT PROCESSOR
----------------------------------------

SQL Procedure:

process_inbound_event_whatsapp.sql

Role:

• processes inbound webhook payloads
• resolves conversations
• updates message state
• ensures idempotent processing


----------------------------------------
PROJECT RUNTIME MAP
----------------------------------------

File:

project-runtime-map.md

Role:

• describes the architecture
• documents service relationships
• explains runtime behaviour


----------------------------------------
CORE SQL DEBUG FILES
----------------------------------------

Examples:

debug_schema.sql
debug_case.sql

Role:

• debugging tools for database analysis


----------------------------------------
IMPORTANT PRINCIPLE

The CORE platform follows a strict separation:

Wrapper → command layer
Workers → execution layer
Database → source of truth


---

## DOMAIN EVENTS MAP


The CORE platform follows an event-driven architecture.

Commands are written by the wrapper into the database.
Workers process those commands and generate domain events.

----------------------------------------
EVENT FLOW
----------------------------------------

Client Request
      ↓
Wrapper API
      ↓
Database Command
      ↓
Worker Claim
      ↓
External Provider
      ↓
Inbound Event
      ↓
State Update

----------------------------------------
MAIN DOMAIN EVENTS
----------------------------------------

message.created

Triggered when a new message is written by the wrapper.


message.delivery.claimed

Triggered when the provider worker claims a pending message.


message.delivery.sent

Triggered when the message is successfully sent to the provider.


message.delivery.failed

Triggered when sending fails.


message.status.updated

Triggered when inbound events update the message status.


----------------------------------------
OUTBOX EVENTS

The system may generate integration events through the outbox table.

Example:

message.sent
conversation.updated

----------------------------------------
ARCHITECTURAL PRINCIPLE

Commands are synchronous.
Events are asynchronous.

Workers process the event lifecycle.


---

## CORE API SURFACE


The CORE platform exposes its public API through the wrapper service.

Wrapper location:

services/core-wrapper

The wrapper follows a strict OpenAPI contract.

Architecture rule:

External clients NEVER interact directly with the database or workers.

All interactions go through the wrapper API.

----------------------------------------
API ROLE
----------------------------------------

The wrapper performs:

• request validation
• authentication
• authorization
• command persistence
• response formatting

Heavy processing is delegated to workers.


----------------------------------------
TYPICAL OPERATIONS
----------------------------------------

Create conversation

POST /conversations


Send message

POST /messages


Get conversation

GET /conversations/{id}


List messages

GET /messages


----------------------------------------
SECURITY PRINCIPLE

The wrapper enforces:

• tenant isolation
• role validation
• deny-by-default policies

----------------------------------------
IMPORTANT RULE

Workers and internal services must never expose public endpoints.

All public traffic must pass through the wrapper.


---

## CORE RUNTIME INSPECTOR

### Docker Containers Status

NAMES                  STATUS
core_provider_worker   Up About an hour
core_pg                Up 33 hours (healthy)
core_wrapper           Up 33 hours
core_inbound_worker    Up 33 hours
core_outbox_worker     Up 33 hours
core_directus_clean    Restarting (1) 24 seconds ago
core_caddy             Restarting (1) 37 seconds ago

----------------------------------------

### Expected Core Services

OK   core_pg running
OK   core_wrapper running
OK   core_provider_worker running
OK   core_inbound_worker running
OK   core_outbox_worker running

----------------------------------------

### Database Critical Tables Check

OK   table message present
OK   table conversation present
OK   table tenant present
OK   table client present
OK   table message_delivery present
OK   table channel_account present

----------------------------------------

## DATABASE DATA DICTIONARY

 table_name | column_name | data_type | is_nullable 
------------+-------------+-----------+-------------
(0 rows)


----------------------------------------

## CORE PLATFORM AUDIT

### Docker Resource Usage

NAME                   CPU %     MEM USAGE / LIMIT
core_provider_worker   0.00%     18.77MiB / 7.755GiB
core_pg                0.49%     68.96MiB / 7.755GiB
core_wrapper           0.00%     34.1MiB / 7.755GiB
core_inbound_worker    0.00%     19.34MiB / 7.755GiB
core_outbox_worker     0.09%     60.69MiB / 7.755GiB
core_directus_clean    0.00%     0B / 0B
core_caddy             0.00%     0B / 0B

----------------------------------------

### Largest Database Tables

 table | total_size 
-------+------------
(0 rows)


----------------------------------------

### Pending Message Queue


----------------------------------------

### Recent Failed Deliveries


----------------------------------------


----------------------------------------


## CONTEXT REGENERATION RULE

This document must be regenerated whenever:

• a project phase is completed
• database schema changes
• new tables are added
• indexes change
• runtime services change
• workers are added or modified
• infrastructure changes
• reverse proxy configuration changes
• API surface changes

Regeneration command:

bash ~/core/scripts/context/generate_context.sh

