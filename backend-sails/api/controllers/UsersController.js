const bcrypt = require('bcryptjs');
const db = require('../services/DatabaseService');

const roles = ['Administrador', 'Supervisor', 'Operador'];
const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

module.exports = {
  listar: async function (req, res) {
    try {
      const users = await db.callProcedure('sp_usuario_listar');
      return res.json(users);
    } catch (error) {
      req._sails.log.error(error);
      return res.serverError({ error: 'No se pudieron cargar los usuarios.' });
    }
  },

  registrar: async function (req, res) {
    const body = req.body || {};
    const nombre = typeof body.nombre_completo === 'string' ? body.nombre_completo.trim() : '';
    const usuario = typeof body.usuario === 'string' ? body.usuario.trim() : '';
    const correo = typeof body.correo === 'string' ? body.correo.trim() : '';
    const password = typeof body.password === 'string' ? body.password : '';
    const rol = body.rol;

    if (!nombre || nombre.length > 120 || !usuario || usuario.length > 60) {
      return res.badRequest({ error: 'Ingresa un nombre (máximo 120 caracteres) y usuario (máximo 60 caracteres).' });
    }
    if (correo && (correo.length > 150 || !emailPattern.test(correo))) {
      return res.badRequest({ error: 'Ingresa un correo electrónico válido.' });
    }
    if (password.length < 8 || Buffer.byteLength(password, 'utf8') > 72) {
      return res.badRequest({ error: 'La contraseña debe tener entre 8 y 72 bytes.' });
    }
    if (!roles.includes(rol)) {
      return res.badRequest({ error: 'Selecciona un rol válido.' });
    }

    try {
      const passwordHash = await bcrypt.hash(password, 12);
      const result = await db.callProcedure('sp_usuario_registrar', [
        nombre,
        usuario,
        correo || null,
        passwordHash,
        rol
      ]);
      return res.status(201).json({
        mensaje: 'Usuario creado correctamente.',
        usuario: result[0] || null
      });
    } catch (error) {
      const message = String(error.message || '').toLowerCase();
      if (error.code === 'ER_DUP_ENTRY' || message.includes('ya existe') || message.includes('ya esta registrado')) {
        return res.status(409).json({ error: 'El usuario o correo ya está registrado.' });
      }
      req._sails.log.error(error);
      return res.serverError({ error: 'No se pudo crear el usuario.' });
    }
  }
};
