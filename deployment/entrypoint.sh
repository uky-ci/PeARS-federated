#!/bin/bash
# entrypoint.sh

set -e

# Make data directories if they do not exist
mkdir -p /var/lib/pears/data/pod /var/lib/pears/data/userdata /var/lib/pears/data/.captchas

# Extract the languages from the environment variable
echo "PEARS_LANGS: ${PEARS_LANGS}"
IFS=',' read -ra LANGS <<< "${PEARS_LANGS}"

# Loop through each language and install it unless it's 'eng'
for lang in "${LANGS[@]}"; do
  if [ "$lang" != "en" ]; then
    echo "Installing language: $lang"
    python /app/deployment/install-lang.py $lang
    flask pears install-language $lang
  fi
done

if [ ! -d "./migrations/versions" ]; then
  flask db init
fi

flask db upgrade
gunicorn --bind 0.0.0.0:80 --workers 4 --timeout 120 app:app
