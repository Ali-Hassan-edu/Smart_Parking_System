import { fail } from './respond.js';

export function notImplemented(req, res) {
  fail(
    res,
    501,
    'NOT_IMPLEMENTED',
    req.method + ' ' + req.originalUrl + ' is not implemented in Phase 1.',
  );
}
