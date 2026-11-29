import { GetParameterCommand } from '@aws-sdk/client-ssm';
import { describe, expect, it, vi } from 'vitest';

import { readTokenFromSsm, type ParameterReader } from '../src/config/ssm';

const token = 'ghp_super_secret_token_value';

describe('readTokenFromSsm', () => {
  it('asks SSM to decrypt that one parameter', async () => {
    const send = vi.fn(async (command: GetParameterCommand) => {
      expect(command.input.Name).toBe('/github-client/github-token');
      expect(command.input.WithDecryption).toBe(true);
      return { $metadata: {}, Parameter: { Value: token } };
    });

    await expect(
      readTokenFromSsm(client(send), '/github-client/github-token'),
    ).resolves.toBe(token);
    expect(send).toHaveBeenCalledTimes(1);
  });

  it('refuses a name without a leading slash before calling SSM', async () => {
    const send = vi.fn();
    await expect(readTokenFromSsm(client(send), 'github-token')).rejects.toThrow(
      'token_unavailable',
    );
    expect(send).not.toHaveBeenCalled();
  });

  it('refuses an empty parameter value', async () => {
    const send = vi.fn(async () => ({ $metadata: {}, Parameter: { Value: '  ' } }));
    await expect(
      readTokenFromSsm(client(send), '/github-client/github-token'),
    ).rejects.toThrow('token_unavailable');
  });
});

function client(
  send: ParameterReader['send'],
): ParameterReader {
  return { send };
}
