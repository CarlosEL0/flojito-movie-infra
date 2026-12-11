-- =====================================================================
-- Migración 05: Aviso de Privacidad v2.0 + inmutabilidad de consent_logs
-- Marco legal: Ley Federal de Protección de Datos Personales en Posesión
-- de los Particulares (LFPDPPP), DOF 20-03-2025, última reforma DOF 14-11-2025.
--
-- * La v1.0 NO se borra: se desactiva y se conserva como historial, porque
--   los consentimientos ya otorgados apuntan a ella.
-- * Al activarse la v2.0, cada usuario existente verá el nuevo aviso en su
--   siguiente inicio de sesión y deberá aceptarlo (art. 15, fr. VI).
--
-- ANTES DE PRODUCCIÓN: sustituir los datos marcados con [CORCHETES] en la
-- sección 1 (identidad, domicilio y correo de contacto del responsable).
-- =====================================================================

BEGIN;

-- ---------------------------------------------------------------------
-- 1. consent_logs es un registro de auditoría: no se modifica ni se borra
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION prevent_consent_log_changes()
RETURNS TRIGGER AS $fn$
BEGIN
    RAISE EXCEPTION 'consent_logs es un registro inmutable de auditoría: no se permite % ', TG_OP;
END;
$fn$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_consent_logs_immutable ON consent_logs;
CREATE TRIGGER trg_consent_logs_immutable
    BEFORE UPDATE OR DELETE ON consent_logs
    FOR EACH ROW EXECUTE FUNCTION prevent_consent_log_changes();

-- ---------------------------------------------------------------------
-- 2. Desactivar la versión anterior (sólo puede haber un aviso activo)
-- ---------------------------------------------------------------------
UPDATE privacy_notices SET is_active = FALSE WHERE is_active = TRUE AND version_code <> 'v2.0';

-- ---------------------------------------------------------------------
-- 3. Aviso de Privacidad v2.0
--    summary_text  = aviso SIMPLIFICADO (art. 16, fr. II: fracciones I a IV
--                    del art. 15 + dónde consultar el aviso integral)
--    content_text  = aviso INTEGRAL (art. 15, fracciones I a VI)
-- ---------------------------------------------------------------------
INSERT INTO privacy_notices (version_code, title, summary_text, content_text, lsm_video_url, effective_date, is_active)
VALUES (
'v2.0',
'Aviso de Privacidad - Flojito Movies',

-- ============================ SIMPLIFICADO ============================
$simp$¿Quién cuida tus datos?
[NOMBRE DEL RESPONSABLE], responsable de Flojito Movies, con domicilio en [DOMICILIO COMPLETO DEL RESPONSABLE].

¿Qué datos usamos?
Tu nombre, tu correo y tu contraseña (guardada cifrada). También guardamos la fecha, la hora, tu dirección IP y tu navegador cuando aceptas este aviso, como prueba de tu aceptación. No pedimos datos sensibles ni datos bancarios.

¿Para qué los usamos?
Sólo para crear tu cuenta, dejarte entrar al catálogo de películas, mantener tu cuenta segura y guardar la prueba de que aceptaste este aviso. Todas son necesarias para darte el servicio. No usamos tus datos para publicidad ni los vendemos.

¿Cómo puedes limitar el uso de tus datos?
No compartimos tus datos con nadie para otros fines. Puedes cambiar tu nombre o correo y eliminar tu cuenta en "Perfil", o escribirnos a [CORREO DE CONTACTO DE PRIVACIDAD].

Lee el aviso completo abajo o en la página /aviso-de-privacidad de este sitio.$simp$,

-- ============================== INTEGRAL ==============================
$full$AVISO DE PRIVACIDAD INTEGRAL — FLOJITO MOVIES
Versión 2.0 · Fecha de última actualización: 10 de diciembre de 2026

Este aviso se emite conforme a la Ley Federal de Protección de Datos Personales en Posesión de los Particulares (LFPDPPP), publicada en el Diario Oficial de la Federación el 20 de marzo de 2025.

1. IDENTIDAD Y DOMICILIO DEL RESPONSABLE
[NOMBRE COMPLETO O RAZÓN SOCIAL DEL RESPONSABLE] (en adelante, "el Responsable"), con domicilio en [CALLE, NÚMERO, COLONIA, CÓDIGO POSTAL, MUNICIPIO O ALCALDÍA, ESTADO], México, es responsable del tratamiento de los datos personales que recaba a través del sitio Flojito Movies.
Correo de contacto para temas de privacidad: [CORREO DE CONTACTO DE PRIVACIDAD].

2. DATOS PERSONALES QUE TRATAMOS
a) Datos que tú nos das al crear tu cuenta:
   - Nombre completo.
   - Correo electrónico.
   - Contraseña. Se guarda cifrada con un algoritmo de un solo sentido (bcrypt); nadie, ni siquiera el Responsable, puede leerla.
