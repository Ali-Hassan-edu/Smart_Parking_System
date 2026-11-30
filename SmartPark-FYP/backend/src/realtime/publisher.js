let io = null;

export function bindPublisher(socketServer) {
  io = socketServer;
}

export function publish(facilityId, event, payload) {
  if (!io || !facilityId) {
    return;
  }
  io.to('facility:' + facilityId).emit(event, payload);
}
