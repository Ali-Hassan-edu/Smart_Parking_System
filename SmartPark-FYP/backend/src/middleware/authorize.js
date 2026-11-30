import { fail } from './respond.js';

export function authorize(requiredRoles = []) {
  return function allow(req, res, next) {
    if (!req.user) {
      fail(res, 401, 'UNAUTHENTICATED', 'Authentication is required.');
      return;
    }
    if (requiredRoles.length > 0 && !requiredRoles.includes(req.user.role)) {
      fail(res, 403, 'FORBIDDEN', 'This operation is not allowed for the current role.');
      return;
    }
    next();
  };
}
