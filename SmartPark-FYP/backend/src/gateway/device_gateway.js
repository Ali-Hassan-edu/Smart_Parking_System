import { validateEnvelope } from './event_validator.js';
import { processSensorEvent } from './occupancy_processor.js';

export async function receiveDeviceEvent(req, res, next) {
  const error = validateEnvelope(req.body);
  if (!error || error.valid === false) {
    res.status(400).json({ success: false, error });
    return;
  }
  try {
    const result = await processSensorEvent(req.body);
    res.status(202).json({ success: true, data: result });
  } catch (cause) {
    next(cause);
  }
}
