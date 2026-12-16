module.exports.security = {
  cors: {
    allRoutes: true,
    allowOrigins: [
      'http://localhost',
      'http://127.0.0.1',
      'http://localhost:8080',
      'http://127.0.0.1:8080',
      'http://localhost:5500',
      'http://127.0.0.1:5500'
    ],
    allowCredentials: true
  }
};
