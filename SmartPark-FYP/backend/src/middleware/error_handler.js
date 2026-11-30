import { fail } from './respond.js';

export function errorHandler(error, _req, res, _next) {
  const status = error.statusCode || 500;
  fail(res, status, error.code || 'INTERNAL_ERROR', error.message || 'Unexpected error.');
}
