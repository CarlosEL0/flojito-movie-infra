-- =====================================================================
-- Migración 07: Aviso de Privacidad v2.2
-- Completa el domicilio del responsable con código postal, municipio y
-- estado (LFPDPPP art. 15, fr. I). El resto del texto es idéntico a la v2.1.
-- Las versiones anteriores se conservan sin cambios como historial.
-- =====================================================================

BEGIN;

UPDATE privacy_notices SET is_active = FALSE WHERE is_active = TRUE AND version_code <> 'v2.2';

INSERT INTO privacy_notices (version_code, title, summary_text, content_text, lsm_video_url, effective_date, is_active)
SELECT
    'v2.2',
    v.title,
    replace(v.summary_text,
        '6a. Oriente entre Av. Central y 1a. Sur, México',
        '6a. Oriente entre Av. Central y 1a. Sur, C.P. 30470, Villaflores, Chiapas, México'),
    replace(replace(v.content_text,
        'Versión 2.1 ·', 'Versión 2.2 ·'),
        '6a. Oriente entre Av. Central y 1a. Sur, México',
        '6a. Oriente entre Av. Central y 1a. Sur, C.P. 30470, Villaflores, Chiapas, México'),
    v.lsm_video_url,
    DATE '2026-12-10',
    TRUE
FROM privacy_notices v
WHERE v.version_code = 'v2.1'
ON CONFLICT (version_code) DO NOTHING;

UPDATE privacy_notices SET is_active = TRUE WHERE version_code = 'v2.2';

COMMIT;
