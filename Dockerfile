FROM wordpress:latest

WORKDIR /var/www/html

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD curl -f http://localhost:80/ || exit 1
