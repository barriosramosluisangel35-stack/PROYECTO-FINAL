module.exports = function (req, res, next) {
  if (req.session && req.session.user && req.session.user.rol === 'Administrador') {
    return next();
  }
  return res.status(403).json({ error: 'Esta función está disponible solo para administradores.' });
};
