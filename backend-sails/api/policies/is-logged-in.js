module.exports = function (req, res, next) {
  if (req.session && req.session.user) {
    return next();
  }
  return res.status(401).json({ error: 'Debes iniciar sesión para continuar.' });
};
