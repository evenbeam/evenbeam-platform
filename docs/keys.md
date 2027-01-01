# Change a key or a password

Change a secret when a person who knew it leaves, when it was in a wrong place, or
one time each year. `make keys` makes the first ones. Nothing in this table needs a
new installation.

| Secret | How to change it | Stop |
|---|---|---|
| Key of one service for the gateway | `python3 scripts/gateway_keys.py --rotate rag-lab`, then `docker compose restart gateway`, then `docker compose up -d --force-recreate rag-lab`. The old key works for 24 hours more (`--hours 0`: it stops at once). | No |
| All gateway keys | `python3 scripts/gateway_keys.py --force`, then `make down` and `make up`. Each old key stops. | Short |
| Key of a provider (Groq, Anthropic, ...) | Make a new key at the provider. Enter it in **Operate > Providers**. Delete the old one at the provider. | No |
| Password of a user | The user changes it in the profile. An admin makes a link for a user who forgot it. | No |
| Password of an admin who cannot sign in | `make admin-password NAME=admin`. This also turns off the two-step sign-in of the admin. `secrets/studio.env` has only the first password. | No |
| API key of a person or a project | Make a second key, change your program, stop the first key. Give a key an end when you make it. | No |
| Postgres superuser | `make postgres-password` | No |
| Passwords of Valkey and of the databases | `python3 scripts/stack_secrets.py --force`, `make postgres-password`, then `make down` and `make up`. The passwords of the admin, of Grafana and of the webhook stay: they have their own lines here. | Short |
| Password of Grafana | `docker compose exec grafana grafana cli admin reset-admin-password <new>`, then write it in `secrets/grafana.env`. | No |
| GitHub webhook | Change `GITHUB_WEBHOOK_SECRET` in `secrets/review-lab.env` and in the repository on GitHub, then `docker compose up -d --force-recreate review-lab`. | Events in between fail. GitHub can send them again. |
| GitHub token of the review lab | Make a new fine-grained token, change `GITHUB_TOKEN` in `secrets/review-lab.env`, recreate `review-lab`, delete the old token. | No |
| Key of the backups | Move `secrets/data-keys/backup.key` to a safe place. The next `make backup` makes a new one. An old copy needs the old key. | No |

Two keys have no change command: `studio.key` (names, logs, comments and answers in
the database) and the `secret.key` of the gateway (provider keys). When somebody has
the database or the gateway state **and** its key, treat the data as known. For the
gateway: delete the provider keys at the providers and enter new ones.

## When a secret is out

1. Change it with the table. A key that is out stops **now**: use `--hours 0`.
2. End the sessions: **Operate > People > Sign out everywhere**.
3. Read the audit log and its alerts from the time of the leak (`GET /api/v1/audit/alerts`).
4. In `allowlist` mode, look at the use of the provider at the provider itself.
5. When personal data was open, the 72 hours of KVKK and GDPR start when you know it.
