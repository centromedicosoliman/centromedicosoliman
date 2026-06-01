-- ============================================================
--  Centro Médico del Este y Especialidades SRL
--  Base de datos: clinica_soliman
--  Motor: MySQL (XAMPP)
-- ============================================================

CREATE DATABASE IF NOT EXISTS clinica_soliman
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE clinica_soliman;

-- ── PACIENTES ─────────────────────────────────────────────
CREATE TABLE pacientes (
  id            INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  cedula        VARCHAR(20)      NOT NULL UNIQUE,
  nombre        VARCHAR(100)     NOT NULL,
  apellido      VARCHAR(100)     NOT NULL,
  fecha_nac     DATE             NULL,
  sexo          ENUM('M','F','O') NULL,
  telefono      VARCHAR(20)      NULL,
  email         VARCHAR(120)     NULL,
  direccion     TEXT             NULL,
  creado_en     TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_cedula (cedula)
) ENGINE=InnoDB;

-- ── MÉDICOS / DOCTORES ────────────────────────────────────
CREATE TABLE medicos (
  id            INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  nombre        VARCHAR(200)     NOT NULL,
  especialidad  VARCHAR(100)     NULL,
  activo        TINYINT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Datos de ejemplo
INSERT INTO medicos (nombre, especialidad) VALUES
  ('Dr. Juan Pérez',      'Medicina General'),
  ('Dra. Ana Ramírez',    'Hematología'),
  ('Dr. Carlos Santos',   'Bioquímica Clínica');

-- ── GRUPOS DE EXAMEN ──────────────────────────────────────
CREATE TABLE grupos_examen (
  id            INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  nombre        VARCHAR(150)     NOT NULL,
  descripcion   TEXT             NULL,
  activo        TINYINT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

INSERT INTO grupos_examen (nombre) VALUES
  ('Hemograma Completo'),
  ('Química Sanguínea'),
  ('Perfil Lipídico'),
  ('Urinálisis'),
  ('Perfil Tiroideo'),
  ('Serología'),
  ('Microbiología');

-- ── PRUEBAS / PARÁMETROS ──────────────────────────────────
CREATE TABLE pruebas (
  id              INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  grupo_id        INT UNSIGNED   NOT NULL,
  nombre          VARCHAR(150)   NOT NULL,
  unidad          VARCHAR(50)    NULL,
  rango_min_h     DECIMAL(10,3)  NULL COMMENT 'Referencia mínima hombres',
  rango_max_h     DECIMAL(10,3)  NULL COMMENT 'Referencia máxima hombres',
  rango_min_m     DECIMAL(10,3)  NULL COMMENT 'Referencia mínima mujeres',
  rango_max_m     DECIMAL(10,3)  NULL COMMENT 'Referencia máxima mujeres',
  rango_texto     VARCHAR(200)   NULL COMMENT 'Referencia en texto (cuando aplica)',
  orden           TINYINT        NOT NULL DEFAULT 0,
  activo          TINYINT(1)     NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  FOREIGN KEY (grupo_id) REFERENCES grupos_examen(id)
) ENGINE=InnoDB;

INSERT INTO pruebas (grupo_id, nombre, unidad, rango_min_h, rango_max_h, rango_min_m, rango_max_m, orden) VALUES
  -- Hemograma
  (1, 'Hemoglobina',   'g/dL',   13.5, 17.5, 12.0, 16.0, 1),
  (1, 'Hematocrito',   '%',      41,   53,   36,   46,   2),
  (1, 'Leucocitos',    '/µL',    4500, 11000,4500, 11000,3),
  (1, 'Neutrófilos',   '%',      50,   70,   50,   70,   4),
  (1, 'Linfocitos',    '%',      20,   40,   20,   40,   5),
  (1, 'Monocitos',     '%',      2,    10,   2,    10,   6),
  (1, 'Eosinófilos',   '%',      1,    6,    1,    6,    7),
  (1, 'Plaquetas',     '/µL',    150000,400000,150000,400000,8),
  -- Química
  (2, 'Glucosa',       'mg/dL',  70,   100,  70,   100,  1),
  (2, 'Creatinina',    'mg/dL',  0.7,  1.3,  0.5,  1.1,  2),
  (2, 'Urea',          'mg/dL',  15,   45,   15,   45,   3),
  (2, 'Ácido úrico',   'mg/dL',  3.4,  7.0,  2.4,  5.7,  4),
  -- Perfil Lipídico
  (3, 'Colesterol total','mg/dL',NULL, 200,  NULL, 200,  1),
  (3, 'Triglicéridos', 'mg/dL',  NULL, 150,  NULL, 150,  2),
  (3, 'HDL Colesterol','mg/dL',  40,   NULL, 50,   NULL, 3),
  (3, 'LDL Colesterol','mg/dL',  NULL, 130,  NULL, 130,  4);

-- ── MUESTRAS ──────────────────────────────────────────────
CREATE TABLE muestras (
  id              INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  codigo          VARCHAR(20)    NOT NULL UNIQUE COMMENT 'Ej: CSL-2024-0001',
  paciente_id     INT UNSIGNED   NOT NULL,
  medico_id       INT UNSIGNED   NULL,
  laboratorista   VARCHAR(100)   NULL,
  fecha_muestra   DATE           NOT NULL,
  fecha_resultado DATETIME       NULL,
  estado          ENUM('pendiente','en_proceso','completado','anulado') NOT NULL DEFAULT 'pendiente',
  observaciones   TEXT           NULL,
  creado_en       TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_codigo (codigo),
  FOREIGN KEY (paciente_id) REFERENCES pacientes(id),
  FOREIGN KEY (medico_id)   REFERENCES medicos(id)
) ENGINE=InnoDB;

-- ── RESULTADOS ────────────────────────────────────────────
CREATE TABLE resultados (
  id              INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  muestra_id      INT UNSIGNED   NOT NULL,
  prueba_id       INT UNSIGNED   NOT NULL,
  valor           VARCHAR(200)   NOT NULL,
  valor_numerico  DECIMAL(12,4)  NULL,
  flag            ENUM('normal','alto','bajo','critico','') NOT NULL DEFAULT 'normal',
  nota            TEXT           NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (muestra_id) REFERENCES muestras(id) ON DELETE CASCADE,
  FOREIGN KEY (prueba_id)  REFERENCES pruebas(id)
) ENGINE=InnoDB;

-- ── USUARIOS (panel admin) ────────────────────────────────
CREATE TABLE usuarios (
  id              INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  username        VARCHAR(60)    NOT NULL UNIQUE,
  password_hash   VARCHAR(255)   NOT NULL COMMENT 'password_hash() de PHP',
  nombre          VARCHAR(150)   NOT NULL,
  rol             ENUM('admin','laboratorio','recepcion') NOT NULL DEFAULT 'laboratorio',
  activo          TINYINT(1)     NOT NULL DEFAULT 1,
  ultimo_acceso   DATETIME       NULL,
  creado_en       TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Usuario admin por defecto: admin / clinica2024
-- Regenerar con: echo password_hash('clinica2024', PASSWORD_BCRYPT);
INSERT INTO usuarios (username, password_hash, nombre, rol) VALUES
  ('admin', '$2y$10$CAMBIA_ESTE_HASH_ANTES_DE_PRODUCCION', 'Administrador', 'admin');

-- ── DATOS DE EJEMPLO ──────────────────────────────────────
INSERT INTO pacientes (cedula, nombre, apellido, fecha_nac, sexo, telefono) VALUES
  ('001-0000001-0', 'María',   'González Pérez', '1982-03-15', 'F', '829-555-0001'),
  ('001-0000002-0', 'Carlos',  'Martínez López', '1978-07-22', 'M', '829-555-0002'),
  ('001-0000003-0', 'Ana',     'Reyes Sánchez',  '1995-11-08', 'F', '829-555-0003');

INSERT INTO muestras (codigo, paciente_id, medico_id, laboratorista, fecha_muestra, fecha_resultado, estado) VALUES
  ('CSL-2024-0847', 1, 2, 'Lic. Santos', '2024-05-28', '2024-05-28 14:30:00', 'completado'),
  ('CSL-2024-0848', 2, 1, 'Lic. Santos', '2024-05-28', '2024-05-28 15:00:00', 'completado'),
  ('CSL-2024-0849', 3, 3, 'Lic. Mejía',  '2024-05-29', NULL, 'en_proceso');

INSERT INTO resultados (muestra_id, prueba_id, valor, valor_numerico, flag) VALUES
  -- CSL-2024-0847 Hemograma
  (1, 1, '14.2', 14.2,    'normal'),
  (1, 2, '42.5', 42.5,    'normal'),
  (1, 3, '6800', 6800,    'normal'),
  (1, 4, '65',   65,      'normal'),
  (1, 5, '28',   28,      'normal'),
  (1, 8, '245000', 245000,'normal'),
  -- CSL-2024-0847 Química
  (1, 9,  '95',  95,  'normal'),
  (1, 10, '0.9', 0.9, 'normal'),
  (1, 11, '28',  28,  'normal'),
  -- CSL-2024-0847 Perfil Lipídico
  (1, 13, '215', 215, 'alto'),
  (1, 14, '142', 142, 'normal'),
  (1, 15, '52',  52,  'normal'),
  (1, 16, '134', 134, 'alto');

-- ── VISTA ÚTIL PARA CONSULTAR RESULTADOS ─────────────────
CREATE OR REPLACE VIEW v_resultados_completos AS
SELECT
  m.codigo,
  CONCAT(p.nombre, ' ', p.apellido) AS paciente,
  p.sexo,
  p.fecha_nac,
  m.fecha_muestra,
  m.laboratorista,
  CONCAT(me.nombre) AS medico,
  ge.nombre  AS grupo,
  pr.nombre  AS prueba,
  pr.unidad,
  r.valor,
  r.valor_numerico,
  r.flag,
  CASE p.sexo
    WHEN 'M' THEN CONCAT(pr.rango_min_h, ' – ', pr.rango_max_h)
    WHEN 'F' THEN CONCAT(pr.rango_min_m, ' – ', pr.rango_max_m)
    ELSE pr.rango_texto
  END AS referencia,
  m.estado
FROM resultados r
JOIN muestras       m  ON r.muestra_id = m.id
JOIN pacientes      p  ON m.paciente_id = p.id
LEFT JOIN medicos   me ON m.medico_id  = me.id
JOIN pruebas        pr ON r.prueba_id  = pr.id
JOIN grupos_examen  ge ON pr.grupo_id  = ge.id
ORDER BY m.codigo, ge.id, pr.orden;
