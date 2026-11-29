# GitHub client BFF

A public HTTP API that calls GitHub with a token and returns only the fields the Flutter app uses. The token is an SSM SecureString. The Lambda reads it at runtime. It is never in this repo, in a response, or in a log.

The API has no key. A key shipped in the app can be extracted. Protection is the API throttle (5 requests per second, burst 10) and input checks. That is a real trade-off: anyone who can reach the URL can use the token's GitHub quota up to the throttle.

## Endpoints

All responses are JSON with `Cache-Control: no-store`.

| Method and path | Success body |
| --- | --- |
| `GET /health` | `{"status":"ok"}` |
| `GET /users?since=<int>` | `{"users":[{"id","login","avatar_url"}],"next_since": int or null}` |
| `GET /users/{login}/profile` | `{"profile":{...},"repositories":[...]}` |

`since` may be omitted. That is the first page. An invalid `since` or login is `400 {"error":"invalid_request"}`.

The profile call asks GitHub for the user and for up to 100 repositories (`per_page=100&sort=updated`) at the same time.

## Local checks

From this directory. These commands do not deploy anything. `esbuild` is a production dependency because `sam build` installs production dependencies only, then runs that binary. The deployed artifact is the bundle, not the `esbuild` package.

```bash
npm ci
npm run lint
npm run typecheck
npm test
sam validate --lint
sam build
```

Lambda runs on Node.js 22. CI uses Node.js 22 as well.

## Deploy

Create the SecureString first, then build and deploy. Run these yourself. This repository's checks never call AWS.

```bash
aws ssm put-parameter \
  --name /github-client/github-token \
  --type SecureString \
  --value 'YOUR_GITHUB_TOKEN' \
  --profile github-client \
  --region ap-northeast-1

sam build
sam deploy --guided --profile github-client --region ap-northeast-1
```

`sam deploy --guided` writes `samconfig.toml` next to the template. That file stays out of git. The template is region-agnostic. `ap-northeast-1` is only the region you pass to the deploy command.

The stack output `ApiUrl` is the base URL. The app reads it from `env/bff.json` as `BFF_BASE_URL`.

The default parameter name is `/github-client/github-token`. A customer-managed KMS key for that parameter would also need `kms:Decrypt`. This template does not grant that. The AWS-managed SSM key needs no extra permission.
