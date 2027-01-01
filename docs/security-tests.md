# Security tests of version 1.1

What we tried, how, and what we did not try. The authors did these tests, with an AI assistant. **No independent company tested Evenbeam.**

## Tested

| Topic | How | State |
|---|---|---|
| Who may do what | A test asks each route of the API as 11 kinds of users and keys: no sign-in, other team, viewer, project key and more. A new route without a line in the table fails the test. | Automatic |
| API keys with few rights | Tests: a key cannot make, list or stop keys, and cannot do a sensitive action | Automatic |
| Sign-in | Tests: limit for wrong passwords, also for many at the same time. Two-step sign-in with the example codes of RFC 6238. | Automatic |
| Files | Tests: archives, programs, PDF files with active content, very deep JSON, large files and requests | Automatic |
| Text that gives orders to the model | Ten attack texts are in the SDK. Tests: each text stays between its marks, and a judge counts only after a person compared its answers with their own. Measured with one model: `llama3.2:3b` as a judge was fooled by 0 of 10. **Other models are not measured**: run `python -m evenbeam_sdk.eval.attack_check <model>` for yours. | Automatic, the model by hand |
| GitHub webhook | Tests: wrong signature, the same event two times, mentions and links in a comment | Automatic |
| Audit log | Tests: nobody changes or deletes a new entry, also not with SQL | Automatic, SQLite. By hand on PostgreSQL. |
| Deleted data | Tests: the database, the files and the request to the labs | Automatic, SQLite. By hand on PostgreSQL. |
| Way out of the containers | `make egress-test`, and a connection from inside each container | By hand |
| Closed networks | From a lab: no PostgreSQL, no Valkey, no ChromaDB of others | By hand |
| Known holes in packages | Trivy reads the lock files of the gateway, the UI and the Python image, on each pull request and each week. CodeQL reads the code. | Automatic |
| Keys in git | gitleaks on the whole history of ten repositories | Automatic |
| Licences | [THIRD_PARTY.md](../THIRD_PARTY.md) | By hand |

## Not tested

| Topic | What it means for you |
|---|---|
| A test by an independent security company | Get one before you open Evenbeam to the internet |
| Very high load on purpose (denial of service) | Put a proxy with limits in front |
| Somebody who has the computer itself | Encrypt the disk. The keys are on it. |
| Attacks on the models: stolen weights, poisoned training data | Use models from sources that you trust |
| Each provider outside (Groq, Anthropic and others) | Read their contracts |
| Kubernetes, more than one machine | There is no such setup |

## Warnings

1. The default is for **one computer**. For other computers, use `docker-compose.tls.yml`. Without HTTPS, a password goes over the network as plain text.
2. Turn on the two-step sign-in for every admin (**Operate > Settings**).
3. ChromaDB has known holes without a fix. Only the labs that need it can reach it, and it has no way to the internet. Do not open its port.
4. A model can believe a text that it reads. Look at the answers of an agent that reads documents from other people.
5. Who is in the group `docker` on the computer can read everything.
6. Put `secrets/data-keys/backup.key` in another place. Without it, a backup does not open.

Tell us about a hole in private: [SECURITY.md](https://github.com/evenbeam/.github/blob/main/SECURITY.md).
