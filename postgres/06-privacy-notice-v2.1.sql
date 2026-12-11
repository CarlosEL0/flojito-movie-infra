-- =====================================================================
-- Migración 06: Aviso de Privacidad v2.1
-- Completa la identidad, domicilio y correo de contacto del responsable
-- (LFPDPPP art. 15, fr. I). El resto del texto es idéntico a la v2.0.
--
-- La v2.0 no se edita porque ya tiene consentimientos registrados
-- (consent_logs es inmutable): cualquier cambio se publica como versión nueva.
-- Al activarse la v2.1, los usuarios la verán y aceptarán en su siguiente
-- inicio de sesión (art. 15, fr. VI).
-- =====================================================================

BEGIN;

UPDATE privacy_notices SET is_active = FALSE WHERE is_active = TRUE AND version_code <> 'v2.1';

INSERT INTO privacy_notices (version_code, title, summary_text, content_text, lsm_video_url, effective_date, is_active)
SELECT
    'v2.1',
    v.title,
    replace(replace(replace(v.summary_text,
        '[NOMBRE DEL RESPONSABLE]', 'Carlos Eduardo López Ochoa'),
        '[DOMICILIO COMPLETO DEL RESPONSABLE]', '6a. Oriente entre Av. Central y 1a. Sur, México'),
        '[CORREO DE CONTACTO DE PRIVACIDAD]', 'carloslopezochoa56@gmail.com'),
    replace(replace(replace(replace(v.content_text,
        'Versión 2.0 ·', 'Versión 2.1 ·'),
        '[NOMBRE COMPLETO O RAZÓN SOCIAL DEL RESPONSABLE]', 'Carlos Eduardo López Ochoa'),
        '[CALLE, NÚMERO, COLONIA, CÓDIGO POSTAL, MUNICIPIO O ALCALDÍA, ESTADO]', '6a. Oriente entre Av. Central y 1a. Sur'),
        '[CORREO DE CONTACTO DE PRIVACIDAD]', 'carloslopezochoa56@gmail.com'),
    v.lsm_video_url,
    DATE '2026-12-10',
    TRUE
FROM privacy_notices v
WHERE v.version_code = 'v2.0'
ON CONFLICT (version_code) DO NOTHING;

-- Si la v2.1 ya existía (re-ejecución), asegurar que sea la activa
UPDATE privacy_notices SET is_active = TRUE WHERE version_code = 'v2.1';

COMMIT;
