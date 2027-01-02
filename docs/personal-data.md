# Personal data (KVKK and GDPR)

This page helps the person who installs Evenbeam. It is not legal advice. Evenbeam runs on your computer and sends nothing to its authors, so **you** are the data controller (KVKK: *veri sorumlusu*). Ask a lawyer before you put data of real customers in it.

## What is stored, and how

| Data | Where | Encrypted | Goes away |
|---|---|---|---|
| Username | Database | No | **People > Erase data** changes it to a number |
| Display name | Database | Yes | The same |
| Password | Database | Only an argon2id hash | The same |
| Secret of the two-step sign-in | Database | Yes | When it is turned off |
| Address of a failed sign-in | Audit log | Yes | With the audit log (1 year) |
| Comments | Database | Yes | With the thing that they are about |
| Questions, answers and parameters of runs | Database | Yes | 90 days |
| Rows from production, before they go in a dataset | Database | Yes | 30 days in the archive |
| **Datasets, documents, imported files** | Files in a volume | **No** | 30 days in the archive |
| **Parts of documents, remembered facts of the memory lab** | ChromaDB | **No** | With the document, or after 90 days |
| Prompts, descriptions, workflows | Database | No | 30 days in the archive. Put no personal data in them. |
| Figures of Prometheus | Volume | No | They have the names of agents and services, and no text |
| Traces in MLflow | Database and volume | No | They have no text. `MLFLOW_LOG_TEXT=true` adds it. |
| Backups | `backups/` | Yes | 30 days |

An admin changes the days in **Operate > Settings**. After an update from an older version, nothing is deleted in the first 30 days.

The keys of the encryption are in files next to the database (`secrets/data-keys`). The encryption helps when somebody has only the database or a backup. It does not help when somebody has the whole computer: encrypt its disk.

## Where data goes

| Mode | Where the text of a question goes |
|---|---|
| `local-only` (the default) | Nowhere. The models run on your computer. |
| `allowlist` | To the providers that an admin allowed, for example Groq or Anthropic |
| Langfuse (off by default) | The questions and answers go to the Langfuse server that you name |
| Messages to a channel | The name of the agent, the project, the result and the username of the person who made it. No question, no answer. |

A provider with servers outside Turkey is a transfer abroad (KVKK article 9). With the standard contract, you must tell the authority (KVKK) in [five business days after the signatures](https://www.kvkk.gov.tr/Icerik/8170/Yurt-Disina-Kisisel-Veri-Aktariminda-Kullanilacak-Standart-Sozlesmelerde-Dikkat-Edilmesi-Gereken-Hususlara-Iliskin-Kamuoyu-Duyurusu).

## What a person can ask

| Request | What you do |
|---|---|
| Delete my data (a user of Evenbeam) | Deactivate the account, then **Erase data**. Work in a team stays, with a number in place of the name. |
| Delete my data (a customer in a dataset) | Evenbeam cannot find a person in the rows. Search the dataset, make a version without the rows, and delete the old dataset for good. |
| What do you have about me? | There is no export button. An admin reads the profile, the comments and the audit log of the user. |
| Correct my data | The user changes the display name in the profile. |

A backup still has the deleted data until it is too old (30 days). After a restore, erase the person again.

## Before you use data of real people

1. Is there a legal reason, and do the people know about it (KVKK articles 5 and 10)?
2. Take names, numbers and addresses out of the rows when the test does not need them. Evenbeam does not do this.
3. Keep `local-only`, or sign the contracts with the provider.
4. Turn on the two-step sign-in for admins, and HTTPS.
5. Decide the days that data stays.
6. Know what to do after a leak: tell the authority in [72 hours](https://www.kvkk.gov.tr/Icerik/5362/Veri-Ihlali-Bildirimi) from the time you know it. See [keys.md](keys.md).

## Open points

- Files and ChromaDB are not encrypted by Evenbeam.
- There is no export of all data of one person.
- Evenbeam does not find personal data in a file that you upload.
