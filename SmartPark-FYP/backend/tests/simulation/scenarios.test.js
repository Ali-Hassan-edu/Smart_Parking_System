import { runScenario, scenarios } from '../../src/simulator/scenario_registry.js';

describe('scenario registry', () => {
  test('lists the demonstration scenarios without enabling them', () => {
    expect(scenarios).toHaveLength(18);
    expect(scenarios.every((scenario) => scenario.enabled === false)).toBe(true);
  });

  test('running a scenario does not execute it', () => {
    expect(() => runScenario('normal_parking')).toThrow(/not executable/);
  });
});
