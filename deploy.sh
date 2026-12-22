#!/bin/bash
# Deploy TubeTamer via Docker
# Usage: ./deploy.sh [TARGET] [REMOTE_PATH]

set -e

CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

TARGET="${1:?Usage: $0 <user@host> [remote_path]}"
REMOTE_PATH="${2:-/opt/tubetamer}"

if [[ "$1" == "--help" ]] || [[ "$1" == "-h" ]]; then
    echo "Usage: $0 [TARGET] [REMOTE_PATH]"
    echo ""
    echo "Arguments:"
    echo "  TARGET       SSH target (e.g. user@myserver)"
    echo "  REMOTE_PATH  Deployment path (default: /opt/tubetamer)"
    exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMP_TAR="/tmp/tubetamer.tar"

echo -e "${CYAN}=== Deploying TubeTamer to $TARGET ===${NC}"

echo -e "${YELLOW}Creating archive...${NC}"
cd "$SCRIPT_DIR"
tar -cf "$TEMP_TAR" \
    --exclude='__pycache__' \
    --exclude='*.pyc' \
    --exclude='.env' \
    --exclude='*.log' \
    --exclude='deploy*.sh' \
    --exclude='config.yaml' \
    --exclude='./.git' \
    --exclude='./db' \
    --exclude='./android-tv' \
    .

echo -e "${YELLOW}Uploading and deploying...${NC}"
scp "$TEMP_TAR" "${TARGET}:/tmp/tubetamer.tar"

ssh "$TARGET" <<EOF
set -e
mkdir -p $REMOTE_PATH
cd $REMOTE_PATH
tar -xf /tmp/tubetamer.tar
rm /tmp/tubetamer.tar
# Older versions of this script uploaded android-tv/ with the APK signing key
rm -rf ./android-tv
[ ! -f config.yaml ] && cp config.example.yaml config.yaml && echo 'Created config.yaml - edit with your tokens!'
docker compose build
docker compose up -d
docker image prune -f
docker compose ps
EOF

rm -f "$TEMP_TAR"

echo ""
echo -e "${GREEN}=== Deployment complete! ===${NC}"
echo ""
echo "Next: ssh $TARGET 'nano $REMOTE_PATH/config.yaml'"
echo "Logs: ssh $TARGET 'docker logs -f tubetamer'"
