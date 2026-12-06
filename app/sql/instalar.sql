\set ON_ERROR_STOP on
BEGIN;
SELECT pg_advisory_xact_lock(702026);
SET LOCAL search_path TO public;
SELECT to_regclass('public.instalacao_grupo07_e6') IS NULL AS instalar \gset
\if :instalar
    \ir 01_esquema.sql
    \ir 02_carga.sql
    \ir 05_visoes.sql
    \ir 06_triggers.sql
    \ir 07_indices.sql
    CREATE TABLE instalacao_grupo07_e6 (instalada_em timestamptz NOT NULL DEFAULT now());
    INSERT INTO instalacao_grupo07_e6 DEFAULT VALUES;
\endif
COMMIT;
