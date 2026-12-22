#!/bin/sh
# Spielt bei jedem Start studiengaenge.sql ein, auch in eine bestehende Datenbank (initdb.d läuft nur bei leerer Datenbank).
# Im Hintergrund, damit Postgres per exec der Hauptprozess bleibt und Signale beim Stoppen selbst bekommt.
(
  # Über TCP warten: Bei der Erstinitialisierung lauscht der temporäre Server nur am Socket, so trifft es erst den echten
  until pg_isready -q -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB"; do sleep 1; done
  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /studiengaenge.sql \
    || echo "start.sh: studiengaenge.sql fehlgeschlagen" >&2
  # Immer 0: Postgres hält ein Kind, das mit Fehler endet, sonst für einen abgestürzten Prozess und startet neu
  exit 0
) &

exec docker-entrypoint.sh "$@"
