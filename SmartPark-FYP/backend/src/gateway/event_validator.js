const requiredFields = [
  'eventId',
  'eventType',
  'source',
  'facilityId',
  'deviceId',
  'timestamp',
  'sequence',
  'schemaVersion',
  'payload',
];

export function validateEnvelope(body) {
  const errors = [];
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    return { valid: false, errors: ['body must be an object'] };
  }
  for (const field of requiredFields) {
    if (body[field] === undefined || body[field] === null || body[field] === '') {
      errors.push(field + ' is required');
    }
  }
  if (body.payload !== undefined && (typeof body.payload !== 'object' || body.payload === null || Array.isArray(body.payload))) {
    errors.push('payload must be an object');
  }
  if (body.sequence !== undefined && !Number.isInteger(body.sequence)) {
    errors.push('sequence must be an integer');
  }
  if (typeof body.timestamp === 'string' && Number.isNaN(Date.parse(body.timestamp))) {
    errors.push('timestamp must be an ISO-8601 UTC string');
  }
  return { valid: errors.length === 0, errors };
}
