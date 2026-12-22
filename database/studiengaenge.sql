-- Studiengänge und Prüfungsordnungen, die der Crawler lädt (geprüft gegen das Archiv und RWTHonline im Dezember 2026).
--
-- Läuft bei jedem Start des Datenbank-Containers (start.sh), auch bei einer bestehenden Datenbank: Neue Einträge hier
-- kommen mit "docker compose up --build" an. Beliebig oft ausführbar: Was schon da ist (gleicher Studiengang bzw. gleiche PO),
-- bleibt unverändert; Änderungen an bestehenden Filtern müssen deshalb per UPDATE in die Datenbank.
-- Der Crawler lädt die Dokumente beim nächsten Lauf (einmal am Tag oder nach einem Neustart des Dienstes).
--
-- Filter (siehe Kommentare in schema.sql): filter_po trifft alle Gesamtfassungen genau einer Ordnung; das Datum der Ordnung
-- steht im Titel, z. B. (10/2011 s). "s)" trennt die neu gefasste von der ursprünglichen Ordnung gleichen Datums, Wörter mit
-- "-" davor schließen gleichnamige Ordnungen aus (Lehramt, Wirtschaftsingenieurwesen, Orientierungssemester).




-- --- Studiengänge ---

INSERT INTO studiengang (name, abschluss) VALUES
  ('Informatik', 'B.Sc.'),
  ('Informatik', 'M.Sc.'),
  ('Maschinenbau', 'B.Sc.'),
  ('Elektrotechnik und Informationstechnik', 'B.Sc.'),
  ('Wirtschaftsingenieurwesen Maschinenbau', 'B.Sc.'),
  ('Wirtschaftsingenieurwesen Maschinenbau', 'M.Sc.'),
  ('Bauingenieurwesen', 'B.Sc.'),
  ('Bauingenieurwesen', 'M.Sc.'),
  ('Architektur', 'B.Sc.'),
  ('Architektur', 'M.Sc.'),
  ('Betriebswirtschaftslehre', 'B.Sc.'),
  ('Betriebswirtschaftslehre', 'M.Sc.'),
  ('Physik', 'B.Sc.'),
  ('Physik', 'M.Sc.'),
  ('Materialwissenschaften', 'B.Sc.'),
  ('Materialwissenschaften', 'M.Sc.'),
  ('Biologie', 'B.Sc.'),
  ('Biologie', 'M.Sc.'),
  ('Mathematik', 'B.Sc.'),
  ('Mathematik', 'M.Sc.')
ON CONFLICT (name, abschluss) DO NOTHING;



-- --- Prüfungsordnungen ---

