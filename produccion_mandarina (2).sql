-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 07-12-2026 a las 02:51:55
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `produccion_mandarina`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cosecha_actualizar` (IN `p_id` INT UNSIGNED, IN `p_cultivo` INT UNSIGNED, IN `p_fecha` DATE, IN `p_kg` DECIMAL(12,2), IN `p_calidad` VARCHAR(20), IN `p_resp` VARCHAR(120), IN `p_obs` VARCHAR(255))   BEGIN
 IF p_kg<=0 OR p_fecha IS NULL OR p_calidad NOT IN ('Primera','Segunda','Tercera','Descarte') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de cosecha no validos'; END IF;
 UPDATE cosechas SET id_cultivo=p_cultivo,fecha_cosecha=p_fecha,cantidad_kg=p_kg,calidad=p_calidad,responsable=p_resp,observaciones=p_obs WHERE id_cosecha=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cosecha_buscar` (IN `p_q` VARCHAR(150))   BEGIN SELECT co.*,c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad FROM cosechas co JOIN cultivos c ON c.id_cultivo=co.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad WHERE c.codigo_cultivo LIKE CONCAT('%',p_q,'%') OR p.nombre LIKE CONCAT('%',p_q,'%') OR co.calidad LIKE CONCAT('%',p_q,'%'); END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cosecha_eliminar` (IN `p_id` INT UNSIGNED)   BEGIN DELETE FROM cosechas WHERE id_cosecha=p_id; SELECT ROW_COUNT() AS filas_eliminadas; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cosecha_listar` ()   BEGIN SELECT co.*,c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad FROM cosechas co JOIN cultivos c ON c.id_cultivo=co.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad ORDER BY co.fecha_cosecha DESC; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cosecha_obtener` (IN `p_id` INT UNSIGNED)   BEGIN SELECT * FROM cosechas WHERE id_cosecha=p_id; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cosecha_registrar` (IN `p_cultivo` INT UNSIGNED, IN `p_fecha` DATE, IN `p_kg` DECIMAL(12,2), IN `p_calidad` VARCHAR(20), IN `p_resp` VARCHAR(120), IN `p_obs` VARCHAR(255))   BEGIN
 IF p_fecha IS NULL OR p_kg<=0 OR p_calidad NOT IN ('Primera','Segunda','Tercera','Descarte') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de cosecha no validos'; END IF;
 INSERT INTO cosechas(id_cultivo,fecha_cosecha,cantidad_kg,calidad,responsable,observaciones) VALUES(p_cultivo,p_fecha,p_kg,p_calidad,p_resp,p_obs);
 SELECT LAST_INSERT_ID() AS id_cosecha;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cultivo_actualizar` (IN `p_id` INT UNSIGNED, IN `p_parcela` INT UNSIGNED, IN `p_variedad` INT UNSIGNED, IN `p_codigo` VARCHAR(30), IN `p_fecha` DATE, IN `p_arboles` INT UNSIGNED, IN `p_riego` VARCHAR(80), IN `p_estado` VARCHAR(30), IN `p_obs` VARCHAR(255))   BEGIN
 UPDATE cultivos SET id_parcela=p_parcela,id_variedad=p_variedad,codigo_cultivo=p_codigo,fecha_plantacion=p_fecha,cantidad_arboles=p_arboles,sistema_riego=p_riego,estado=p_estado,observaciones=p_obs WHERE id_cultivo=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cultivo_buscar` (IN `p_q` VARCHAR(150))   BEGIN SELECT c.*,p.nombre AS parcela,v.nombre AS variedad FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad WHERE c.codigo_cultivo LIKE CONCAT('%',p_q,'%') OR p.nombre LIKE CONCAT('%',p_q,'%') OR v.nombre LIKE CONCAT('%',p_q,'%') OR c.estado LIKE CONCAT('%',p_q,'%'); END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cultivo_eliminar` (IN `p_id` INT UNSIGNED)   BEGIN
 IF EXISTS(SELECT 1 FROM labores_agricolas WHERE id_cultivo=p_id) OR EXISTS(SELECT 1 FROM cosechas WHERE id_cultivo=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El cultivo tiene labores o cosechas asociadas'; END IF;
 DELETE FROM cultivos WHERE id_cultivo=p_id; SELECT ROW_COUNT() AS filas_eliminadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cultivo_listar` ()   BEGIN SELECT c.*,p.nombre AS parcela,v.nombre AS variedad FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad ORDER BY c.id_cultivo DESC; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cultivo_obtener` (IN `p_id` INT UNSIGNED)   BEGIN SELECT c.*,p.nombre AS parcela,v.nombre AS variedad FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela JOIN variedades v ON v.id_variedad=c.id_variedad WHERE c.id_cultivo=p_id; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cultivo_registrar` (IN `p_parcela` INT UNSIGNED, IN `p_variedad` INT UNSIGNED, IN `p_codigo` VARCHAR(30), IN `p_fecha` DATE, IN `p_arboles` INT UNSIGNED, IN `p_riego` VARCHAR(80), IN `p_estado` VARCHAR(30), IN `p_obs` VARCHAR(255))   BEGIN
 IF TRIM(p_codigo)='' OR p_fecha IS NULL OR p_arboles=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Codigo, fecha y arboles son obligatorios'; END IF;
 INSERT INTO cultivos(id_parcela,id_variedad,codigo_cultivo,fecha_plantacion,cantidad_arboles,sistema_riego,estado,observaciones) VALUES(p_parcela,p_variedad,p_codigo,p_fecha,p_arboles,p_riego,p_estado,p_obs);
 SELECT LAST_INSERT_ID() AS id_cultivo;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_dashboard_resumen` ()   BEGIN
 SELECT (SELECT COUNT(*) FROM parcelas WHERE estado='Activa') AS total_parcelas,
 (SELECT COUNT(*) FROM cultivos WHERE estado<>'Finalizado') AS total_cultivos,
 (SELECT COUNT(*) FROM labores_agricolas) AS total_labores,
 (SELECT COUNT(*) FROM cosechas) AS total_cosechas,
 (SELECT COALESCE(SUM(cantidad_kg),0) FROM cosechas) AS total_kg_cosechados;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_labor_actualizar` (IN `p_id` INT UNSIGNED, IN `p_cultivo` INT UNSIGNED, IN `p_tipo` VARCHAR(40), IN `p_fecha` DATE, IN `p_desc` VARCHAR(255), IN `p_resp` VARCHAR(120), IN `p_costo` DECIMAL(10,2), IN `p_productos` VARCHAR(180), IN `p_obs` VARCHAR(255))   BEGIN
 UPDATE labores_agricolas SET id_cultivo=p_cultivo,tipo_labor=p_tipo,fecha_labor=p_fecha,descripcion=p_desc,responsable=p_resp,costo=p_costo,productos_utilizados=p_productos,observaciones=p_obs WHERE id_labor=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_labor_buscar` (IN `p_q` VARCHAR(150))   BEGIN SELECT l.*,c.codigo_cultivo,p.nombre AS parcela FROM labores_agricolas l JOIN cultivos c ON c.id_cultivo=l.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela WHERE l.tipo_labor LIKE CONCAT('%',p_q,'%') OR l.descripcion LIKE CONCAT('%',p_q,'%') OR c.codigo_cultivo LIKE CONCAT('%',p_q,'%'); END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_labor_eliminar` (IN `p_id` INT UNSIGNED)   BEGIN DELETE FROM labores_agricolas WHERE id_labor=p_id; SELECT ROW_COUNT() AS filas_eliminadas; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_labor_listar` ()   BEGIN SELECT l.*,c.codigo_cultivo,p.nombre AS parcela FROM labores_agricolas l JOIN cultivos c ON c.id_cultivo=l.id_cultivo JOIN parcelas p ON p.id_parcela=c.id_parcela ORDER BY l.fecha_labor DESC; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_labor_obtener` (IN `p_id` INT UNSIGNED)   BEGIN SELECT * FROM labores_agricolas WHERE id_labor=p_id; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_labor_registrar` (IN `p_cultivo` INT UNSIGNED, IN `p_tipo` VARCHAR(40), IN `p_fecha` DATE, IN `p_desc` VARCHAR(255), IN `p_resp` VARCHAR(120), IN `p_costo` DECIMAL(10,2), IN `p_productos` VARCHAR(180), IN `p_obs` VARCHAR(255))   BEGIN
 IF TRIM(p_desc)='' OR p_costo<0 OR p_fecha IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de labor no validos'; END IF;
 INSERT INTO labores_agricolas(id_cultivo,tipo_labor,fecha_labor,descripcion,responsable,costo,productos_utilizados,observaciones) VALUES(p_cultivo,p_tipo,p_fecha,p_desc,p_resp,p_costo,p_productos,p_obs);
 SELECT LAST_INSERT_ID() AS id_labor;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_parcela_actualizar` (IN `p_id` INT UNSIGNED, IN `p_nombre` VARCHAR(100), IN `p_ubicacion` VARCHAR(180), IN `p_area` DECIMAL(10,2), IN `p_arboles` INT UNSIGNED, IN `p_descripcion` VARCHAR(255), IN `p_estado` VARCHAR(10))   BEGIN
 IF p_area<=0 OR p_estado NOT IN ('Activa','Inactiva') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Area o estado no valido'; END IF;
 UPDATE parcelas SET nombre=p_nombre,ubicacion=p_ubicacion,area_hectareas=p_area,cantidad_arboles=p_arboles,descripcion=p_descripcion,estado=p_estado WHERE id_parcela=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_parcela_buscar` (IN `p_q` VARCHAR(150))   BEGIN SELECT * FROM parcelas WHERE nombre LIKE CONCAT('%',p_q,'%') OR ubicacion LIKE CONCAT('%',p_q,'%'); END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_parcela_eliminar` (IN `p_id` INT UNSIGNED)   BEGIN
 IF EXISTS(SELECT 1 FROM cultivos WHERE id_parcela=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La parcela tiene cultivos asociados'; END IF;
 DELETE FROM parcelas WHERE id_parcela=p_id; SELECT ROW_COUNT() AS filas_eliminadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_parcela_listar` ()   BEGIN SELECT * FROM parcelas ORDER BY id_parcela DESC; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_parcela_obtener` (IN `p_id` INT UNSIGNED)   BEGIN SELECT * FROM parcelas WHERE id_parcela=p_id; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_parcela_registrar` (IN `p_nombre` VARCHAR(100), IN `p_ubicacion` VARCHAR(180), IN `p_area` DECIMAL(10,2), IN `p_arboles` INT UNSIGNED, IN `p_descripcion` VARCHAR(255))   BEGIN
 IF TRIM(p_nombre)='' OR TRIM(p_ubicacion)='' OR p_area<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Datos de parcela no validos'; END IF;
 INSERT INTO parcelas(nombre,ubicacion,area_hectareas,cantidad_arboles,descripcion) VALUES(TRIM(p_nombre),TRIM(p_ubicacion),p_area,p_arboles,p_descripcion);
 SELECT LAST_INSERT_ID() AS id_parcela,'Parcela registrada' AS mensaje;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_labores_por_cultivo` ()   BEGIN
 SELECT c.codigo_cultivo,p.nombre AS parcela,COUNT(l.id_labor) AS cantidad_labores,
 COALESCE(SUM(l.costo),0) AS costo_total
 FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela
 LEFT JOIN labores_agricolas l ON l.id_cultivo=c.id_cultivo
 GROUP BY c.id_cultivo,c.codigo_cultivo,p.nombre ORDER BY costo_total DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_produccion_por_cultivo` ()   BEGIN
 SELECT c.codigo_cultivo,p.nombre AS parcela,v.nombre AS variedad,c.cantidad_arboles,
 COALESCE(SUM(co.cantidad_kg),0) AS total_kg,COUNT(co.id_cosecha) AS numero_cosechas
 FROM cultivos c JOIN parcelas p ON p.id_parcela=c.id_parcela
 JOIN variedades v ON v.id_variedad=c.id_variedad
 LEFT JOIN cosechas co ON co.id_cultivo=c.id_cultivo
 GROUP BY c.id_cultivo,c.codigo_cultivo,p.nombre,v.nombre,c.cantidad_arboles
 ORDER BY total_kg DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_actualizar` (IN `p_id_usuario` INT UNSIGNED, IN `p_nombre` VARCHAR(120), IN `p_correo` VARCHAR(150), IN `p_rol` VARCHAR(20), IN `p_estado` VARCHAR(20))   BEGIN
  DECLARE v_correo VARCHAR(150);
  SET v_correo = NULLIF(TRIM(p_correo), '');

  IF TRIM(p_nombre) = '' OR p_rol NOT IN ('Administrador','Supervisor','Operador') OR p_estado NOT IN ('Activo','Inactivo','Bloqueado') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Datos de usuario no validos';
  END IF;

  IF v_correo IS NOT NULL AND EXISTS (SELECT 1 FROM `usuarios` WHERE `correo` = v_correo AND `id_usuario` <> p_id_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo ya esta en uso por otro usuario';
  END IF;

  UPDATE `usuarios`
  SET
    `nombre_completo` = TRIM(p_nombre),
    `correo` = v_correo,
    `rol` = p_rol,
    `estado` = p_estado,
    `intentos_fallidos` = IF(p_estado = 'Activo', 0, `intentos_fallidos`)
  WHERE `id_usuario` = p_id_usuario;

  SELECT ROW_COUNT() AS `filas_afectadas`;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_cambiar_password` (IN `p_id_usuario` INT UNSIGNED, IN `p_nuevo_password_hash` VARCHAR(255))   BEGIN
  IF TRIM(p_nuevo_password_hash) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La nueva contrasena no puede estar vacia';
  END IF;

  UPDATE `usuarios`
  SET `password_hash` = p_nuevo_password_hash
  WHERE `id_usuario` = p_id_usuario;

  SELECT ROW_COUNT() AS `filas_afectadas`;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_listar` ()   BEGIN
  SELECT
    `id_usuario`,
    `nombre_completo`,
    `usuario`,
    `correo`,
    `rol`,
    `estado`,
    `intentos_fallidos`,
    `ultimo_acceso`,
    `fecha_registro`
  FROM `usuarios`
  ORDER BY `id_usuario` DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_login` (IN `p_login` VARCHAR(150))   BEGIN
  DECLARE v_login VARCHAR(150);
  SET v_login = TRIM(p_login);

  IF v_login = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Debe ingresar su usuario o correo';
  END IF;

  SELECT
    `id_usuario`,
    `nombre_completo`,
    `usuario`,
    `correo`,
    `password_hash`,
    `rol`,
    `estado`,
    `intentos_fallidos`,
    `ultimo_acceso`
  FROM `usuarios`
  WHERE `usuario` = v_login OR `correo` = v_login
  LIMIT 1;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_login_exitoso` (IN `p_id_usuario` INT UNSIGNED)   BEGIN
  UPDATE `usuarios`
  SET
    `intentos_fallidos` = 0,
    `ultimo_acceso` = NOW()
  WHERE `id_usuario` = p_id_usuario;

  SELECT ROW_COUNT() AS `filas_actualizadas`;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_login_fallido` (IN `p_id_usuario` INT UNSIGNED)   BEGIN
  UPDATE `usuarios`
  SET
    `intentos_fallidos` = `intentos_fallidos` + 1,
    `estado` = IF(`intentos_fallidos` + 1 >= 5, 'Bloqueado', `estado`)
  WHERE `id_usuario` = p_id_usuario;

  SELECT `id_usuario`, `intentos_fallidos`, `estado`
  FROM `usuarios`
  WHERE `id_usuario` = p_id_usuario;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_usuario_registrar` (IN `p_nombre` VARCHAR(120), IN `p_usuario` VARCHAR(60), IN `p_correo` VARCHAR(150), IN `p_password_hash` VARCHAR(255), IN `p_rol` VARCHAR(20))   BEGIN
  DECLARE v_usuario VARCHAR(60);
  DECLARE v_correo VARCHAR(150);
  DECLARE v_rol VARCHAR(20);

  SET v_usuario = TRIM(p_usuario);
  SET v_correo = NULLIF(TRIM(p_correo), '');
  SET v_rol = IF(p_rol IN ('Administrador','Supervisor','Operador'), p_rol, 'Operador');

  IF TRIM(p_nombre) = '' OR v_usuario = '' OR TRIM(p_password_hash) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nombre, usuario y contrasena son obligatorios';
  END IF;

  IF EXISTS (SELECT 1 FROM `usuarios` WHERE `usuario` = v_usuario) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre de usuario ya existe';
  END IF;

  IF v_correo IS NOT NULL AND EXISTS (SELECT 1 FROM `usuarios` WHERE `correo` = v_correo) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El correo electronico ya esta registrado';
  END IF;

  INSERT INTO `usuarios` (`nombre_completo`, `usuario`, `correo`, `password_hash`, `rol`, `estado`)
  VALUES (TRIM(p_nombre), v_usuario, v_correo, p_password_hash, v_rol, 'Activo');

  SELECT LAST_INSERT_ID() AS `id_usuario`, 'Usuario registrado correctamente' AS `mensaje`;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_variedad_actualizar` (IN `p_id` INT UNSIGNED, IN `p_nombre` VARCHAR(100), IN `p_descripcion` VARCHAR(255), IN `p_temporada` VARCHAR(100), IN `p_estado` VARCHAR(10))   BEGIN
 IF p_estado NOT IN ('Activa','Inactiva') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Estado no valido'; END IF;
 UPDATE variedades SET nombre=p_nombre,descripcion=p_descripcion,temporada=p_temporada,estado=p_estado WHERE id_variedad=p_id;
 SELECT ROW_COUNT() AS filas_afectadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_variedad_buscar` (IN `p_q` VARCHAR(120))   BEGIN SELECT * FROM variedades WHERE nombre LIKE CONCAT('%',p_q,'%') OR temporada LIKE CONCAT('%',p_q,'%'); END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_variedad_eliminar` (IN `p_id` INT UNSIGNED)   BEGIN
 IF EXISTS(SELECT 1 FROM cultivos WHERE id_variedad=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La variedad esta asociada a cultivos'; END IF;
 DELETE FROM variedades WHERE id_variedad=p_id; SELECT ROW_COUNT() AS filas_eliminadas;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_variedad_listar` ()   BEGIN SELECT * FROM variedades ORDER BY nombre; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_variedad_obtener` (IN `p_id` INT UNSIGNED)   BEGIN SELECT * FROM variedades WHERE id_variedad=p_id; END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_variedad_registrar` (IN `p_nombre` VARCHAR(100), IN `p_descripcion` VARCHAR(255), IN `p_temporada` VARCHAR(100))   BEGIN
 INSERT INTO variedades(nombre,descripcion,temporada) VALUES(TRIM(p_nombre),p_descripcion,p_temporada);
 SELECT LAST_INSERT_ID() AS id_variedad;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cosechas`
--

CREATE TABLE `cosechas` (
  `id_cosecha` int(10) UNSIGNED NOT NULL,
  `id_cultivo` int(10) UNSIGNED NOT NULL,
  `fecha_cosecha` date NOT NULL,
  `cantidad_kg` decimal(12,2) NOT NULL,
  `calidad` enum('Primera','Segunda','Tercera','Descarte') NOT NULL DEFAULT 'Primera',
  `responsable` varchar(120) DEFAULT NULL,
  `observaciones` varchar(255) DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `cosechas`
--

INSERT INTO `cosechas` (`id_cosecha`, `id_cultivo`, `fecha_cosecha`, `cantidad_kg`, `calidad`, `responsable`, `observaciones`, `fecha_registro`) VALUES
(1, 1, '2026-11-20', 1250.50, 'Primera', 'Juan Perez', 'Cosecha demostrativa', '2026-12-04 00:15:10'),
(2, 1, '2026-11-22', 320.00, 'Segunda', 'Juan Perez', 'Fruta de segunda calidad', '2026-12-04 00:15:10'),
(3, 1, '2026-07-10', 10.00, 'Segunda', 'manuel ', 'mala hierva excesiva ', '2026-12-05 01:39:24');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cultivos`
--

CREATE TABLE `cultivos` (
  `id_cultivo` int(10) UNSIGNED NOT NULL,
  `id_parcela` int(10) UNSIGNED NOT NULL,
  `id_variedad` int(10) UNSIGNED NOT NULL,
  `codigo_cultivo` varchar(30) NOT NULL,
  `fecha_plantacion` date NOT NULL,
  `cantidad_arboles` int(10) UNSIGNED NOT NULL,
  `sistema_riego` varchar(80) DEFAULT NULL,
  `estado` enum('En desarrollo','En producción','En descanso','Finalizado') NOT NULL DEFAULT 'En desarrollo',
  `observaciones` varchar(255) DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `cultivos`
--

INSERT INTO `cultivos` (`id_cultivo`, `id_parcela`, `id_variedad`, `codigo_cultivo`, `fecha_plantacion`, `cantidad_arboles`, `sistema_riego`, `estado`, `observaciones`, `fecha_registro`) VALUES
(1, 1, 1, 'CUL-001', '2023-08-15', 600, 'Goteo', 'En producción', 'Cultivo demostrativo', '2026-12-04 00:15:10'),
(2, 2, 2, 'CUL-002', '2024-02-10', 420, 'Aspersión', 'En desarrollo', 'Plantación joven', '2026-12-04 00:15:10');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `labores_agricolas`
--

CREATE TABLE `labores_agricolas` (
  `id_labor` int(10) UNSIGNED NOT NULL,
  `id_cultivo` int(10) UNSIGNED NOT NULL,
  `tipo_labor` enum('Riego','Poda','Fertilizacion','Fumigacion','Control de plagas','Mantenimiento','Otro') NOT NULL,
  `fecha_labor` date NOT NULL,
  `descripcion` varchar(255) NOT NULL,
  `responsable` varchar(120) DEFAULT NULL,
  `costo` decimal(10,2) NOT NULL DEFAULT 0.00,
  `productos_utilizados` varchar(180) DEFAULT NULL,
  `observaciones` varchar(255) DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `labores_agricolas`
--

INSERT INTO `labores_agricolas` (`id_labor`, `id_cultivo`, `tipo_labor`, `fecha_labor`, `descripcion`, `responsable`, `costo`, `productos_utilizados`, `observaciones`, `fecha_registro`) VALUES
(1, 1, 'Riego', '2026-11-01', 'Riego programado', 'Juan Perez', 80.00, 'Agua', NULL, '2026-12-04 00:15:10'),
(2, 1, 'Poda', '2026-11-05', 'Poda de mantenimiento', 'Maria Lopez', 120.00, 'Tijeras de poda', NULL, '2026-12-04 00:15:10'),
(3, 2, 'Fertilizacion', '2026-11-08', 'Aplicación de fertilizante', 'Carlos Ruiz', 150.00, 'Abono orgánico', NULL, '2026-12-04 00:15:10');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `parcelas`
--

CREATE TABLE `parcelas` (
  `id_parcela` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `ubicacion` varchar(180) NOT NULL,
  `area_hectareas` decimal(10,2) NOT NULL,
  `cantidad_arboles` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `descripcion` varchar(255) DEFAULT NULL,
  `estado` enum('Activa','Inactiva') NOT NULL DEFAULT 'Activa',
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `parcelas`
--

INSERT INTO `parcelas` (`id_parcela`, `nombre`, `ubicacion`, `area_hectareas`, `cantidad_arboles`, `descripcion`, `estado`, `fecha_registro`) VALUES
(1, 'Parcela Norte', 'Sector agrícola Norte', 2.50, 600, 'Parcela demostrativa', 'Activa', '2026-12-04 00:15:10'),
(2, 'Parcela Sur', 'Sector agrícola Sur', 1.80, 420, 'Parcela de producción', 'Activa', '2026-12-04 00:15:10'),
(3, 'anthony', 'san andres', 100.00, 10, 'parcela libre', 'Activa', '2026-12-05 01:17:50');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int(10) UNSIGNED NOT NULL,
  `nombre_completo` varchar(120) NOT NULL,
  `usuario` varchar(60) NOT NULL,
  `correo` varchar(150) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `rol` enum('Administrador','Supervisor','Operador') NOT NULL DEFAULT 'Operador',
  `estado` enum('Activo','Inactivo','Bloqueado') NOT NULL DEFAULT 'Activo',
  `intentos_fallidos` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `ultimo_acceso` datetime DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `nombre_completo`, `usuario`, `correo`, `password_hash`, `rol`, `estado`, `intentos_fallidos`, `ultimo_acceso`, `fecha_registro`) VALUES
(1, 'Administrador General', 'admin', 'admin@mandarina.local', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrador', 'Activo', 0, '2026-12-06 20:48:55', '2026-12-05 01:44:53'),
(2, 'manuel', 'manuel', 'kanu@gmail.com', '$2b$12$/vGQk0XyQk4D5i12ILaZbeLyN52smLzOKi6cS7ddduz9mVvea6p66', 'Operador', 'Activo', 0, '2026-12-04 21:33:22', '2026-12-05 02:33:12');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `variedades`
--

CREATE TABLE `variedades` (
  `id_variedad` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `temporada` varchar(100) DEFAULT NULL,
  `estado` enum('Activa','Inactiva') NOT NULL DEFAULT 'Activa',
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `variedades`
--

INSERT INTO `variedades` (`id_variedad`, `nombre`, `descripcion`, `temporada`, `estado`, `fecha_registro`) VALUES
(1, 'Satsuma', 'Mandarina de maduración temprana', 'Temprana', 'Activa', '2026-12-04 00:15:10'),
(2, 'Murcott', 'Mandarina híbrida de sabor dulce', 'Media a tardía', 'Activa', '2026-12-04 00:15:10'),
(3, 'W. Murcott', 'Variedad de calidad comercial', 'Tardía', 'Activa', '2026-12-04 00:15:10'),
(4, 'Tango', 'Variedad de calidad comercial', 'Temprana', 'Activa', '2026-12-04 01:13:24');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_resumen_cultivos`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_resumen_cultivos` (
`id_cultivo` int(10) unsigned
,`codigo_cultivo` varchar(30)
,`parcela` varchar(100)
,`variedad` varchar(100)
,`fecha_plantacion` date
,`cantidad_arboles` int(10) unsigned
,`estado` enum('En desarrollo','En producción','En descanso','Finalizado')
,`total_labores` bigint(21)
,`total_cosechas` bigint(21)
,`total_kg_cosechados` decimal(34,2)
);

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_resumen_cultivos`
--
DROP TABLE IF EXISTS `vw_resumen_cultivos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_resumen_cultivos`  AS SELECT `c`.`id_cultivo` AS `id_cultivo`, `c`.`codigo_cultivo` AS `codigo_cultivo`, `p`.`nombre` AS `parcela`, `v`.`nombre` AS `variedad`, `c`.`fecha_plantacion` AS `fecha_plantacion`, `c`.`cantidad_arboles` AS `cantidad_arboles`, `c`.`estado` AS `estado`, (select count(0) from `labores_agricolas` `l` where `l`.`id_cultivo` = `c`.`id_cultivo`) AS `total_labores`, (select count(0) from `cosechas` `co` where `co`.`id_cultivo` = `c`.`id_cultivo`) AS `total_cosechas`, (select coalesce(sum(`co`.`cantidad_kg`),0) from `cosechas` `co` where `co`.`id_cultivo` = `c`.`id_cultivo`) AS `total_kg_cosechados` FROM ((`cultivos` `c` join `parcelas` `p` on(`p`.`id_parcela` = `c`.`id_parcela`)) join `variedades` `v` on(`v`.`id_variedad` = `c`.`id_variedad`)) ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `cosechas`
--
ALTER TABLE `cosechas`
  ADD PRIMARY KEY (`id_cosecha`),
  ADD KEY `id_cultivo` (`id_cultivo`),
  ADD KEY `idx_cosechas_fecha` (`fecha_cosecha`);

--
-- Indices de la tabla `cultivos`
--
ALTER TABLE `cultivos`
  ADD PRIMARY KEY (`id_cultivo`),
  ADD UNIQUE KEY `codigo_cultivo` (`codigo_cultivo`),
  ADD KEY `idx_cultivos_parcela` (`id_parcela`),
  ADD KEY `idx_cultivos_variedad` (`id_variedad`);

--
-- Indices de la tabla `labores_agricolas`
--
ALTER TABLE `labores_agricolas`
  ADD PRIMARY KEY (`id_labor`),
  ADD KEY `id_cultivo` (`id_cultivo`),
  ADD KEY `idx_labores_fecha` (`fecha_labor`);

--
-- Indices de la tabla `parcelas`
--
ALTER TABLE `parcelas`
  ADD PRIMARY KEY (`id_parcela`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `uq_usuario` (`usuario`),
  ADD UNIQUE KEY `uq_correo` (`correo`),
  ADD KEY `idx_usuarios_estado` (`estado`);

--
-- Indices de la tabla `variedades`
--
ALTER TABLE `variedades`
  ADD PRIMARY KEY (`id_variedad`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `cosechas`
--
ALTER TABLE `cosechas`
  MODIFY `id_cosecha` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `cultivos`
--
ALTER TABLE `cultivos`
  MODIFY `id_cultivo` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `labores_agricolas`
--
ALTER TABLE `labores_agricolas`
  MODIFY `id_labor` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `parcelas`
--
ALTER TABLE `parcelas`
  MODIFY `id_parcela` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `variedades`
--
ALTER TABLE `variedades`
  MODIFY `id_variedad` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `cosechas`
--
ALTER TABLE `cosechas`
  ADD CONSTRAINT `cosechas_ibfk_1` FOREIGN KEY (`id_cultivo`) REFERENCES `cultivos` (`id_cultivo`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `cultivos`
--
ALTER TABLE `cultivos`
  ADD CONSTRAINT `cultivos_ibfk_1` FOREIGN KEY (`id_parcela`) REFERENCES `parcelas` (`id_parcela`) ON UPDATE CASCADE,
  ADD CONSTRAINT `cultivos_ibfk_2` FOREIGN KEY (`id_variedad`) REFERENCES `variedades` (`id_variedad`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `labores_agricolas`
--
ALTER TABLE `labores_agricolas`
  ADD CONSTRAINT `labores_agricolas_ibfk_1` FOREIGN KEY (`id_cultivo`) REFERENCES `cultivos` (`id_cultivo`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
