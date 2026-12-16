CREATE DATABASE IF NOT EXISTS produccion_mandarina CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE produccion_mandarina;
SET FOREIGN_KEY_CHECKS=0;
DROP VIEW IF EXISTS vw_resumen_cultivos;
DROP TABLE IF EXISTS cosechas;
DROP TABLE IF EXISTS labores_agricolas;
DROP TABLE IF EXISTS cultivos;
DROP TABLE IF EXISTS variedades;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS parcelas;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE usuarios (
 id_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre_completo VARCHAR(120) NOT NULL,
 usuario VARCHAR(60) NOT NULL UNIQUE,
 correo VARCHAR(150) UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 rol ENUM('Administrador','Supervisor','Operador') NOT NULL DEFAULT 'Operador',
 estado ENUM('Activo','Inactivo','Bloqueado') NOT NULL DEFAULT 'Activo',
 intentos_fallidos TINYINT UNSIGNED NOT NULL DEFAULT 0,
 ultimo_acceso DATETIME DEFAULT NULL,
 fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_usuarios_estado (estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO usuarios (nombre_completo, usuario, correo, password_hash, rol) VALUES
('Administrador General', 'admin', 'admin@mandarina.local',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrador');

CREATE TABLE parcelas (
 id_parcela INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(100) NOT NULL UNIQUE,
 ubicacion VARCHAR(180) NOT NULL,
 area_hectareas DECIMAL(10,2) NOT NULL,
 cantidad_arboles INT UNSIGNED NOT NULL DEFAULT 0,
 descripcion VARCHAR(255),
 estado ENUM('Activa','Inactiva') NOT NULL DEFAULT 'Activa',
 fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK (area_hectareas > 0)
) ENGINE=InnoDB;

CREATE TABLE variedades (
 id_variedad INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(100) NOT NULL UNIQUE,
 descripcion VARCHAR(255),
 temporada VARCHAR(100),
 estado ENUM('Activa','Inactiva') NOT NULL DEFAULT 'Activa',
 fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE cultivos (
 id_cultivo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_parcela INT UNSIGNED NOT NULL,
 id_variedad INT UNSIGNED NOT NULL,
 codigo_cultivo VARCHAR(30) NOT NULL UNIQUE,
 fecha_plantacion DATE NOT NULL,
 cantidad_arboles INT UNSIGNED NOT NULL,
 sistema_riego VARCHAR(80),
 estado ENUM('En desarrollo','En producción','En descanso','Finalizado') NOT NULL DEFAULT 'En desarrollo',
 observaciones VARCHAR(255),
 fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK (cantidad_arboles > 0),
 FOREIGN KEY (id_parcela) REFERENCES parcelas(id_parcela) ON UPDATE CASCADE ON DELETE RESTRICT,
 FOREIGN KEY (id_variedad) REFERENCES variedades(id_variedad) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE labores_agricolas (
 id_labor INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_cultivo INT UNSIGNED NOT NULL,
 tipo_labor ENUM('Riego','Poda','Fertilizacion','Fumigacion','Control de plagas','Mantenimiento','Otro') NOT NULL,
 fecha_labor DATE NOT NULL,
 descripcion VARCHAR(255) NOT NULL,
 responsable VARCHAR(120),
 costo DECIMAL(10,2) NOT NULL DEFAULT 0,
 productos_utilizados VARCHAR(180),
 observaciones VARCHAR(255),
 fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK (costo >= 0),
 FOREIGN KEY (id_cultivo) REFERENCES cultivos(id_cultivo) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE cosechas (
 id_cosecha INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_cultivo INT UNSIGNED NOT NULL,
 fecha_cosecha DATE NOT NULL,
 cantidad_kg DECIMAL(12,2) NOT NULL,
 calidad ENUM('Primera','Segunda','Tercera','Descarte') NOT NULL DEFAULT 'Primera',
 responsable VARCHAR(120),
 observaciones VARCHAR(255),
 fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK (cantidad_kg > 0),
 FOREIGN KEY (id_cultivo) REFERENCES cultivos(id_cultivo) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_cultivos_parcela ON cultivos(id_parcela);
CREATE INDEX idx_cultivos_variedad ON cultivos(id_variedad);
CREATE INDEX idx_labores_fecha ON labores_agricolas(fecha_labor);
CREATE INDEX idx_cosechas_fecha ON cosechas(fecha_cosecha);

CREATE OR REPLACE VIEW vw_resumen_cultivos AS
SELECT c.id_cultivo,c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad,
 c.fecha_plantacion,c.cantidad_arboles,c.estado,
 (SELECT COUNT(*) FROM labores_agricolas l WHERE l.id_cultivo=c.id_cultivo) AS total_labores,
 (SELECT COUNT(*) FROM cosechas co WHERE co.id_cultivo=c.id_cultivo) AS total_cosechas,
 (SELECT COALESCE(SUM(co.cantidad_kg),0) FROM cosechas co WHERE co.id_cultivo=c.id_cultivo) AS total_kg_cosechados
FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela
JOIN variedades v ON v.id_variedad=c.id_variedad;

INSERT INTO parcelas(nombre,ubicacion,area_hectareas,cantidad_arboles,descripcion) VALUES
('Parcela Norte','Sector agrícola Norte',2.50,600,'Parcela demostrativa'),
('Parcela Sur','Sector agrícola Sur',1.80,420,'Parcela de producción');
INSERT INTO variedades(nombre,descripcion,temporada) VALUES
('Satsuma','Mandarina de maduración temprana','Temprana'),
('Murcott','Mandarina híbrida de sabor dulce','Media a tardía'),
('W. Murcott','Variedad de calidad comercial','Tardía');
INSERT INTO cultivos(id_parcela,id_variedad,codigo_cultivo,fecha_plantacion,cantidad_arboles,sistema_riego,estado,observaciones) VALUES
(1,1,'CUL-001','2023-08-15',600,'Goteo','En producción','Cultivo demostrativo'),
(2,2,'CUL-002','2024-02-10',420,'Aspersión','En desarrollo','Plantación joven');
INSERT INTO labores_agricolas(id_cultivo,tipo_labor,fecha_labor,descripcion,responsable,costo,productos_utilizados) VALUES
(1,'Riego','2026-11-01','Riego programado','Juan Perez',80,'Agua'),
(1,'Poda','2026-11-05','Poda de mantenimiento','Maria Lopez',120,'Tijeras de poda'),
(2,'Fertilizacion','2026-11-08','Aplicación de fertilizante','Carlos Ruiz',150,'Abono orgánico');
INSERT INTO cosechas(id_cultivo,fecha_cosecha,cantidad_kg,calidad,responsable,observaciones) VALUES
(1,'2026-11-20',1250.50,'Primera','Juan Perez','Cosecha demostrativa'),
(1,'2026-11-22',320,'Segunda','Juan Perez','Fruta de segunda calidad');
SELECT 'Base de datos creada correctamente' AS mensaje;
SHOW TABLES;
