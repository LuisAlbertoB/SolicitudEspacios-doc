-- ============================================================
--  Schema generado desde el diagrama ER v2.1
--  Sistema de Solicitud de Espacios Públicos
-- ============================================================
SET FOREIGN_KEY_CHECKS = 0;
-- ------------------------------------------------------------
-- 1. USUARIOS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre_completo VARCHAR(150) NOT NULL,
    matricula VARCHAR(50) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    rol ENUM('admin', 'docente', 'alumno', 'staff') NOT NULL DEFAULT 'alumno',
    id_user_creator INT UNSIGNED NULL,
    estado TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario),
    CONSTRAINT fk_usuarios_creator FOREIGN KEY (id_user_creator) REFERENCES usuarios (id_usuario) ON DELETE
    SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 2. EDIFICIO
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS edificio (
    id_edificio INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre_clave VARCHAR(100) NOT NULL,
    estado TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_edificio)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 3. AULA
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS aula (
    id_aula INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre_clave VARCHAR(100) NOT NULL,
    id_edificio INT UNSIGNED NOT NULL,
    estado TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_aula),
    CONSTRAINT fk_aula_edificio FOREIGN KEY (id_edificio) REFERENCES edificio (id_edificio) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 4. MOBILIARIO
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mobiliario (
    id_mobiliario INT UNSIGNED NOT NULL AUTO_INCREMENT,
    categoria VARCHAR(100) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    modelo VARCHAR(150) NULL,
    num_de_serie VARCHAR(100) NULL UNIQUE,
    stock_disponible INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_mobiliario)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 5. PERIODOS (Ciclos Escolares / Semestres)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS periodos (
    id_periodo INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre_clave VARCHAR(100) NOT NULL,
    fecha_inicio DATETIME NOT NULL,
    fecha_final DATETIME NOT NULL,
    estado TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_periodo)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 6. ACTIVIDAD (Propósito de la solicitud)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS actividad (
    id_actividad INT UNSIGNED NOT NULL AUTO_INCREMENT,
    titulo_actividad VARCHAR(150) NOT NULL,
    subtitulo_actividad VARCHAR(150) NULL,
    descripcion TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_actividad)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 7. SOLICITUD
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS solicitud (
    id_solicitud INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_user_solicitante INT UNSIGNED NOT NULL,
    id_aula INT UNSIGNED NOT NULL,
    id_actividad INT UNSIGNED NULL,
    id_periodo INT UNSIGNED NOT NULL,
    tipo_solicitud ENUM('normal', 'especial') NOT NULL DEFAULT 'normal',
    fecha_inicio DATETIME NOT NULL,
    fecha_final DATETIME NOT NULL,
    motivo TEXT NULL,
    estado ENUM(
        'pendiente',
        'aprobada',
        'rechazada',
        'cancelada'
    ) NOT NULL DEFAULT 'pendiente',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_solicitud),
    CONSTRAINT fk_solicitud_usuario FOREIGN KEY (id_user_solicitante) REFERENCES usuarios (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_solicitud_aula FOREIGN KEY (id_aula) REFERENCES aula (id_aula) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_solicitud_actividad FOREIGN KEY (id_actividad) REFERENCES actividad (id_actividad) ON DELETE
    SET NULL ON UPDATE CASCADE,
        CONSTRAINT fk_solicitud_periodo FOREIGN KEY (id_periodo) REFERENCES periodos (id_periodo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 8. SOLICITUD_INMOBILIARIO
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS solicitud_inmobiliario (
    id_solicitud_inmobiliario INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_user_solicitante INT UNSIGNED NOT NULL,
    id_inmobiliario_solicitado INT UNSIGNED NOT NULL,
    id_periodo INT UNSIGNED NOT NULL,
    cantidad_solicitada INT UNSIGNED NOT NULL DEFAULT 1,
    estado ENUM(
        'pendiente',
        'aprobada',
        'rechazada',
        'cancelada'
    ) NOT NULL DEFAULT 'pendiente',
    fecha_inicio DATETIME NOT NULL,
    fecha_fin DATETIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_solicitud_inmobiliario),
    CONSTRAINT fk_solinmob_usuario FOREIGN KEY (id_user_solicitante) REFERENCES usuarios (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_solinmob_mobiliario FOREIGN KEY (id_inmobiliario_solicitado) REFERENCES mobiliario (id_mobiliario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_solinmob_periodo FOREIGN KEY (id_periodo) REFERENCES periodos (id_periodo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 9. SOLICITUD_HAS_SOLICITUD_INMOBILIARIO (Pivote N:M)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS solicitud_has_solicitud_inmobiliario (
    id_solicitud_has_solicitud_inmobiliario INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_solicitud INT UNSIGNED NOT NULL,
    id_solicitud_inmobiliario INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_solicitud_has_solicitud_inmobiliario),
    UNIQUE KEY uq_sol_solinmob (id_solicitud, id_solicitud_inmobiliario),
    CONSTRAINT fk_shsi_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitud (id_solicitud) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_shsi_solinmob FOREIGN KEY (id_solicitud_inmobiliario) REFERENCES solicitud_inmobiliario (id_solicitud_inmobiliario) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 10. AULA_HAS_MOBILIARIO_INFRAESTRUCTURA (Inventario Base)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS aula_has_mobiliario_infraestructura (
    id_aula_has_mobiliario_infraestructura INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_aula INT UNSIGNED NOT NULL,
    id_mobiliario INT UNSIGNED NOT NULL,
    cantidad_en_aula INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_aula_has_mobiliario_infraestructura),
    UNIQUE KEY uq_aula_mob (id_aula, id_mobiliario),
    CONSTRAINT fk_ahmi_aula FOREIGN KEY (id_aula) REFERENCES aula (id_aula) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ahmi_mobiliario FOREIGN KEY (id_mobiliario) REFERENCES mobiliario (id_mobiliario) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 11. REPORTES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reportes (
    id_reporte INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_user_reportante INT UNSIGNED NOT NULL,
    id_aula INT UNSIGNED NOT NULL,
    id_mobiliario_afectado INT UNSIGNED NULL,
    id_periodo INT UNSIGNED NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_reporte),
    CONSTRAINT fk_reporte_usuario FOREIGN KEY (id_user_reportante) REFERENCES usuarios (id_usuario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_reporte_aula FOREIGN KEY (id_aula) REFERENCES aula (id_aula) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_reporte_mobiliario FOREIGN KEY (id_mobiliario_afectado) REFERENCES mobiliario (id_mobiliario) ON DELETE
    SET NULL ON UPDATE CASCADE,
        CONSTRAINT fk_reporte_periodo FOREIGN KEY (id_periodo) REFERENCES periodos (id_periodo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
-- ------------------------------------------------------------
-- 12. BITACORA_MANTENIMIENTO
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bitacora_mantenimiento (
    id_bitacora_mantenimiento INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_mobiliario INT UNSIGNED NOT NULL,
    id_aula INT UNSIGNED NOT NULL,
    id_periodo INT UNSIGNED NOT NULL,
    fecha_inicio DATETIME NOT NULL,
    fecha_final DATETIME NULL,
    accion_realizada VARCHAR(200) NOT NULL,
    descripcion TEXT NULL,
    realizado_por VARCHAR(150) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_bitacora_mantenimiento),
    CONSTRAINT fk_bitacora_mobiliario FOREIGN KEY (id_mobiliario) REFERENCES mobiliario (id_mobiliario) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bitacora_aula FOREIGN KEY (id_aula) REFERENCES aula (id_aula) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bitacora_periodo FOREIGN KEY (id_periodo) REFERENCES periodos (id_periodo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;