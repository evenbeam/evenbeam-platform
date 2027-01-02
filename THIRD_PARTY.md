# Third-party software

Evenbeam is Apache-2.0. The images also contain or start the software below. Each package keeps its own licence; its text is in the package.

## Points to know

| Software | Licence | How Evenbeam uses it |
|---|---|---|
| pylint | GPL-2.0-or-later | The review lab starts it as a separate program. No Evenbeam code imports it. |
| astroid | LGPL-2.1-or-later | A library of pylint, not changed. |
| psycopg2 | LGPL | In the MLflow container only, not changed. |
| certifi, orjson, meteorjson, tqdm, lightningcss | MPL-2.0, some with MIT or Apache-2.0 | Not changed. |
| Grafana | AGPL-3.0 | The official image, not changed, in its own container. |
| Inter, JetBrains Mono | OFL-1.1 | Fonts of the UI. |
| caniuse-lite | CC-BY-4.0 | Only when the UI is built. |

## Other containers

| Image | Licence |
|---|---|
| Ollama | MIT |
| ChromaDB | Apache-2.0 |
| MLflow | Apache-2.0 |
| PostgreSQL | PostgreSQL |
| Valkey | BSD-3-Clause |
| Prometheus | Apache-2.0 |
| nginx | BSD-2-Clause |
| Caddy (only with HTTPS) | Apache-2.0 |

The packages of the UI are MIT, ISC, BSD, 0BSD, BlueOak-1.0.0 or Apache-2.0, except the ones above.

## Packages of the Python image

