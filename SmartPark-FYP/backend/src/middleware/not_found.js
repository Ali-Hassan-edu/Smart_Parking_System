import { fail } from './respond.js';

export function notFound(req, res) {
  fail(res, 404, 'NOT_FOUND', 'No route matches ' + req.method + ' ' + req.originalUrl + '.');
}
