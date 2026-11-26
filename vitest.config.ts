import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    environment: 'node',
    include: ['test/**/*.test.ts'],
    reporters: process.env.CI ? ['default', 'junit'] : ['default'],
    outputFile: { junit: 'reports/junit.xml' },
    coverage: {
      provider: 'v8',
      include: ['src/**/*.ts'],
      // main.ts (composition root) y el bootstrap de OTel se validan con el smoke test del contenedor.
      exclude: ['src/main.ts', 'src/infrastructure/observability/telemetry.ts'],
      reporter: ['text', 'lcov', 'cobertura'],
      reportsDirectory: 'coverage',
      thresholds: { lines: 85, functions: 85, branches: 80, statements: 85 },
    },
  },
});