b) Datos que se generan al usar el servicio:
   - Fecha y hora de creación de la cuenta y del último inicio de sesión.
   - Al aceptar este aviso: versión aceptada, fecha y hora del servidor, dirección IP y datos del navegador (user agent).
   - Un token de sesión que se guarda en tu navegador (cookie técnica "token" y almacenamiento local) y vence a las 24 horas.
c) Datos que se quedan sólo en tu dispositivo:
   - Tu Watchlist (películas guardadas) se guarda en el almacenamiento local de tu navegador. No se envía a nuestros servidores.
   - Las búsquedas y filtros del catálogo se usan para consultar películas en ese momento y no se guardan en nuestra base de datos.
No tratamos datos personales sensibles ni datos financieros o patrimoniales.

3. FINALIDADES DEL TRATAMIENTO
Finalidades necesarias para darte el servicio (requieren tu consentimiento):
   a) Crear, identificar y administrar tu cuenta de usuario.
   b) Autenticarte cuando inicias sesión y mantener tu sesión activa.
   c) Darte acceso al catálogo de películas y a sus detalles.
   d) Proteger la seguridad de tu cuenta y del sitio.
   e) Conservar la evidencia de que conociste y aceptaste este aviso, y la versión que aceptaste.
   f) Atender tus solicitudes de derechos ARCO y de revocación del consentimiento.
Finalidades secundarias: NO existen. No usamos tus datos para publicidad, mercadotecnia, perfiles comerciales ni los vendemos.

4. OPCIONES Y MEDIOS PARA LIMITAR EL USO O DIVULGACIÓN DE TUS DATOS
   - No compartimos ni transferimos tus datos a terceros. Por lo tanto, no realizamos transferencias que requieran tu consentimiento.
   - Para mostrarte el catálogo, tu navegador descarga carteles e imágenes directamente de The Movie Database (TMDB, image.tmdb.org). Si reproduces un video, este se carga desde YouTube en modo de privacidad mejorada (youtube-nocookie.com). Estos servicios reciben de tu navegador datos técnicos, como tu dirección IP. El Responsable no les envía tu nombre, tu correo ni tu contraseña. Puedes evitarlo no abriendo los detalles o videos de las películas.
   - En "Perfil" puedes cambiar tu nombre y tu correo, y eliminar tu cuenta.
   - Al cerrar sesión se borra tu token de sesión. Puedes borrar tu Watchlist y los datos locales desde la configuración de tu navegador.
   - También puedes escribir a [CORREO DE CONTACTO DE PRIVACIDAD] para pedir que limitemos el uso de tus datos.

5. DERECHOS ARCO (ACCESO, RECTIFICACIÓN, CANCELACIÓN Y OPOSICIÓN)
Tienes derecho a conocer qué datos tenemos y cómo los usamos (Acceso), a corregirlos (Rectificación), a pedir que los eliminemos (Cancelación) y a oponerte a su uso (Oposición).
a) Medios dentro del sitio, sin trámite:
   - Acceso y Rectificación: en "Perfil" ves y corriges tu nombre y correo.
   - Cancelación: en "Perfil" > "Eliminar mi cuenta". Tus datos de identificación se borran y la cuenta queda desactivada.
