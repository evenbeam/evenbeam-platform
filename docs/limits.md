# Limits of Evenbeam v1

This page tells what Evenbeam v1 does not do, and what its numbers do not show. Read it before you use the platform for a decision.

## Product limits

| Limit | What it means |
|---|---|
| No single sign-on (SSO) | Users sign in with a username and a password (argon2id), with a code of the phone when it is on, or with an API key. There is no OIDC, SAML or LDAP. An admin makes the users. |
| No live monitoring | The platform tests a version before a release and again each night. It does not watch the traffic of a version in production. You can import traces from Langfuse, OTel or JSONL files into a golden set, but the platform does not collect them. |
| No malware scan | studio-core refuses archives, programs, pickles and PDF files with active content. A PDF is read in its own process, with a limit of time, memory and pages. Evenbeam has no virus scanner. |
| Prompt injection is made harder, not impossible | Text from a document, a dataset or a pull request goes to the model between marks, with the rule that it is data and not an instruction. A model can still follow it. A judge model is never the only check of a gate. Use sources that you trust. |
| No search for personal data | Evenbeam does not find names or numbers in the files that you upload. See [personal-data.md](personal-data.md). |
| Remote models are not fully repeatable | For an Ollama model, a gate records the digest, so a changed model shows. A remote provider (for example Groq) gives no digest: the same model name can give other answers on another day. A gate records the provider and the upstream model name, but the platform cannot prove that the remote model did not change. |
| Fleet tested with the mock model | `make demo FLEET=100` runs 100 agents with gates through the normal API and the run queue, on the mock model. There is no test of 100 or 200 agents with real model inference on one machine. With a real model, the time of a nightly check grows with the number of production versions. |
| One machine | The compose stack runs on one host. There is no high-availability setup and no Kubernetes chart. |
| Two languages | The UI is in English and Turkish. The API messages are in English. |

## Two kinds of numbers

The benchmark numbers of the platform README are of two kinds. Do not mix them.

| Kind | What it measures | Example |
|---|---|---|
| Control plane | The time that the platform adds: the gateway key check, the rate limit, the queue, the HTTP hops, the run engine. It uses the mock model, so the model takes no time. | "Latency that the gateway adds: p50 3.0 ms" |
| Inference | The time and the result of a real model on a given machine. It depends on the model, the quantization, the hardware and the load. | "Gate duration of the chat suite with llama3.2:3b" |

A control-plane number does not tell how fast your model answers. An inference number is true only for the machine, the model and the date that it names.

## Statistical limits of a gate

- A gate needs at least 30 items for a rate and 20 for latency. With fewer items, the verdict is `NOT_ENOUGH_DATA`.
- The comparison with the baseline is a non-inferiority test with a margin. A `PASS` means "not worse than the margin", not "better".
- The verdict is only as good as the golden set. A small or one-sided golden set can pass a weak version.
