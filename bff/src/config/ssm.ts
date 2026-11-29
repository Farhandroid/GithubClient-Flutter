import {
  GetParameterCommand,
  type GetParameterCommandOutput,
} from '@aws-sdk/client-ssm';

export type ParameterReader = {
  send: (command: GetParameterCommand) => Promise<GetParameterCommandOutput>;
};

export async function readTokenFromSsm(
  client: ParameterReader,
  name: string,
): Promise<string> {
  if (!name.startsWith('/')) {
    throw new Error('token_unavailable');
  }

  const result = await client.send(
    new GetParameterCommand({
      Name: name,
      WithDecryption: true,
    }),
  );
  const value = result.Parameter?.Value;
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new Error('token_unavailable');
  }
  return value;
}
