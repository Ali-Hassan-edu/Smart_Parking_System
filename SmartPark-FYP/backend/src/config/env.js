export function loadConfig(env = process.env) {
  return {
    port: Number(env.PORT || 5000),
    nodeEnv: env.NODE_ENV || 'development',
    mongoUri: env.MONGODB_URI || '',
    jwtSecret: env.JWT_SECRET || '',
    jwtExpiresIn: env.JWT_EXPIRES_IN || '1h',
    corsOrigins: (env.CORS_ORIGINS || 'http://localhost:8080')
      .split(',')
      .map((origin) => origin.trim())
      .filter(Boolean),
    demoMode: env.DEMO_MODE === 'true',
  };
}
