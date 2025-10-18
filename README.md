# YggdrasilCloud Docker Runtime

Image Docker de base basée sur FrankenPHP pour les applications Symfony.

## Images disponibles

Ce repository produit l'**image de base de développement** :
- `ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:main` - Image de base avec PHP 8.4, Xdebug, Composer et outils de dev
- `ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1` - Version taguée de l'image de base

Les **images de production** (contenant l'application) sont construites dans les repos d'application (ex: `core`).

## Utilisation

### Développement local

Utilisez cette image comme base pour votre environnement de développement :

```bash
docker run --rm -it \
  -v ./:/app \
  -w /app \
  --user $(id -u):$(id -g) \
  ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:main \
  composer install
```

### Dans un Dockerfile d'application

```dockerfile
FROM ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1 AS base

WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader
COPY . .
```

## Structure

- `images/server/Dockerfile` - Dockerfile multi-stage (base, builder, prod, dev)
- `images/server/Caddyfile` - Configuration Caddy/FrankenPHP
- `images/server/docker/entrypoint.sh` - Script d'entrée pour le développement

## Build local

### Build de l'image de base de développement

```bash
cd images/server
docker build --target dev -t yggdrasilcloud-runtime:local-dev .
```

**Note** : Ce repo construit uniquement l'image de base. Pour construire une image de production complète avec l'application, utilisez le Dockerfile dans le repo de l'application (ex: `core`).

## GitHub Actions

Le workflow `.github/workflows/build.yml` build et pousse automatiquement les images sur GHCR lors des push sur `main` et lors des tags.

### Déclencher manuellement le build

```bash
gh workflow run build.yml
```

## Configuration

### Variables d'environnement

- `APP_ENV` - Environnement (dev/prod)
- `APP_DEBUG` - Mode debug (0/1)
- `SERVER_NAME` - Nom du serveur (par défaut: `:8080`)
- `SERVER_ROOT` - Racine du serveur (par défaut: `/app/public`)
- `GITHUB_TOKEN` - Token GitHub pour Composer (dev uniquement)
- `COMPOSER_AUTH` - Auth JSON pour Composer (dev uniquement)

## License

MIT License - voir [LICENSE](LICENSE)
