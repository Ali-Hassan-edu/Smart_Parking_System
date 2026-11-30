export function fail(res, status, code, message, details) {
  const error = { code, message };
  if (details) {
    error.details = details;
  }
  res.status(status).json({ success: false, error });
}
