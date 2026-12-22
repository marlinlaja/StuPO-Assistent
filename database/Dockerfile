FROM pgvector/pgvector:pg16

# Beim ersten Start mit leerem Datenverzeichnis: Schema anlegen, llm_leser zum Login-Nutzer machen
COPY schema.sql /docker-entrypoint-initdb.d/1_schema.sql
COPY leserolle.sh /docker-entrypoint-initdb.d/2_leserolle.sh

# Bei jedem Start, auch mit bestehender Datenbank: Studiengänge eintragen (start.sh)
COPY studiengaenge.sql /studiengaenge.sql
COPY start.sh /usr/local/bin/start.sh
ENTRYPOINT ["start.sh"]
# Ein eigenes ENTRYPOINT setzt das geerbte CMD zurück
CMD ["postgres"]

HEALTHCHECK --interval=5s --timeout=3s --retries=20 CMD pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" || exit 1
