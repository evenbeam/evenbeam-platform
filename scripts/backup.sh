#!/usr/bin/env sh
# Copy the data of the stack to a folder, or put a copy back.
#
# Usage: scripts/backup.sh save [folder]     default: backups/<date>
#        scripts/backup.sh restore <folder>
#        scripts/backup.sh open <folder> <new folder>   a readable copy
#
# A copy has the two databases (studio, mlflow), the uploaded files and what
# the labs remember. The providers, their keys and the models that an admin
# added in the app go to secrets/data-keys/ too.
# secrets/ and gateway/keys/ are not in it: keep them in a safe place, a
# restore on another computer needs them. The key that opens the names, logs
# and comments goes to secrets/data-keys/, never into the copy: who gets only
# the copy cannot read them. The copy itself is encrypted too, with
# secrets/data-keys/backup.key.
#
# BACKUP_DAYS (30): older copies in backups/ are deleted after a new one; 0: never.
set -eu
. "$(dirname "$0")/sealed_copy.sh"

# Reads the files in the container that holds the volume.
files() { docker compose run --rm --no-deps -T --entrypoint tar studio-core "$@"; }
# Writes the files back. The folder belongs to the user of the services, so
# tar needs FOWNER to set its time; only this container gets it.
put_files() { docker compose run --rm --no-deps -T --cap-add FOWNER --entrypoint tar studio-core "$@"; }
# Writes the key as the user of the services: a key of root is closed to them.
put_key() { docker compose run --rm --no-deps -T --user evenbeam --entrypoint tar studio-core "$@"; }
database() { docker compose exec -T postgres "$@"; }

# The key file of studio-core, relative to the uploads.
KEY=.secrets/studio.key
KEYS=secrets/data-keys

save_key() {
  files -cf - -C /data/uploads .secrets 2>/dev/null | tar -xOf - "$KEY" > "$1/key" 2>/dev/null || true
  if [ ! -s "$1/key" ]; then
    rm -f "$1/key"
    return 0
  fi
  name=$(sha256sum "$1/key" | cut -c1-12)
  (umask 077 && mkdir -p "$KEYS" && cat "$1/key" > "$KEYS/$name.key")
  rm -f "$1/key"
  echo "$name" > "$1/key.name"
}

restore_key() {
  [ -s "$1/key.name" ] || return 0
  key="$KEYS/$(cat "$1/key.name").key"
  work=$(mktemp -d)
  mkdir -p "$work/.secrets"
  (umask 077 && cat "$key" > "$work/$KEY")
  tar -cf - -C "$work" .secrets | put_key -xf - -C /data/uploads
  rm -rf "$work"
}

# The stores outside the database: what the labs remember, and the providers,
# keys and models that an admin added in the app.
LAB_VOLUMES="promptops_data memory_data chroma_data"

# The real name of a volume of this stack; nothing when it does not exist.
volume_of() {
  docker volume ls -q \
    --filter "label=com.docker.compose.project=$(docker compose config --format json | sed -n 's/^  "name": "\(.*\)",*$/\1/p')" \
    --filter "label=com.docker.compose.volume=$1" | head -n 1
}

# tar with one volume, as root: the files keep their owners.
volume_tar() {
  volume="$1"
  shift
  docker run --rm -i --network none --user 0 --entrypoint tar -v "$volume:/volume" "$(docker compose config --images studio-core | head -n 1)" "$@"
}

# Its services stand still for the seconds of the copy, so no file is half written.
save_volume() {
  volume=$(volume_of "$1")
  [ -n "$volume" ] || return 0
  users=$(docker ps -q --filter "volume=$volume" --filter status=running)
  [ -z "$users" ] || docker pause $users > /dev/null
  copied=0
  volume_tar "$volume" -czf - -C /volume . > "$2" || copied=1
  [ -z "$users" ] || docker unpause $users > /dev/null
  return "$copied"
}

restore_volume() {
  [ -s "$2" ] || return 0
  docker compose create gateway > /dev/null 2>&1 || true
  volume=$(volume_of "$1")
  if [ -z "$volume" ]; then
    echo "$1 is not in this stack: its copy stays in $2." >&2
    return 0
  fi
  users=$(docker ps -q --filter "volume=$volume" --filter status=running)
  [ -z "$users" ] || docker stop $users > /dev/null
  volume_tar "$volume" -xzpf - -C /volume < "$2"
}

start_postgres() {
  docker compose up -d postgres
  tries=0
  # Over TCP: a new volume answers only on the socket until it has its databases.
  until database pg_isready -q -h 127.0.0.1 -U mlflow; do
    tries=$((tries + 1))
    [ "$tries" -lt 60 ] || { echo "Postgres does not answer." >&2; exit 1; }
    sleep 1
  done
  roles
}

