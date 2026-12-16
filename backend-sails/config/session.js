const isProduction = process.env.NODE_ENV === 'production';
const secret = process.env.SESSION_SECRET;

if (isProduction && !secret) {
  throw new Error('SESSION_SECRET debe estar configurado en producción.');
}

module.exports.session = {
  secret: secret || 'mandarina-local-session-secret-change-before-deploy',
  cookie: {
    httpOnly: true,
    sameSite: 'lax',
    secure: isProduction
  }
};
