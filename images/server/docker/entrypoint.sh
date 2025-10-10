#!/usr/bin/env sh
set -e
umask 077

# Configuration Composer
mkdir -p "${COMPOSER_HOME:-/var/www/.composer}"
if [ -n "${COMPOSER_AUTH:-}" ]; then
  echo "${COMPOSER_AUTH}" > "${COMPOSER_HOME}/auth.json"
elif [ -n "${GITHUB_TOKEN:-}" ]; then
  printf '{"github-oauth":{"github.com":"%s"}}' "${GITHUB_TOKEN}" > "${COMPOSER_HOME}/auth.json"
fi

# Déterminer quelle commande va être exécutée
COMMAND="${1:-}"

# Si c'est une commande composer ou php, on la laisse passer sans vérification
if [ "$COMMAND" = "composer" ] || [ "$COMMAND" = "php" ] || [ "$COMMAND" = "bin/console" ] || [ "$COMMAND" = "sh" ] || [ "$COMMAND" = "bash" ]; then
  # Exécuter directement la commande sans vérifications
  exec "$@"
fi

# Pour les autres cas (notamment frankenphp run), vérifier le projet
if [ ! -f /app/composer.json ]; then
  cat << 'EOF'

╔═════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════╗
║                                                   🚀 INITIALISATION REQUISE 🚀                                                          ║
╠═════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════╣
║                                                                                                                                         ║
║  Aucun projet Symfony détecté dans /app                                                                                                 ║
║                                                                                                                                         ║
║  Exécutez les commandes suivantes pour initialiser le projet :                                                                          ║
║                                                                                                                                         ║
║  1. Stopper les services avec Ctrl+c                                                                                                    ║
║                                                                                                                                         ║
║  2. Supprimer le dossier api :                                                                                                          ║
║     rm -rf api                                                                                                                          ║
║                                                                                                                                         ║
║  2. Créer le projet Symfony :                                                                                                           ║
║     docker run --rm -it -v ./:/app -w /app --user $(id -u):$(id -g) ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1 composer create-project symfony/skeleton: api  ║
║                                                                                                                                         ║
║  3. Installer le runtime FrankenPHP :                                                                                                   ║
║     docker run --rm -it -v ./api:/app -w /app --user $(id -u):$(id -g) ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1 composer require runtime/frankenphp-symfony ║
║                                                                                                                                         ║
║  4. Redémarrer les services :                                                                                                           ║
║     docker compose up                                                                                                                   ║
║                                                                                                                                         ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════╝

EOF
  exit 0
fi


# Créer les répertoires nécessaires avec les bonnes permissions
if [ -d /app/var ]; then
  chmod -R 777 /app/var 2>/dev/null || true
fi
if [ -d /app/public ]; then
  chmod -R 755 /app/public 2>/dev/null || true
fi

# Si aucun argument, utiliser la commande par défaut
if [ $# -eq 0 ]; then
  set -- frankenphp run --config /etc/caddy/Caddyfile
fi

exec "$@"