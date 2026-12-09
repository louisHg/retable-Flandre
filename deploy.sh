#!/bin/bash
#
# Déploiement manuel du site sur Ionos, à la RACINE :
#   https://www.retablesdeflandre.fr/
# (normalement fait par la CI GitHub à chaque push sur main ; ce script est un secours)
# --delete supprime du serveur ce qui n'est pas dans le dépôt, SAUF images/
# (protégé : anciens PDF/photos de la v1 encore liés depuis l'extérieur).
# Pas de --delete-excluded ici : avec l'openrsync de macOS il annule la protection.
#
# Mot de passe : variable d'environnement IONOS_PASSWORD (secret GitHub / export local).
# À défaut, repli sur le deploy.sh de la v1 (checkout local uniquement).
# Aucun identifiant ne doit être écrit en clair dans ce fichier.

set -euo pipefail

REMOTE_USER="u56684116"
REMOTE_HOST="home311546021.1and1-data.host"
REMOTE_DIR="~/html5up-editorial"
LOCAL_DIR="$(cd "$(dirname "$0")" && pwd)/"

PASSWORD="${IONOS_PASSWORD:-}"
if [ -z "$PASSWORD" ] && [ -f "$LOCAL_DIR/../retableFlandre/deploy.sh" ]; then
    PASSWORD="$(sed -n 's/^PASSWORD="\(.*\)"$/\1/p' "$LOCAL_DIR/../retableFlandre/deploy.sh")"
fi
if [ -z "$PASSWORD" ]; then
    echo "Erreur : définir IONOS_PASSWORD (ou disposer du deploy.sh de la v1 à côté)." >&2
    exit 1
fi

echo "Déploiement vers $REMOTE_HOST:$REMOTE_DIR ..."
sshpass -p "$PASSWORD" rsync -avz --progress --delete \
    --filter 'P /images/***' \
    --exclude '.github/' \
    --exclude '.claude/' \
    --exclude 'deploy.bat' \
    --exclude '.git/' \
    --exclude '.idea/' \
    --exclude '.DS_Store' \
    --exclude 'README.md' \
    --exclude 'LICENSE' \
    --exclude 'server.js' \
    --exclude 'start-server.sh' \
    --exclude 'deploy.sh' \
    "$LOCAL_DIR" "$REMOTE_USER@$REMOTE_HOST:$REMOTE_DIR"

echo "Ajustement des permissions..."
sshpass -p "$PASSWORD" ssh "$REMOTE_USER@$REMOTE_HOST" "chmod -R 755 $REMOTE_DIR"

echo "Déploiement terminé : https://www.retablesdeflandre.fr/"
