import { SSMClient } from '@aws-sdk/client-ssm';

import { buildDependencies, createHandler } from './app';

export const handler = createHandler(buildDependencies(new SSMClient({})));
