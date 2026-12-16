module.exports.policies = {
  '*': 'is-logged-in',
  HealthController: {
    '*': true
  },
  AuthController: {
    login: true
  },
  UsersController: {
    '*': ['is-logged-in', 'is-admin']
  }
};
