import mongoose from 'mongoose';

mongoose.set('bufferCommands', false);

export function databaseStatus() {
  const connected = mongoose.connection.readyState === 1;
  const topology = mongoose.connection.client?.topology?.description?.type || 'unavailable';
  return {
    connected,
    state: connected ? 'connected' : 'not-connected',
    topology: connected ? topology : 'unavailable',
  };
}

export async function connectDatabase(uri) {
  if (!uri) {
    return { connected: false, reason: 'MONGODB_URI is empty', topology: 'unavailable' };
  }
  try {
    await mongoose.connect(uri, { serverSelectionTimeoutMS: 1500 });
    await Promise.all(mongoose.modelNames().map((name) => mongoose.model(name).createIndexes()));
    const status = databaseStatus();
    return { connected: true, topology: status.topology };
  } catch (error) {
    return { connected: false, reason: error.message, topology: 'unavailable' };
  }
}
