import { describe, expect, it } from 'vitest';

import { handler } from '../src/index';
import { readJson } from './response';

describe('lambda entry', () => {
  it('answers health without calling AWS', async () => {
    const result = await handler({
      rawPath: '/health',
      requestContext: { http: { method: 'GET' } },
    });

    expect(readJson(result)).toEqual({ status: 'ok' });
  });
});
