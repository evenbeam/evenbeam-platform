# MLflow tracking server with the PostgreSQL driver.
# The official image does not include psycopg2, so a postgresql:// backend
# store fails at start with "No module named 'psycopg2'".
FROM ghcr.io/mlflow/mlflow:v3.19.0@sha256:a4d5f76fe30e96644497b5d9ec8956364b73f4a5e6164806df1536926437a056
RUN pip install --no-cache-dir psycopg2-binary==2.9.13
