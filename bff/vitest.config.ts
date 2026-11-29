import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    environment: 'node',
    coverage: {
      provider: 'v8',
      reporter: ['text', 'text-summary'],
      include: ['src/**/*.ts'],
      // Types only. The compiler erases this file, so it has no lines to cover.
      exclude: ['src/dependencies.ts'],
    },
  },
});
