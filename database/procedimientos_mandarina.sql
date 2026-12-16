-- Selecciona la misma base de destino usada para crear las tablas.
DELIMITER $$

-- PARCELAS
DROP PROCEDURE IF EXISTS sp_parcela_registrar$$
CREATE PROCEDURE sp_parcela_registrar(IN p_nombre VARCHAR(100),IN p_ubicacion VARCHAR(180),IN p_area DECIMAL(10,2),IN p_arboles INT UNSIGNED,IN p_descripcion VARCHAR(255))
BEGIN
 IF TRIM(p_nombre)='' OR TRIM(p_ubicacion)='' OR p_area<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de parcela no validos'; END IF;
 INSERT INTO parcelas(nombre,ubicacion,area_hectareas,cantidad_arboles,descripcion) VALUES(TRIM(p_nombre),TRIM(p_ubicacion),p_area,p_arboles,p_descripcion);
 SELECT LAST_INSERT_ID() AS id_parcela,'Parcela registrada' AS mensaje;
END$$
DROP PROCEDURE IF EXISTS sp_parcela_listar$$
CREATE PROCEDURE sp_parcela_listar() BEGIN SELECT * FROM parcelas ORDER BY id_parcela DESC; END$$
DROP PROCEDURE IF EXISTS sp_parcela_obtener$$
CREATE PROCEDURE sp_parcela_obtener(IN p_id INT UNSIGNED) BEGIN SELECT * FROM parcelas WHERE id_parcela=p_id; END$$
DROP PROCEDURE IF EXISTS sp_parcela_buscar$$
CREATE PROCEDURE sp_parcela_buscar(IN p_q VARCHAR(150)) BEGIN SELECT * FROM parcelas WHERE nombre LIKE CONCAT('%',p_q,'%') OR ubicacion LIKE CONCAT('%',p_q,'%'); END$$
DROP PROCEDURE IF EXISTS sp_parcela_actualizar$$
CREATE PROCEDURE sp_parcela_actualizar(IN p_id INT UNSIGNED,IN p_nombre VARCHAR(100),IN p_ubicacion VARCHAR(180),IN p_area DECIMAL(10,2),IN p_arboles INT UNSIGNED,IN p_descripcion VARCHAR(255),IN p_estado VARCHAR(10))
BEGIN
 IF p_area<=0 OR p_estado NOT IN ('Activa','Inactiva') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Area o estado no valido'; END IF;
 UPDATE parcelas SET nombre=p_nombre,ubicacion=p_ubicacion,area_hectareas=p_area,cantidad_arboles=p_arboles,descripcion=p_descripcion,estado=p_estado WHERE id_parcela=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$
