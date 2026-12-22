FROM pgvector/pgvector:pg16

# Beim ersten Start mit leerem Datenverzeichnis: Schema anlegen
COPY schema.sql /docker-entrypoint-initdb.d/1_schema.sql

# Bei jedem Start (start.sh): llm_leser zum Login-Nutzer machen, Studiengänge eintragen
COPY leserolle.sh studiengaenge.sql /daten/
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /daten/leserolle.sh /usr/local/bin/start.sh

# Ein eigenes ENTRYPOINT setzt das geerbte CMD zurück, deshalb CMD erneut
ENTRYPOINT ["start.sh"]
CMD ["postgres"]

# Gesund erst, wenn start.sh fertig eingespielt hat
HEALTHCHECK --interval=5s --timeout=3s --retries=20 CMD pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" && test -f /tmp/daten-eingespielt || exit 1