b) Solicitud por escrito: envía un correo a [CORREO DE CONTACTO DE PRIVACIDAD] con:
   - Tu nombre y un medio para responderte.
   - Un documento que acredite tu identidad o, en su caso, la de tu representante.
   - La descripción clara de los datos y del derecho que quieres ejercer.
   - Cualquier documento que ayude a localizar tus datos. Si pides una rectificación, indica qué cambio quieres hacer.
c) Plazos: te responderemos en un máximo de 20 días contados desde que recibimos tu solicitud. Si procede, la haremos efectiva dentro de los 15 días siguientes a nuestra respuesta. Estos plazos sólo podrán ampliarse una vez por un periodo igual, cuando el caso lo justifique (art. 31 LFPDPPP).
d) Costo: ejercer tus derechos ARCO es gratuito (art. 34 LFPDPPP).
e) Si no estás conforme con nuestra respuesta o no la recibes, puedes iniciar un procedimiento de protección de derechos ante la Secretaría Anticorrupción y Buen Gobierno.

6. REVOCACIÓN DEL CONSENTIMIENTO
Puedes revocar tu consentimiento en cualquier momento, sin efectos retroactivos (art. 7 LFPDPPP):
   - En "Perfil" > "Eliminar mi cuenta", o
   - Por correo a [CORREO DE CONTACTO DE PRIVACIDAD], con los mismos requisitos del punto 5 b).
Como todas las finalidades son necesarias para el servicio, revocar tu consentimiento implica que ya no podrás usar tu cuenta.

7. CONSERVACIÓN DE LOS DATOS
Conservamos tus datos mientras tu cuenta esté activa. Si eliminas tu cuenta, borramos tu nombre, correo y contraseña y la cuenta se desactiva. El registro de que aceptaste este aviso (versión, fecha, hora, IP y navegador) queda bloqueado: sólo se conserva como prueba para determinar posibles responsabilidades y no se usa para ningún otro fin, hasta que venzan los plazos legales aplicables; después se cancela.

8. MEDIDAS DE SEGURIDAD
Aplicamos medidas administrativas, técnicas y físicas para proteger tus datos, entre ellas: contraseñas cifradas, sesiones con token que vence, acceso restringido a la base de datos y un registro de consentimientos que no puede modificarse ni borrarse. En producción, la información viaja cifrada mediante HTTPS.

9. CAMBIOS A ESTE AVISO DE PRIVACIDAD
Este aviso puede cambiar por nuevas leyes o por cambios en el servicio. Cuando cambie:
   - Publicaremos la nueva versión, con su número y fecha, en la página /aviso-de-privacidad de este sitio.
   - Al iniciar sesión verás la nueva versión dentro del sitio y tendrás que aceptarla para seguir usando tu cuenta. Si no la aceptas, puedes cerrar sesión o eliminar tu cuenta.
   - Las versiones anteriores y los consentimientos ya otorgados se conservan sin cambios.

10. ACCESIBILIDAD
Este aviso incluye un resumen en lenguaje claro. Si necesitas recibirlo en otro formato, escríbenos a [CORREO DE CONTACTO DE PRIVACIDAD].$full$,
NULL,          -- lsm_video_url: pendiente de grabar el video en Lengua de Señas Mexicana
DATE '2026-12-10',
TRUE
)
ON CONFLICT (version_code) DO UPDATE
SET title = EXCLUDED.title,
    summary_text = EXCLUDED.summary_text,
    content_text = EXCLUDED.content_text,
    effective_date = EXCLUDED.effective_date,
    is_active = TRUE
-- Si alguien ya aceptó la v2.0, su texto NO se toca: cualquier cambio debe
-- publicarse como una versión nueva (v2.1, v3.0...).
WHERE NOT EXISTS (SELECT 1 FROM consent_logs cl WHERE cl.notice_id = privacy_notices.notice_id);

COMMIT;
