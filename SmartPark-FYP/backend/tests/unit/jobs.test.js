import { jobs, startJobs } from '../../src/jobs/job_registry.js';

describe('background jobs', () => {
  test('schedules only the booking expiry job, and only when asked', () => {
    expect(jobs.length).toBe(7);
    expect(jobs.filter((job) => job.enabled).map((job) => job.name)).toEqual(['booking_expiry']);
    expect(startJobs()).toEqual({
      started: [],
      skipped: jobs.map((job) => job.name),
    });
  });
});
