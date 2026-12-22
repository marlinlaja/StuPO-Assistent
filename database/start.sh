#!/bin/bash
# Startet Postgres wie das Original-Image und spielt danach bei jedem Start leserolle.sh und studiengaenge.sql ein, damit
# neue Studiengänge auch in einer bestehenden Datenbank ankommen (initdb.d läuft nur bei leerem Datenverzeichnis).
# Beide Skripte sind beliebig oft ausführbar. Erst danach meldet der Healthcheck "healthy", die anderen Dienste warten darauf.
# Schlägt ein Skript fehl, stoppt der Container und Docker startet ihn neu; der Fehler steht im Log.

marker=/tmp/daten-eingespielt
rm -f "$marker"

docker-entrypoint.sh "$@" &
pid=$!

# Signale an Postgres weiterreichen (das Image stoppt mit SIGINT = fast shutdown)
trap 'kill -INT "$pid" 2>/dev/null' INT
trap 'kill -TERM "$pid" 2>/dev/null' TERM

# Über TCP warten: Der temporäre Server während der Erstinitialisierung lauscht nur am Socket, so wird erst der echte erkannt
until pg_isready -q -h localhost -U "$POSTGRES_USER" -d "$POSTGRES_DB"; do
  kill -0 "$pid" 2>/dev/null || { wait "$pid"; exit $?; }
  sleep 1
done

if /daten/leserolle.sh \
  && psql -v ON_ERROR_STOP=1 -q --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f /daten/studiengaenge.sql; then
  touch "$marker"
  echo "start.sh: leserolle.sh und studiengaenge.sql eingespielt"
else
  echo "start.sh: Einspielen fehlgeschlagen, Container wird gestoppt" >&2
  kill -INT "$pid"
  wait "$pid"
  exit 1
fi

# Bis Postgres endet; ein Signal unterbricht wait nur, deshalb erneut warten, bis der Prozess wirklich weg ist
status=0
while kill -0 "$pid" 2>/dev/null; do
  wait "$pid"
  status=$?
done
exit "$status"
