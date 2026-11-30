import { SimulatorService } from './simulator.service.js';
import { notImplemented } from '../middleware/not_implemented.js';

const service = new SimulatorService();

export function simulatorStatus(_req, res) {
  res.status(200).json({ success: true, data: service.status() });
}

export const startSimulator = notImplemented;
export const pauseSimulator = notImplemented;