INSERT INTO pruefungsordnung (studiengang_id, jahr, filter_upo, filter_po, filter_modulhandbuch)
SELECT studiengang.id, neu.jahr, neu.filter_upo, neu.filter_po, neu.filter_modulhandbuch
FROM (VALUES
  ('Informatik'                                                   , 'B.Sc.', 2022, '%DCbergreifende+bachelor+master', 'ordnung+Informatik,+Bachelor+10/2022+-Lehramt+-Unterrichtsfach', '1970'),
  ('Informatik'                                                   , 'B.Sc.', 2018, '%DCbergreifende+bachelor+master', 'ordnung+Informatik,+Bachelor+10/2018+-Lehramt+-Unterrichtsfach', '1768'),
  ('Informatik'                                                   , 'M.Sc.', 2023, '%DCbergreifende+bachelor+master', 'ordnung+Informatik,+Master+10/2023+-Lehramt+-Unterrichtsfach+-Technische', '1975'),
  ('Maschinenbau'                                                 , 'B.Sc.', 2026, '%DCbergreifende+bachelor+master', 'ordnung+Maschinenbau,+Bachelor+10/2026+-Wirtschaftsingenieurwesen+-Lehramt', '2086'),
  ('Maschinenbau'                                                 , 'B.Sc.', 2011, '%DCbergreifende+bachelor+master', 'ordnung+Maschinenbau,+Bachelor+2011+s)+-Wirtschaftsingenieurwesen+-Lehramt', '369'),
  ('Elektrotechnik und Informationstechnik'                       , 'B.Sc.', 2021, '%DCbergreifende+bachelor+master', 'Elektrotechnik+und+Informationstechnik,+Bachelor+10/2021+-Orientierungssemester', '1888'),
  ('Wirtschaftsingenieurwesen Maschinenbau'                       , 'B.Sc.', 2020, '%DCbergreifende+bachelor+master', 'Wirtschaftsingenieurwesen+Fachrichtung+Maschinenbau+Bachelor+10/2020', '1838'),
  ('Wirtschaftsingenieurwesen Maschinenbau'                       , 'M.Sc.', 2020, '%DCbergreifende+bachelor+master', 'Wirtschaftsingenieurwesen+Fachrichtung+Maschinenbau+Master+10/2020', '1832'),
  ('Bauingenieurwesen'                                            , 'B.Sc.', 2020, '%DCbergreifende+bachelor+master', 'ordnung+Bauingenieurwesen,+Bachelor+10/2020+-Wirtschaftsingenieurwesen', '1837'),
  ('Bauingenieurwesen'                                            , 'M.Sc.', 2021, '%DCbergreifende+bachelor+master', 'ordnung+Bauingenieurwesen,+Master+04/2021+-Wirtschaftsingenieurwesen', '1869'),
  ('Architektur'                                                  , 'B.Sc.', 2019, '%DCbergreifende+bachelor+master', 'ordnung+Architektur,+Bachelor+10/2019', '1788'),
  ('Architektur'                                                  , 'M.Sc.', 2019, '%DCbergreifende+bachelor+master', 'ordnung+Architektur,+Master+10/2019', '1790'),
  ('Betriebswirtschaftslehre'                                     , 'B.Sc.', 2021, '%DCbergreifende+bachelor+master', 'Betriebswirtschaftslehre+Bachelor+10/2021', '1885'),
  ('Betriebswirtschaftslehre'                                     , 'B.Sc.', 2019, '%DCbergreifende+bachelor+master', 'Betriebswirtschaftslehre+Bachelor+10/2019', '1801'),
  ('Betriebswirtschaftslehre'                                     , 'M.Sc.', 2021, '%DCbergreifende+bachelor+master', 'Betriebswirtschaftslehre+Master+10/2021', '1876'),
  ('Physik'                                                       , 'B.Sc.', 2023, '%DCbergreifende+bachelor+master', 'ordnung+Physik,+Bachelor+10/2023+-Lehramt+-Unterrichtsfach', '1988'),
  ('Physik'                                                       , 'M.Sc.', 2013, '%DCbergreifende+bachelor+master', 'ordnung+Physik,+Master+2013+s)+-Lehramt+-Unterrichtsfach', '578'),
  ('Materialwissenschaften'                                       , 'B.Sc.', 2023, '%DCbergreifende+bachelor+master', 'Materialwissenschaften,+Bachelor+10/2023', '1973'),
  ('Materialwissenschaften'                                       , 'M.Sc.', 2011, '%DCbergreifende+bachelor+master', 'Materialwissenschaften,+Master+2011+s)', '461'),
  ('Biologie'                                                     , 'B.Sc.', 2024, '%DCbergreifende+bachelor+master', 'ordnung+Biologie,+Bachelor+10/2024+-Lehramt+-Unterrichtsfach', '2007'),
  ('Biologie'                                                     , 'M.Sc.', 2016, '%DCbergreifende+bachelor+master', 'ordnung+Biologie,+Master+10/2016+-Lehramt+-Unterrichtsfach', '435'),
  ('Mathematik'                                                   , 'B.Sc.', 2021, '%DCbergreifende+bachelor+master', 'ordnung+Mathematik,+Bachelor+10/2021+-Lehramt+-Unterrichtsfach', '1891'),
  ('Mathematik'                                                   , 'M.Sc.', 2024, '%DCbergreifende+bachelor+master', 'ordnung+Mathematik,+Master+10/2024+-Lehramt+-Unterrichtsfach', '2009'),
  ('Mathematik'                                                   , 'M.Sc.', 2018, '%DCbergreifende+bachelor+master', 'ordnung+Mathematik,+Master+10/2018+-Lehramt+-Unterrichtsfach', '1774')
) AS neu (name, abschluss, jahr, filter_upo, filter_po, filter_modulhandbuch)
JOIN studiengang ON studiengang.name = neu.name AND studiengang.abschluss = neu.abschluss
ON CONFLICT (studiengang_id, jahr) DO NOTHING;
