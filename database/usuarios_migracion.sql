-- Selecciona la base existente antes de ejecutar este script.

CREATE TABLE IF NOT EXISTS usuarios (
 id_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre_completo VARCHAR(120) NOT NULL,
 usuario VARCHAR(60) NOT NULL,
 correo VARCHAR(150) DEFAULT NULL,
 password_hash VARCHAR(255) NOT NULL,
 rol ENUM('Administrador','Supervisor','Operador') NOT NULL DEFAULT 'Operador',
 estado ENUM('Activo','Inactivo','Bloqueado') NOT NULL DEFAULT 'Activo',
 intentos_fallidos TINYINT UNSIGNED NOT NULL DEFAULT 0,
 ultimo_acceso DATETIME DEFAULT NULL,
 fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_usuario (usuario),
 UNIQUE KEY uq_correo (correo),
 KEY idx_usuarios_estado (estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO usuarios (nombre_completo, usuario, correo, password_hash, rol) VALUES
('Administrador General', 'admin', 'admin@mandarina.local',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrador');

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_usuario_login$$
CREATE PROCEDURE sp_usuario_login(IN p_login VARCHAR(150))
BEGIN
 SELECT id_usuario,nombre_completo,usuario,correo,password_hash,rol,estado,intentos_fallidos,ultimo_acceso
 FROM usuarios
 WHERE usuario=TRIM(p_login) OR correo=TRIM(p_login)
 LIMIT 1;
END$$

DROP PROCEDURE IF EXISTS sp_usuario_login_exitoso$$
CREATE PROCEDURE sp_usuario_login_exitoso(IN p_id_usuario INT UNSIGNED)
BEGIN
 UPDATE usuarios
 SET intentos_fallidos=0,ultimo_acceso=NOW()
 WHERE id_usuario=p_id_usuario;
 SELECT ROW_COUNT() AS filas_actualizadas;
END$$

DROP PROCEDURE IF EXISTS sp_usuario_login_fallido$$
CREATE PROCEDURE sp_usuario_login_fallido(IN p_id_usuario INT UNSIGNED)
BEGIN
 UPDATE usuarios
 SET intentos_fallidos=intentos_fallidos+1,
     estado=IF(intentos_fallidos+1>=5,'Bloqueado',estado)
 WHERE id_usuario=p_id_usuario;
 SELECT id_usuario,intentos_fallidos,estado
 FROM usuarios WHERE id_usuario=p_id_usuario;
END$$

DROP PROCEDURE IF EXISTS sp_usuario_listar$$
CREATE PROCEDURE sp_usuario_listar()
BEGIN
 SELECT id_usuario,nombre_completo,usuario,correo,rol,estado,intentos_fallidos,ultimo_acceso,fecha_registro
 FROM usuarios ORDER BY id_usuario DESC;
END$$

DROP PROCEDURE IF EXISTS sp_usuario_registrar$$
CREATE PROCEDURE sp_usuario_registrar(
 IN p_nombre VARCHAR(120),
 IN p_usuario VARCHAR(60),
 IN p_correo VARCHAR(150),
 IN p_password_hash VARCHAR(255),
 IN p_rol VARCHAR(20)
)
BEGIN
 DECLARE v_usuario VARCHAR(60);
 DECLARE v_correo VARCHAR(150);
 DECLARE v_rol VARCHAR(20);
 SET v_usuario=TRIM(p_usuario);
 SET v_correo=NULLIF(TRIM(p_correo),'');
 SET v_rol=IF(p_rol IN ('Administrador','Supervisor','Operador'),p_rol,'Operador');

 IF TRIM(p_nombre)='' OR v_usuario='' OR TRIM(p_password_hash)='' THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Nombre, usuario y contrasena son obligatorios';
 END IF;
 IF EXISTS(SELECT 1 FROM usuarios WHERE usuario=v_usuario) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El nombre de usuario ya existe';
 END IF;
 IF v_correo IS NOT NULL AND EXISTS(SELECT 1 FROM usuarios WHERE correo=v_correo) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El correo electronico ya esta registrado';
 END IF;

 INSERT INTO usuarios(nombre_completo,usuario,correo,password_hash,rol,estado)
 VALUES(TRIM(p_nombre),v_usuario,v_correo,p_password_hash,v_rol,'Activo');
 SELECT LAST_INSERT_ID() AS id_usuario,'Usuario registrado correctamente' AS mensaje;
END$$

DELIMITER ;