DROP PROCEDURE IF EXISTS sp_parcela_eliminar$$
CREATE PROCEDURE sp_parcela_eliminar(IN p_id INT UNSIGNED)
BEGIN
 IF EXISTS(SELECT 1 FROM cultivos WHERE id_parcela=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La parcela tiene cultivos asociados'; END IF;
 DELETE FROM parcelas WHERE id_parcela=p_id; SELECT ROW_COUNT() AS filas_eliminadas;
END$$

-- VARIEDADES
DROP PROCEDURE IF EXISTS sp_variedad_registrar$$
CREATE PROCEDURE sp_variedad_registrar(IN p_nombre VARCHAR(100),IN p_descripcion VARCHAR(255),IN p_temporada VARCHAR(100))
BEGIN
 INSERT INTO variedades(nombre,descripcion,temporada) VALUES(TRIM(p_nombre),p_descripcion,p_temporada);
 SELECT LAST_INSERT_ID() AS id_variedad;
END$$
DROP PROCEDURE IF EXISTS sp_variedad_listar$$
CREATE PROCEDURE sp_variedad_listar() BEGIN SELECT * FROM variedades ORDER BY nombre; END$$
DROP PROCEDURE IF EXISTS sp_variedad_obtener$$
CREATE PROCEDURE sp_variedad_obtener(IN p_id INT UNSIGNED) BEGIN SELECT * FROM variedades WHERE id_variedad=p_id; END$$
DROP PROCEDURE IF EXISTS sp_variedad_buscar$$
CREATE PROCEDURE sp_variedad_buscar(IN p_q VARCHAR(120)) BEGIN SELECT * FROM variedades WHERE nombre LIKE CONCAT('%',p_q,'%') OR temporada LIKE CONCAT('%',p_q,'%'); END$$
DROP PROCEDURE IF EXISTS sp_variedad_actualizar$$
CREATE PROCEDURE sp_variedad_actualizar(IN p_id INT UNSIGNED,IN p_nombre VARCHAR(100),IN p_descripcion VARCHAR(255),IN p_temporada VARCHAR(100),IN p_estado VARCHAR(10))
BEGIN
 IF p_estado NOT IN ('Activa','Inactiva') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Estado no valido'; END IF;
 UPDATE variedades SET nombre=p_nombre,descripcion=p_descripcion,temporada=p_temporada,estado=p_estado WHERE id_variedad=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$
DROP PROCEDURE IF EXISTS sp_variedad_eliminar$$
CREATE PROCEDURE sp_variedad_eliminar(IN p_id INT UNSIGNED)
BEGIN
 IF EXISTS(SELECT 1 FROM cultivos WHERE id_variedad=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La variedad esta asociada a cultivos'; END IF;
 DELETE FROM variedades WHERE id_variedad=p_id; SELECT ROW_COUNT() AS filas_eliminadas;
END$$

-- CULTIVOS
DROP PROCEDURE IF EXISTS sp_cultivo_registrar$$
CREATE PROCEDURE sp_cultivo_registrar(IN p_parcela INT UNSIGNED,IN p_variedad INT UNSIGNED,IN p_codigo VARCHAR(30),IN p_fecha DATE,IN p_arboles INT UNSIGNED,IN p_riego VARCHAR(80),IN p_estado VARCHAR(30),IN p_obs VARCHAR(255))
BEGIN
 IF TRIM(p_codigo)='' OR p_fecha IS NULL OR p_arboles=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Codigo, fecha y arboles son obligatorios'; END IF;
 INSERT INTO cultivos(id_parcela,id_variedad,codigo_cultivo,fecha_plantacion,cantidad_arboles,sistema_riego,estado,observaciones) VALUES(p_parcela,p_variedad,p_codigo,p_fecha,p_arboles,p_riego,p_estado,p_obs);
 SELECT LAST_INSERT_ID() AS id_cultivo;
END$$
DROP PROCEDURE IF EXISTS sp_cultivo_listar$$
CREATE PROCEDURE sp_cultivo_listar() BEGIN SELECT c.*,p.nombre AS parcela,v.nombre AS variedad FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad ORDER BY c.id_cultivo DESC; END$$
DROP PROCEDURE IF EXISTS sp_cultivo_obtener$$
CREATE PROCEDURE sp_cultivo_obtener(IN p_id INT UNSIGNED) BEGIN SELECT c.*,p.nombre AS parcela,v.nombre AS variedad FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad WHERE c.id_cultivo=p_id; END$$
DROP PROCEDURE IF EXISTS sp_cultivo_buscar$$
CREATE PROCEDURE sp_cultivo_buscar(IN p_q VARCHAR(150)) BEGIN SELECT c.*,p.nombre AS parcela,v.nombre AS variedad FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad WHERE c.codigo_cultivo LIKE CONCAT('%',p_q,'%') OR p.nombre LIKE CONCAT('%',p_q,'%') OR v.nombre LIKE CONCAT('%',p_q,'%') OR c.estado LIKE CONCAT('%',p_q,'%'); END$$
DROP PROCEDURE IF EXISTS sp_cultivo_actualizar$$
CREATE PROCEDURE sp_cultivo_actualizar(IN p_id INT UNSIGNED,IN p_parcela INT UNSIGNED,IN p_variedad INT UNSIGNED,IN p_codigo VARCHAR(30),IN p_fecha DATE,IN p_arboles INT UNSIGNED,IN p_riego VARCHAR(80),IN p_estado VARCHAR(30),IN p_obs VARCHAR(255))
BEGIN
 UPDATE cultivos SET id_parcela=p_parcela,id_variedad=p_variedad,codigo_cultivo=p_codigo,fecha_plantacion=p_fecha,cantidad_arboles=p_arboles,sistema_riego=p_riego,estado=p_estado,observaciones=p_obs WHERE id_cultivo=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$
DROP PROCEDURE IF EXISTS sp_cultivo_eliminar$$
CREATE PROCEDURE sp_cultivo_eliminar(IN p_id INT UNSIGNED)
BEGIN
 IF EXISTS(SELECT 1 FROM labores_agricolas WHERE id_cultivo=p_id) OR EXISTS(SELECT 1 FROM cosechas WHERE id_cultivo=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El cultivo tiene labores o cosechas asociadas'; END IF;
 DELETE FROM cultivos WHERE id_cultivo=p_id; SELECT ROW_COUNT() AS filas_eliminadas;
END$$

-- LABORES AGRICOLAS
DROP PROCEDURE IF EXISTS sp_labor_registrar$$
CREATE PROCEDURE sp_labor_registrar(IN p_cultivo INT UNSIGNED,IN p_tipo VARCHAR(40),IN p_fecha DATE,IN p_desc VARCHAR(255),IN p_resp VARCHAR(120),IN p_costo DECIMAL(10,2),IN p_productos VARCHAR(180),IN p_obs VARCHAR(255))
BEGIN
 IF TRIM(p_desc)='' OR p_costo<0 OR p_fecha IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de labor no validos'; END IF;
 INSERT INTO labores_agricolas(id_cultivo,tipo_labor,fecha_labor,descripcion,responsable,costo,productos_utilizados,observaciones) VALUES(p_cultivo,p_tipo,p_fecha,p_desc,p_resp,p_costo,p_productos,p_obs);
 SELECT LAST_INSERT_ID() AS id_labor;
END$$
DROP PROCEDURE IF EXISTS sp_labor_listar$$
CREATE PROCEDURE sp_labor_listar() BEGIN SELECT l.*,c.codigo_cultivo,p.nombre AS parcela FROM labores_agricolas l JOIN cultivos c ON c.id_cultivo=l.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela ORDER BY l.fecha_labor DESC; END$$
DROP PROCEDURE IF EXISTS sp_labor_obtener$$
CREATE PROCEDURE sp_labor_obtener(IN p_id INT UNSIGNED) BEGIN SELECT * FROM labores_agricolas WHERE id_labor=p_id; END$$
DROP PROCEDURE IF EXISTS sp_labor_buscar$$
CREATE PROCEDURE sp_labor_buscar(IN p_q VARCHAR(150)) BEGIN SELECT l.*,c.codigo_cultivo,p.nombre AS parcela FROM labores_agricolas l JOIN cultivos c ON c.id_cultivo=l.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela WHERE l.tipo_labor LIKE CONCAT('%',p_q,'%') OR l.descripcion LIKE CONCAT('%',p_q,'%') OR c.codigo_cultivo LIKE CONCAT('%',p_q,'%'); END$$
DROP PROCEDURE IF EXISTS sp_labor_actualizar$$
CREATE PROCEDURE sp_labor_actualizar(IN p_id INT UNSIGNED,IN p_cultivo INT UNSIGNED,IN p_tipo VARCHAR(40),IN p_fecha DATE,IN p_desc VARCHAR(255),IN p_resp VARCHAR(120),IN p_costo DECIMAL(10,2),IN p_productos VARCHAR(180),IN p_obs VARCHAR(255))
BEGIN
 UPDATE labores_agricolas SET id_cultivo=p_cultivo,tipo_labor=p_tipo,fecha_labor=p_fecha,descripcion=p_desc,responsable=p_resp,costo=p_costo,productos_utilizados=p_productos,observaciones=p_obs WHERE id_labor=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$
DROP PROCEDURE IF EXISTS sp_labor_eliminar$$
CREATE PROCEDURE sp_labor_eliminar(IN p_id INT UNSIGNED) BEGIN DELETE FROM labores_agricolas WHERE id_labor=p_id; SELECT ROW_COUNT() AS filas_eliminadas; END$$

-- COSECHAS
DROP PROCEDURE IF EXISTS sp_cosecha_registrar$$
CREATE PROCEDURE sp_cosecha_registrar(IN p_cultivo INT UNSIGNED,IN p_fecha DATE,IN p_kg DECIMAL(12,2),IN p_calidad VARCHAR(20),IN p_resp VARCHAR(120),IN p_obs VARCHAR(255))
BEGIN
 IF p_fecha IS NULL OR p_kg<=0 OR p_calidad NOT IN ('Primera','Segunda','Tercera','Descarte') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de cosecha no validos'; END IF;
 INSERT INTO cosechas(id_cultivo,fecha_cosecha,cantidad_kg,calidad,responsable,observaciones) VALUES(p_cultivo,p_fecha,p_kg,p_calidad,p_resp,p_obs);
 SELECT LAST_INSERT_ID() AS id_cosecha;
END$$
DROP PROCEDURE IF EXISTS sp_cosecha_listar$$
CREATE PROCEDURE sp_cosecha_listar() BEGIN SELECT co.*,c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad FROM cosechas co JOIN cultivos c ON c.id_cultivo=co.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad ORDER BY co.fecha_cosecha DESC; END$$
DROP PROCEDURE IF EXISTS sp_cosecha_obtener$$
CREATE PROCEDURE sp_cosecha_obtener(IN p_id INT UNSIGNED) BEGIN SELECT * FROM cosechas WHERE id_cosecha=p_id; END$$
DROP PROCEDURE IF EXISTS sp_cosecha_buscar$$
CREATE PROCEDURE sp_cosecha_buscar(IN p_q VARCHAR(150)) BEGIN SELECT co.*,c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad FROM cosechas co JOIN cultivos c ON c.id_cultivo=co.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad WHERE c.codigo_cultivo LIKE CONCAT('%',p_q,'%') OR p.nombre LIKE CONCAT('%',p_q,'%') OR co.calidad LIKE CONCAT('%',p_q,'%'); END$$
DROP PROCEDURE IF EXISTS sp_cosecha_actualizar$$
CREATE PROCEDURE sp_cosecha_actualizar(IN p_id INT UNSIGNED,IN p_cultivo INT UNSIGNED,IN p_fecha DATE,IN p_kg DECIMAL(12,2),IN p_calidad VARCHAR(20),IN p_resp VARCHAR(120),IN p_obs VARCHAR(255))
BEGIN
 IF p_kg<=0 OR p_fecha IS NULL OR p_calidad NOT IN ('Primera','Segunda','Tercera','Descarte') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de cosecha no validos'; END IF;
 UPDATE cosechas SET id_cultivo=p_cultivo,fecha_cosecha=p_fecha,cantidad_kg=p_kg,calidad=p_calidad,responsable=p_resp,observaciones=p_obs WHERE id_cosecha=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$
DROP PROCEDURE IF EXISTS sp_cosecha_eliminar$$
CREATE PROCEDURE sp_cosecha_eliminar(IN p_id INT UNSIGNED) BEGIN DELETE FROM cosechas WHERE id_cosecha=p_id; SELECT ROW_COUNT() AS filas_eliminadas; END$$

-- DASHBOARD Y REPORTES
DROP PROCEDURE IF EXISTS sp_dashboard_resumen$$
CREATE PROCEDURE sp_dashboard_resumen()
BEGIN
 SELECT (SELECT COUNT(*) FROM parcelas WHERE estado='Activa') AS total_parcelas,
 (SELECT COUNT(*) FROM cultivos WHERE estado<>'Finalizado') AS total_cultivos,
 (SELECT COUNT(*) FROM labores_agricolas) AS total_labores,
 (SELECT COUNT(*) FROM cosechas) AS total_cosechas,
 (SELECT COALESCE(SUM(cantidad_kg),0) FROM cosechas) AS total_kg_cosechados;
END$$
DROP PROCEDURE IF EXISTS sp_reporte_produccion_por_cultivo$$
CREATE PROCEDURE sp_reporte_produccion_por_cultivo()
BEGIN
 SELECT c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad,c.cantidad_arboles,
 COALESCE(SUM(co.cantidad_kg),0) AS total_kg,COUNT(co.id_cosecha) AS numero_cosechas
 FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela
 JOIN variedades v ON v.id_variedad=c.id_variedad
 LEFT JOIN cosechas co ON co.id_cultivo=c.id_cultivo
 GROUP BY c.id_cultivo,c.codigo_cultivo,p.nombre,v.nombre,c.cantidad_arboles
 ORDER BY total_kg DESC;
END$$
DROP PROCEDURE IF EXISTS sp_reporte_labores_por_cultivo$$
CREATE PROCEDURE sp_reporte_labores_por_cultivo()
BEGIN
 SELECT c.codigo_cultivo,p.nombre AS parcela,COUNT(l.id_labor) AS cantidad_labores,
 COALESCE(SUM(l.costo),0) AS costo_total
 FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela
 LEFT JOIN labores_agricolas l ON l.id_cultivo=c.id_cultivo
 GROUP BY c.id_cultivo,c.codigo_cultivo,p.nombre ORDER BY costo_total DESC;
END$$

-- AUTENTICACION Y ADMINISTRACION DE USUARIOS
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
SELECT 'Procedimientos almacenados creados correctamente' AS mensaje;