| Package | Version | Licence |
|---|---|---|
| aiohappyeyeballs | 2.7.1 | Python Software Foundation License |
| aiohttp | 3.14.5 | Apache-2.0 AND MIT |
| aiohttp-retry | 2.9.1 | MIT License |
| aiosignal | 1.4.0 | Apache Software License |
| aiosqlite | 0.22.1 | MIT License |
| alembic | 1.20.1 | MIT |
| amqp | 5.4.2 | BSD License |
| annotated-doc | 0.0.7 | MIT |
| annotated-types | 0.8.0 | MIT |
| anyio | 4.16.0 | MIT |
| argon2-cffi | 25.1.0 | MIT |
| argon2-cffi-bindings | 26.2.0 | MIT |
| asgiref | 3.14.0 | BSD-3-Clause |
| astroid | 4.4.2 | LGPL-2.1-or-later |
| async-timeout | 5.0.1 | Apache Software License |
| asyncpg | 0.32.0 | Apache-2.0 |
| attrs | 26.1.0 | MIT |
| backoff | 2.2.1 | MIT License |
| bandit | 1.9.4 | Apache-2.0 |
| bcrypt | 5.1.0 | Apache-2.0 |
| billiard | 4.3.2 | BSD License |
| build | 1.6.1 | MIT |
| cachetools | 8.0.5 | MIT |
| celery | 5.7.0 | BSD-3-Clause |
| certifi | 2026.11.20 | Mozilla Public License 2.0 (MPL 2.0) |
| cffi | 2.1.1 | MIT-0 |
| charset-normalizer | 3.5.3 | MIT |
| chroma-hnswlib | 0.7.3 | Apache-2.0 (from its repository) |
| chromadb | 0.5.3 | Apache Software License |
| click | 8.5.1 | BSD-3-Clause |
| click-didyoumean | 0.3.1 | MIT License |
| click-plugins | 1.1.1.2 | BSD License |
| click-repl | 0.4.1 | MIT |
| cloudpickle | 3.1.3 | BSD-3-Clause |
| cryptography | 51.0.1 | Apache-2.0 OR BSD-3-Clause |
| databricks-sdk | 0.180.0 | Apache Software License |
| dill | 0.4.1 | BSD License |
| distro | 1.9.0 | Apache Software License |
| durationpy | 0.12 | MIT |
| fastapi | 0.168.5 | MIT |
| filelock | 4.7.0 | MIT |
| flatbuffers | 26.12.11 | Apache 2.0 |
| frozenlist | 1.8.0 | Apache-2.0 |
| fsspec | 2026.9.0 | BSD-3-Clause |
| gitdb | 4.0.12 | BSD License |
| GitPython | 3.2.1 | BSD-3-Clause |
| google-auth | 2.63.7 | Apache Software License |
| googleapis-common-protos | 1.76.0 | Apache-2.0 |
| greenlet | 3.5.6 | MIT AND PSF-2.0 |
| grpcio | 1.86.1 | Apache-2.0 |
| h11 | 0.16.0 | MIT License |
| hf-xet | 1.8.2 | Apache-2.0 |
| httpcore | 1.0.9 | BSD-3-Clause |
| httpcore2 | 2.18.2 | BSD-3-Clause |
| httptools | 0.9.0 | MIT |
| httpx | 0.29.0 | BSD-3-Clause |
| httpx2 | 2.18.2 | BSD-3-Clause |
| huggingface_hub | 2.8.0 | Apache Software License |
| idna | 3.22 | BSD-3-Clause |
| importlib_resources | 7.1.0 | Apache-2.0 |
| isort | 9.0.2 | MIT |
| Jinja2 | 3.1.6 | BSD License |
| jsonpatch | 1.49 | BSD-3-Clause |
| jsonpointer | 3.13 | BSD-3-Clause |
| jsonschema | 4.26.0 | MIT |
| jsonschema-specifications | 2025.9.1 | MIT |
| kombu | 5.7.0 | BSD-3-Clause |
| kubernetes | 37.0.3 | Apache-2.0 |
| langchain-core | 1.9.6 | MIT License |
| langchain-ollama | 1.2.0 | MIT License |
| langchain-protocol | 0.0.22 | MIT License |
| langchain-text-splitters | 1.2.0 | MIT License |
| langfuse | 5.3.0 | MIT |
| langgraph | 1.3.6 | MIT |
| langgraph-checkpoint | 4.4.2 | MIT |
| langgraph-prebuilt | 1.2.0 | MIT |
| langgraph-sdk | 0.4.17 | MIT |
| langsmith | 0.18.3 | MIT |
| Mako | 1.4.3 | MIT |
| markdown-it-py | 4.4.0 | MIT License |
| MarkupSafe | 3.0.4 | BSD-3-Clause |
| mccabe | 0.7.0 | MIT License |
| mdurl | 0.1.2 | MIT License |
| meteorjson | 3.13.0 | MPL-2.0 AND (Apache-2.0 OR MIT) |
| mlflow-skinny | 3.19.0 | Apache Software License |
| mmh3 | 5.3.2 | MIT License |
| monotonic | 1.6 | Apache Software License |
| multidict | 7.3.0 | Apache-2.0 |
| mypy_extensions | 1.2.0 | MIT |
| numpy | 1.26.4 | BSD License |
| oauthlib | 4.0.1 | BSD-3-Clause |
| ollama | 0.6.5 | MIT |
| onnxruntime | 1.32.0 | MIT License |
| opentelemetry-api | 1.46.2 | Apache-2.0 |
| opentelemetry-exporter-http-transport | 0.67b2 | Apache-2.0 |
| opentelemetry-exporter-otlp-common | 0.67b2 | Apache-2.0 |
| opentelemetry-exporter-otlp-proto-common | 1.46.2 | Apache-2.0 |
| opentelemetry-exporter-otlp-proto-grpc | 1.46.2 | Apache-2.0 |
| opentelemetry-exporter-otlp-proto-http | 1.46.2 | Apache-2.0 |
| opentelemetry-instrumentation | 0.67b2 | Apache-2.0 |
| opentelemetry-instrumentation-asgi | 0.67b2 | Apache-2.0 |
| opentelemetry-instrumentation-fastapi | 0.67b2 | Apache-2.0 |
| opentelemetry-proto | 1.46.2 | Apache-2.0 |
| opentelemetry-sdk | 1.46.2 | Apache-2.0 |
| opentelemetry-semantic-conventions | 0.67b2 | Apache-2.0 |
| opentelemetry-util-http | 0.67b2 | Apache-2.0 |
| orjson | 3.13.0 | MPL-2.0 AND (Apache-2.0 OR MIT) |
| ormsgpack | 1.13.1 | Apache-2.0 OR MIT |
| overrides | 7.7.0 | Apache License, Version 2.0 |
| packaging | 26.4 | Apache-2.0 OR BSD-2-Clause |
| platformdirs | 4.16.0 | MIT |
| posthog | 2.5.0 | MIT License |
| prometheus-fastapi-instrumentator | 8.1.1 | ISC |
| prometheus_client | 0.27.0 | Apache-2.0 AND BSD-2-Clause |
| prompt_toolkit | 3.0.53 | BSD License |
| propcache | 0.5.4 | Apache-2.0 |
| protobuf | 7.37.1 | BSD-3-Clause |
| pyasn1 | 0.6.5 | BSD-2-Clause |
| pyasn1_modules | 0.4.2 | BSD License |
| pycparser | 3.12 | BSD-3-Clause |
| pydantic | 2.14.4 | MIT |
| pydantic_core | 2.50.5 | MIT |
| Pygments | 2.21.1 | BSD-2-Clause |
| pylint | 4.2.1 | GPL-2.0-or-later |
| pypdf | 7.4.2 | BSD-3-Clause |
| PyPika | 0.51.1 | Apache Software License |
| pyproject_hooks | 1.3.3 | MIT |
| python-dateutil | 2.9.0.post0 | BSD License, Apache Software License |
| python-dotenv | 1.2.4 | BSD-3-Clause |
| python-multipart | 0.0.37 | Apache-2.0 |
| PyYAML | 6.0.5 | MIT License |
| redis | 8.2.1 | MIT |
| referencing | 0.37.0 | MIT |
| regex | 2026.12.23 | Apache-2.0 AND CNRI-Python |
| requests | 2.34.2 | Apache Software License |
| requests-oauthlib | 2.0.0 | BSD License |
| requests-toolbelt | 1.0.0 | Apache Software License |
| rich | 15.0.0 | MIT License |
| rpds-py | 2026.9.1 | MIT |
| scipy | 1.17.1 | BSD License |
| shellingham | 1.5.4 | ISC License (ISCL) |
| six | 1.17.0 | MIT License |
| smmap | 5.0.3 | BSD License |
| sniffio | 1.3.1 | MIT License, Apache Software License |
| SQLAlchemy | 2.1.10 | MIT |
| sqlparse | 0.6.1 | BSD License |
| starlette | 1.11.2 | BSD-3-Clause |
| stevedore | 5.10.0 | Apache-2.0 |
| tenacity | 9.2.1 | Apache-2.0 |
| tokenizers | 0.23.3 | Apache Software License |
| tomlkit | 0.15.3 | MIT |
| tqdm | 4.70.2 | MPL-2.0 AND MIT |
| truststore | 0.10.5 | MIT |
| typer | 0.29.5 | MIT |
| typing-inspection | 0.4.5 | MIT |
| typing_extensions | 4.16.0 | PSF-2.0 |
| tzlocal | 5.4.5 | MIT |
| urllib3 | 2.8.1 | MIT |
| uuid_utils | 1.3.0 | BSD-3-Clause |
| uvicorn | 0.58.0 | BSD-3-Clause |
| uvloop | 0.24.0 | Apache Software License, MIT License |
| vine | 5.1.0 | BSD License |
| watchfiles | 1.3.0 | MIT License |
| wcwidth | 0.9.6 | MIT License |
| websocket-client | 1.9.2 | Apache-2.0 |
| websockets | 17.4 | BSD-3-Clause |
| wrapt | 2.5.2 | BSD-2-Clause |
| xxhash | 4.1.0 | BSD-2-Clause |
| yarl | 1.25.1 | Apache-2.0 |
| zstandard | 0.26.0 | BSD-3-Clause |
