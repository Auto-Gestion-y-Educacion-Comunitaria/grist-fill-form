#! /bin/bash

set -a
source .env
set +a

export GRIST_FILLFORM_CONFIG="${GRIST_FILLFORM_CONFIG:-config.yml}"
export GRIST_FILLFORM_KEY_FILE="${GRIST_FILLFORM_KEY_FILE:-.secrets/flask-key}"
export GRIST_API_KEY_FILE="${GRIST_API_KEY_FILE:-.secrets/api-key}"

for f in "$GRIST_FILLFORM_CONFIG" "$GRIST_FILLFORM_KEY_FILE" "$GRIST_API_KEY_FILE"; do
  if [[ ! -f "$f" ]]; then
    echo "Error: $f does not exist" >&2
    exit 1
  fi
done

cd "$(dirname "$0")"
uv run flask --app=fillform.app run --debug
