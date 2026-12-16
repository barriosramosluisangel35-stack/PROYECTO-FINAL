# Sistema de Gestión de Producción de Mandarina

Proyecto base completo para abrir en Visual Studio Code. Incluye frontend Bootstrap 5,
API principal Sails.js, servicio complementario Express.js y scripts MySQL. Para usarlo,
el frontend y ambas APIs quedan disponibles desde una sola dirección y un solo comando.

## Requisitos
- Node.js LTS y npm
- XAMPP con MySQL iniciado
- Visual Studio Code

## 1. Base de datos
En phpMyAdmin, crea y selecciona la base `produccion_mandarina`; luego importa
`database/produccion_mandarina.sql` y `database/procedimientos_mandarina.sql`, en ese orden.
Para Aiven, selecciona `defaultdb` y ejecuta esos mismos scripts en ese orden.

El primer script recrea las tablas. No lo ejecutes nuevamente si ya tienes datos que deseas conservar.
Si ya tienes la base de datos con información, importa únicamente `database/usuarios_migracion.sql`;
seleccionando primero la base que ya contiene tus datos.

## 2. Configurar y arrancar todo
Para usar el modo combinado desde la raíz, instala las dependencias de ambas APIs:
```bash
npm --prefix backend-sails install
npm --prefix backend-express install
```

Si vas a iniciar el proyecto únicamente con Sails, basta con instalar `backend-sails`:
```bash
npm --prefix backend-sails install
```

Configura las credenciales de MySQL en `backend-sails/.env` (y también en
`backend-express/.env` si usarás el modo combinado). En XAMPP normalmente el usuario es `root`
y la contraseña está vacía.
En Aiven, configura `DB_NAME=defaultdb`, `DB_SSL_MODE=REQUIRED` y pega el certificado CA
proporcionado por el servicio en `DB_SSL_CA`. En Render, estas variables y las credenciales deben
configurarse en **Environment**, no en el repositorio. Usa un host MySQL accesible desde Render;
`127.0.0.1` solo apunta al mismo contenedor.
En XAMPP local, usa `DB_NAME=produccion_mandarina`.
El script de base de datos crea el usuario inicial `admin`; inicia sesión con la contraseña
`password`. Desde **Usuarios** puedes crear cuentas adicionales, incluso otros administradores.
La cuenta inicial es para desarrollo local: cambia su contraseña o desactívala antes de publicar
el sistema fuera de tu equipo.

Desde la carpeta del proyecto, ejecuta:
```bash
npm start
```

Abre **http://localhost:8080**. Esa dirección sirve el frontend; las solicitudes `/api` se
envían internamente a Sails. No es necesario abrir Live Server ni iniciar cada API por separado.

También puedes iniciar todo con Sails solamente: entra en `backend-sails` y ejecuta
`npx sails lift` (o `npm run dev`). Sails sirve el frontend y la API desde
**http://localhost:1337**; no inicies a la vez el modo `npm start` de la raíz, porque ambos modos
usan el puerto de Sails.

El sistema solicita iniciar sesión antes de acceder a sus módulos. Solo un usuario con rol
**Administrador** puede abrir **Usuarios** y crear cuentas Operador, Supervisor o Administrador.
Para producción, configura un valor largo y aleatorio en `SESSION_SECRET` en `backend-sails/.env`.

Si abres el frontend desde XAMPP o Live Server, inicia igualmente `npm start` desde la carpeta
del proyecto: las llamadas del frontend se envían al servicio unificado en `http://localhost:8080`.

Para detener el modo combinado o el modo Sails, presiona `Ctrl+C` en la terminal donde lo iniciaste.

Si una pantalla muestra `PROCEDURE ... does not exist`, no vuelvas a importar a ciegas:
comprueba en phpMyAdmin que la importación y la aplicación usan la misma instancia y base.
Puedes ejecutar:
```sql
SELECT @@hostname AS servidor, @@port AS puerto, DATABASE() AS base_actual;

SELECT ROUTINE_SCHEMA, ROUTINE_NAME
FROM information_schema.ROUTINES
WHERE ROUTINE_NAME = 'sp_dashboard_resumen';
```
La instancia y base deben coincidir con `DB_HOST`, `DB_PORT` y `DB_NAME` en los archivos
`.env` de ambas APIs.

## Módulos
Dashboard, parcelas, variedades, cultivos, labores agrícolas y cosechas.
Los CRUD llaman procedimientos almacenados de MySQL. Las validaciones del navegador son
solo una primera capa; el backend también debe validar y la base de datos aplica restricciones.

## Nota
Este paquete es un punto de partida académico para entorno local. Antes de publicar en hosting,
configura HTTPS, credenciales seguras, CORS restringido, autenticación/autorización y manejo
de errores adecuado.
