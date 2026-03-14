-- infra/migrations/9_0__create_core_metrics_schema.sql

BEGIN;

-- 1) Namespace de métricas (no dominio)
CREATE SCHEMA IF NOT EXISTS core_metrics;

-- 2) Hardening: por defecto nadie “hereda” privilegios peligrosos en el schema
REVOKE ALL ON SCHEMA core_metrics FROM PUBLIC;

-- 3) Permiso mínimo de uso para runtime (ajustable)
-- Nota: el wrapper debería consumir read models vía usuario runtime (ej. core_wrapper_rw).
GRANT USAGE ON SCHEMA core_metrics TO core_wrapper_rw;

-- 4) No otorgamos CREATE al usuario runtime.
--    El owner queda siendo el usuario que ejecuta la migración (core_user en nuestro patrón).

COMMIT;
