# Encrypts the files of a copy, and opens them again. Read by backup.sh.
#
# AES-256 with a random key of this installation. ``sums`` has the hash of
# each encrypted file and a code that only the owner of the key can make, so a
# changed, missing or exchanged file is found before anything is restored.

SEAL_KEY=secrets/data-keys/backup.key

seal_key() {
  [ -s "$SEAL_KEY" ] && return 0
  (umask 077 && mkdir -p "$(dirname "$SEAL_KEY")" && openssl rand -hex 32 > "$SEAL_KEY")
}

# The key is before and after the text, and never an argument of a program:
# every user of a computer can read those.
seal_code() { cat "$SEAL_KEY" "$1" "$SEAL_KEY" | openssl dgst -sha256 -r | cut -c1-64; }

# Encrypts every file of the folder in its place.
seal_folder() {
  seal_key
  : > "$1/sums"
  for file in "$1"/*.dump "$1"/*.tar.gz "$1"/*.name; do
    [ -e "$file" ] || continue
    openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt \
      -pass "file:$SEAL_KEY" -in "$file" -out "$file.enc"
    rm -f "$file"
    echo "$(openssl dgst -sha256 -r "$file.enc" | cut -c1-64) $(basename "$file.enc")" >> "$1/sums"
  done
  seal_code "$1/sums" > "$1/sums.code"
}

# Opens the folder $1 into the empty folder $2. Nothing is written when a file
# is not the one that was saved.
open_folder() {
  if [ ! -s "$SEAL_KEY" ]; then
    echo "$SEAL_KEY is missing. This copy is encrypted and cannot be read without it." >&2
    return 1
  fi
  if [ ! -s "$1/sums" ] || [ "$(seal_code "$1/sums")" != "$(cat "$1/sums.code" 2>/dev/null)" ]; then
    echo "$1 is not a copy of this installation, or somebody changed it." >&2
    return 1
  fi
  while read -r sum name; do
    if [ "$(openssl dgst -sha256 -r "$1/$name" 2>/dev/null | cut -c1-64)" != "$sum" ]; then
      echo "$1/$name is damaged or missing." >&2
      return 1
    fi
  done < "$1/sums"
  while read -r sum name; do
    openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 \
      -pass "file:$SEAL_KEY" -in "$1/$name" -out "$2/${name%.enc}"
  done < "$1/sums"
}

# Deletes the copies that backup.sh made in backups/ more than $1 days ago.
# A folder with another name is not touched.
drop_old_copies() {
  [ "$1" -gt 0 ] || return 0
  for folder in backups/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9]; do
    [ -d "$folder" ] && [ -s "$folder/sums.code" ] || continue
    if [ -n "$(find "$folder" -maxdepth 0 -mtime "+$1")" ]; then
      rm -rf "$folder"
      echo "Deleted $folder: older than $1 days."
    fi
  done
}