# The roles and the studio database; the tables of an old copy get their owner.
roles() { docker compose run --rm -T postgres-roles > /dev/null; }

save() {
  folder="$1"
  if [ -e "$folder" ]; then
    echo "$folder exists already. Give another folder." >&2
    exit 1
  fi
  start_postgres
  part="$folder.part"
  mkdir -p "$part"
  chmod 700 "$part"
  for name in studio mlflow; do
    database pg_dump -U mlflow -Fc "$name" > "$part/$name.dump"
  done
  files -czf - -C /data/uploads --exclude=./.secrets . > "$part/uploads.tar.gz"
  save_key "$part"
  for name in $LAB_VOLUMES; do
    save_volume "$name" "$part/$name.tar.gz"
  done
  # It has the keys of the providers, so it goes next to the other secrets.
  (umask 077 && mkdir -p "$KEYS" && save_volume gateway_state "$KEYS/new.gateway")
  if [ -s "$KEYS/new.gateway" ]; then
    gateway=$(sha256sum "$KEYS/new.gateway" | cut -c1-12)
    mv "$KEYS/new.gateway" "$KEYS/$gateway.gateway.tar.gz"
    echo "$gateway" > "$part/gateway.name"
  fi
  seal_folder "$part"
  # The folder gets its name only when every file is complete.
  mv "$part" "$folder"
  drop_old_copies "${BACKUP_DAYS:-30}"
  echo "Saved in $folder. Also keep secrets/ and gateway/keys/ in a safe place."
}

restore() {
  folder="$1"
  # A copy of an older release is not encrypted.
  if [ -e "$folder/sums" ] || [ -e "$folder/studio.dump.enc" ]; then
    opened=$(mktemp -d)
    trap 'rm -rf "$opened"' EXIT
    trap 'exit 1' INT TERM
    open_folder "$folder" "$opened" || { echo "Nothing was changed." >&2; exit 1; }
    folder="$opened"
  fi
  for name in studio.dump mlflow.dump uploads.tar.gz; do
    if [ ! -s "$folder/$name" ]; then
      echo "$folder/$name is missing or empty. Nothing was changed." >&2
      exit 1
    fi
  done
  if [ -s "$folder/key.name" ] && [ ! -s "$KEYS/$(cat "$folder/key.name").key" ]; then
    echo "$KEYS/$(cat "$folder/key.name").key is missing. Without it the names, logs and comments of this copy cannot be read. Nothing was changed." >&2
    exit 1
  fi
  if [ -s "$folder/gateway.name" ] && [ ! -s "$KEYS/$(cat "$folder/gateway.name").gateway.tar.gz" ]; then
    echo "$KEYS/$(cat "$folder/gateway.name").gateway.tar.gz is missing. It has the providers and their keys. Nothing was changed." >&2
    exit 1
  fi
  if [ "${CONFIRM:-}" != "yes" ]; then
    printf 'This replaces the agents, gates, users and files of this stack with %s.\nType "restore" to go on: ' "$1"
    read -r answer
    [ "$answer" = "restore" ] || { echo "Nothing was changed."; exit 1; }
  fi
  # Nothing may write while the data changes.
  COMPOSE_PROFILES=mlflow docker compose stop studio-core studio-worker studio-beat mlflow
  start_postgres
  for name in studio mlflow; do
    database pg_restore -U mlflow --clean --if-exists --single-transaction --exit-on-error -d "$name" < "$folder/$name.dump"
  done
  roles
  put_files -xzf - -C /data/uploads < "$folder/uploads.tar.gz"
  restore_key "$folder"
  for name in $LAB_VOLUMES; do
    restore_volume "$name" "$folder/$name.tar.gz"
  done
  if [ -s "$folder/gateway.name" ]; then
    restore_volume gateway_state "$KEYS/$(cat "$folder/gateway.name").gateway.tar.gz"
  fi
  echo "Restored from $1. Start the stack: make up"
}

case "${1:-}" in
  save) save "${2:-backups/$(date +%Y-%m-%d-%H%M%S)}" ;;
  restore)
    [ -n "${2:-}" ] || { echo "Usage: scripts/backup.sh restore <folder>" >&2; exit 2; }
    restore "$2"
    ;;
  open)
    # For a version before 1.1: it cannot read an encrypted copy.
    [ -n "${3:-}" ] && [ ! -e "$3" ] || { echo "Usage: scripts/backup.sh open <folder> <new folder>" >&2; exit 2; }
    (umask 077 && mkdir -p "$3")
    open_folder "$2" "$3" || { rmdir "$3"; exit 1; }
    echo "$3 is readable for everybody who gets it. Delete it after use."
    ;;
  *) echo "Usage: scripts/backup.sh save [folder] | restore <folder> | open <folder> <new folder>" >&2; exit 2 ;;
esac
