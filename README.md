# YggdrasilCloud Docker Runtime

Image Docker basée sur FrankenPHP pour les applications Symfony.

## Images disponibles

- `ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1` - Version production (par défaut)
- `ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1-dev` - Version développement (avec Xdebug et outils)

## Utilisation

### Développement

```bash
docker run --rm -it \
  -v ./:/app \
  -w /app \
  --user $(id -u):$(id -g) \
  ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1-dev \
  composer install
```

### Production

```bash
docker run --rm -it \
  -p 8080:8080 \
  ghcr.io/yggdrasilcloud/yggdrasilcloud-runtime:0.1
```

## Structure

- `images/server/Dockerfile` - Dockerfile multi-stage (base, builder, prod, dev)
- `images/server/Caddyfile` - Configuration Caddy/FrankenPHP
- `images/server/docker/entrypoint.sh` - Script d'entrée pour le développement

## Build local

### Build de l'image de développement

```bash
cd images/server
docker build --target dev -t yggdrasilcloud-runtime:dev .
```

### Build de l'image de production

```bash
cd images/server
docker build --target prod -t yggdrasilcloud-runtime:prod .
```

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
