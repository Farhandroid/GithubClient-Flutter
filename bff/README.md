# GitHub client BFF

A public HTTP API that calls GitHub with a token and returns only the fields the Flutter app uses. The token is an SSM SecureString. The Lambda reads it at runtime. It is never in this repo, in a response, or in a log.

The API has no key. A key shipped in the app can be extracted. Protection is the API throttle (1 request per second, burst 5) and input checks. The throttle allows at most 3,600 API requests an hour. A profile request makes two GitHub calls, so a caller that sends only uncached profile requests can still reach about 7,200 GitHub calls an hour, above the token's 5,000. A GitHub 304 for a cached ETag does not count toward that limit. That is a real trade-off: one caller can use the whole throttle, and the app then gets 429 from API Gateway.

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

`samconfig.toml` is committed. It stores the stack name, region, profile, and parameter name. It does not store the token. A later deploy can use:

```bash
sam build && sam deploy --profile github-client
```

`confirm_changeset` is true, so that command still asks before it applies a change. The template is region-agnostic. `ap-northeast-1` comes from `samconfig.toml`.

The stack output `ApiUrl` is the base URL. The app has that URL built in at `lib/core/config/api_config.dart`. After a redeploy that changes the URL, update that constant.

The default parameter name is `/github-client/github-token`. A customer-managed KMS key for that parameter would also need `kms:Decrypt`. This template does not grant that. The AWS-managed SSM key needs no extra permission.

## Operations

Read the Lambda logs:

```bash
aws logs tail /aws/lambda/github-client-bff-bff --follow \
  --profile github-client \
  --region ap-northeast-1
```

A success line has `route`, `status`, and `durationMs`. A profile line also has `login`. A failure line adds `reason` from this set:

| Reason | Meaning |
| --- | --- |
| `invalid_request` | The login or `since` failed validation. GitHub was not called. |
| `not_found` | The path or method is unknown, or GitHub returned 404. |
| `rate_limited` | GitHub rate-limited the token. |
| `token_unavailable` | SSM did not return a token. The parameter name or the value is missing. |
| `internal_error` | An unexpected error was caught. The thrown text is not logged. |
| `github_unauthorized` | GitHub returned 401. The token is rejected, and reading SSM again gave no different token. |
| `github_timeout` | The GitHub call exceeded 8 seconds or was aborted. |
| `github_network` | The connection to GitHub failed. This is not a timeout or an abort. |
| `github_redirect` | GitHub redirected. The redirect was not followed. |
| `github_status` | GitHub returned another status. `githubStatus` is that HTTP status. |
| `github_bad_body` | GitHub returned a body this BFF could not parse. |

The log never includes the token, request headers, or the GitHub response body.

To rotate the token, update the same SSM parameter. The Lambda keeps the old value in memory for up to 5 minutes. If GitHub rejects the old value before then, the Lambda reads SSM again and repeats the request once with the new value. The token expires on 2027-02-27.
