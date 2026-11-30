export const notificationDispatchJob = {
  name: 'notification_dispatch',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('notification_dispatch is disabled in Phase 1 and must not mutate records.');
  },
};
