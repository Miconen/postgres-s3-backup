# Use the same Postgres major version as the database (SELECT version();).
# On Railway, set a PG_VERSION variable to override it at build time.
ARG PG_VERSION=16
FROM postgres:${PG_VERSION}-alpine
RUN apk add --no-cache aws-cli
COPY backup.sh /backup.sh
CMD ["/bin/sh", "/backup.sh"]
