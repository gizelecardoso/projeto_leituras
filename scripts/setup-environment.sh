#!/bin/bash

set -euo pipefail

cd /opt/leitura

AWS_REGION="eu-west-1"
PARAMETER_PATH="/leitura/production"

umask 077

echo "Retrieving production secrets..."

get_parameter() {
  aws ssm get-parameter \
    --name "${PARAMETER_PATH}/$1" \
    --with-decryption \
    --query "Parameter.Value" \
    --output text \
    --region "$AWS_REGION"
}

SECRET_KEY_BASE=$(get_parameter SECRET_KEY_BASE)
DATABASE_PASSWORD=$(get_parameter DATABASE_PASSWORD)

echo "Generating production environment file..."

cat > .env.production <<EOF
APP_IMAGE=${APP_IMAGE:?required}
APP_DOMAIN=${APP_DOMAIN:?required}
RAILS_FORCE_SSL=${RAILS_FORCE_SSL:-false}

SECRET_KEY_BASE=${SECRET_KEY_BASE}

DATABASE_NAME=projeto_leitura
DATABASE_USER=leitura
DATABASE_PASSWORD=${DATABASE_PASSWORD}
EOF

chmod 600 .env.production

echo "Production environment configured successfully."
