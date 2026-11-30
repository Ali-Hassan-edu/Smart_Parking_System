import { Server } from 'socket.io';
import { loadConfig } from '../config/env.js';
import { authorizeSocket } from './socket_auth.js';
import { bindPublisher } from './publisher.js';

export function attachSocketServer(httpServer) {
  const config = loadConfig();
  const io = new Server(httpServer, {
    cors: { origin: config.corsOrigins },
  });
  io.use(authorizeSocket);
  io.on('connection', (socket) => {
    socket.on('facility.join', (facilityId, ack) => {
      if (typeof facilityId === 'string' && facilityId.length > 0 && facilityId.length < 80) {
        socket.join('facility:' + facilityId);
      }
      if (typeof ack === 'function') {
        ack({ joined: true });
      }
    });
  });
  bindPublisher(io);
  return io;
}
