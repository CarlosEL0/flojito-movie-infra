-- Migración: Autenticación y Aviso de Privacidad (WCAG AA)
-- Tablas para usuarios, avisos de privacidad versionados y logs de consentimiento

-- ============================================
-- TABLA: users (Usuarios del sistema)
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL, -- bcrypt hash
    full_name VARCHAR(255),
    role VARCHAR(50) DEFAULT 'user', -- 'user', 'admin'
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP WITH TIME ZONE
);

-- Índice para búsquedas por email
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

-- ============================================
-- TABLA: privacy_notices (Avisos de Privacidad versionados)
-- ============================================
CREATE TABLE IF NOT EXISTS privacy_notices (
    notice_id SERIAL PRIMARY KEY,
    version_code VARCHAR(20) UNIQUE NOT NULL, -- ej: 'v1.0', 'v1.1'
    title VARCHAR(255) NOT NULL,
    summary_text TEXT NOT NULL, -- Resumen en lenguaje claro (lectura fácil)
    content_text TEXT NOT NULL, -- Texto completo legal
    lsm_video_url VARCHAR(500), -- URL opcional a video en Lengua de Señas Mexicana
    effective_date DATE NOT NULL, -- Fecha de entrada en vigor
    is_active BOOLEAN DEFAULT FALSE, -- Solo uno puede estar activo
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_by INT REFERENCES users(user_id)
);

-- Solo un aviso activo a la vez
CREATE UNIQUE INDEX IF NOT EXISTS ux_privacy_notices_active 
    ON privacy_notices(is_active) WHERE is_active = TRUE;

-- ============================================
-- TABLA: consent_logs (Registro inmutable de consentimientos)
-- ============================================
CREATE TABLE IF NOT EXISTS consent_logs (
    consent_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    notice_id INT NOT NULL REFERENCES privacy_notices(notice_id) ON DELETE RESTRICT,
    accepted BOOLEAN NOT NULL DEFAULT FALSE,
    accepted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ip_address INET, -- Para auditoría
    user_agent TEXT, -- Para auditoría
    -- Un usuario solo puede aceptar una versión una vez
    UNIQUE(user_id, notice_id)
);

-- Índices para consultas frecuentes
CREATE INDEX IF NOT EXISTS idx_consent_logs_user ON consent_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_consent_logs_notice ON consent_logs(notice_id);
CREATE INDEX IF NOT EXISTS idx_consent_logs_accepted_at ON consent_logs(accepted_at);

-- ============================================
-- DATOS INICIALES: Usuario admin por defecto
-- Password: 'admin123' (hasheado con bcrypt, costo 10)
-- ============================================
INSERT INTO users (email, password_hash, full_name, role)
VALUES (
    'admin@flojito.local',
    '$2b$10$K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8K8', -- placeholder, se actualiza en seed
    'Administrador',
    'admin'
) ON CONFLICT (email) DO NOTHING;

-- ============================================
-- DATOS INICIALES: Aviso de Privacidad v1.0
-- ============================================
INSERT INTO privacy_notices (version_code, title, summary_text, content_text, lsm_video_url, effective_date, is_active)
VALUES (
    'v1.0',
    'Aviso de Privacidad Integral - Flojito Movies',
    'Resumen: Tus datos (email, nombre) se usan solo para darte acceso al catálogo de películas y enviar notificaciones. No los vendemos ni compartimos. Puedes pedir su eliminación en cualquier momento.',
    'AVISO DE PRIVACIDAD INTEGRAL\n\n'
    || 'IDENTIDAD Y DOMICILIO DEL RESPONSABLE\n'
    || 'Flojito Movies (en adelante "el Responsable"), con domicilio en la dirección proporcionada durante el registro, es responsable del tratamiento de sus datos personales.\n\n'
    || 'DATOS PERSONALES QUE SE RECABAN\n'
    || 'Recabamos los siguientes datos personales de forma directa cuando usted los proporciona voluntariamente:\n'
    || '- Correo electrónico\n'
    || '- Nombre completo\n'
    || '- Contraseña (hasheada, no visible para nosotros)\n\n'
    || 'FINALIDADES DEL TRATAMIENTO\n'
    || 'Sus datos personales serán utilizados para las siguientes finalidades primarias y necesarias:\n'
    || '1. Autenticación y autorización de acceso al catálogo de películas.\n'
    || '2. Envío de notificaciones relacionadas con su cuenta.\n'
    || '3. Cumplimiento de obligaciones legales.\n\n'
    || 'TRANSFERENCIAS\n'
    || 'No se realizan transferencias de datos personales a terceros, salvo obligación legal.\n\n'
    || 'DERECHOS ARCO\n'
    || 'Usted tiene derecho a Acceder, Rectificar, Cancelar u Oponerse (ARCO) al tratamiento de sus datos, así como a revocar su consentimiento. Para ejercer estos derechos, contacte al responsable.\n\n'
    || 'CAMBIOS AL AVISO DE PRIVACIDAD\n'
    || 'El presente aviso puede ser modificado. Las modificaciones se notificarán a través del portal.\n\n'
    || 'FECHA DE ÚLTIMA ACTUALIZACIÓN: 2025-01-10',
    NULL, -- lsm_video_url (opcional)
    CURRENT_DATE,
    TRUE
) ON CONFLICT (version_code) DO NOTHING;