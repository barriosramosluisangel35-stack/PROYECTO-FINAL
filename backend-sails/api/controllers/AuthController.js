const bcrypt = require('bcryptjs');
const db = require('../services/DatabaseService');

function publicUser(user) {
  return {
    id_usuario: user.id_usuario,
    nombre_completo: user.nombre_completo,
    usuario: user.usuario,
    correo: user.correo,
    rol: user.rol
  };
}

function saveUserSession(req, user) {
  return new Promise((resolve, reject) => {
    req.session.regenerate(error => {
      if (error) return reject(error);
      req.session.user = publicUser(user);
      req.session.save(saveError => {
        if (saveError) return reject(saveError);
        resolve();
      });
    });
  });
}

module.exports = {
  login: async function (req, res) {
    const body = req.body || {};
    const login = typeof body.login === 'string' ? body.login.trim() : '';
    const password = typeof body.password === 'string' ? body.password : '';

    if (!login || !password) {
      return res.badRequest({ error: 'Ingresa tu usuario o correo y contraseña.' });
    }

    try {
      const users = await db.callProcedure('sp_usuario_login', [login]);
      const user = users[0];
      if (!user) {
        return res.status(401).json({ error: 'Usuario o contraseña incorrectos.' });
      }
      if (user.estado !== 'Activo') {
        return res.status(403).json({ error: 'La cuenta está inactiva o bloqueada. Contacta al administrador.' });
      }

      const hash = String(user.password_hash || '').replace(/^\$2y\$/, '$2b$');
      const validPassword = await bcrypt.compare(password, hash);
      if (!validPassword) {
        const failures = await db.callProcedure('sp_usuario_login_fallido', [user.id_usuario]);
        if (failures[0] && failures[0].estado === 'Bloqueado') {
          return res.status(423).json({ error: 'La cuenta se bloqueó por varios intentos fallidos. Contacta al administrador.' });
        }
        return res.status(401).json({ error: 'Usuario o contraseña incorrectos.' });
      }

      await db.callProcedure('sp_usuario_login_exitoso', [user.id_usuario]);
      await saveUserSession(req, user);
      return res.json({ user: publicUser(user) });
    } catch (error) {
      req._sails.log.error(error);
      return res.serverError({ error: 'No se pudo iniciar sesión. Revisa la conexión con la base de datos.' });
    }
  },

  session: async function (req, res) {
    return res.json({ user: req.session.user });
  },

  logout: async function (req, res) {
    return new Promise(resolve => {
      req.session.destroy(error => {
        if (error) {
          req._sails.log.error(error);
          return resolve(res.serverError({ error: 'No se pudo cerrar la sesión.' }));
        }
        return resolve(res.json({ mensaje: 'Sesión cerrada.' }));
      });
    });
  }
};
