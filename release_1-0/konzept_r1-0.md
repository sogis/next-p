# Konzept Next Release 1.0

Dokumentstruktur:

* [Einleitung und Einordnung](#einleitung-und-einordnung)
* [Themen-Konfiguration: Metamodell und Migration](#themen-konfiguration-metamodell-und-migration)
* [Themen-Konfiguration: ETL und Deployment](#themen-konfiguration-etl-und-deployment)
* [Anpassung von Funktionalen Einheiten](#anpassung-von-funktionalen-einheiten)
* [Infrastruktur (Umgebungen)](#infrastruktur-umgebungen)
* [Übergeordnete Arbeiten](#übergeordnete-arbeiten)
* [Post 1.0 / Ausblick](#post-10--ausblick)

## Einleitung und Einordnung

### Inhaltliche Ziele

Nachfolgende Anforderungen an Release 1.0 entsprechen einem Subset der Next-Ziele:

1. **"Configuration as Code" anstatt zentrale Datenbank**\
   SIMI ist als Applikation abgelöst:\
   Die Themen-Konfiguration ist von der SIMI-DB unabhängig und dateibasiert, git-versioniert und
   themenorientiert aufgebaut.
   Die Konfigurationsdateien sind menschenlesbar und validierbar.
2. **Themen-Rollout anstatt globales Layer-Rollout**\
   SIMI ist als Prozess abgelöst:\
   Themen werden kontinuierlich und unabhängig voneinander über eine CI/CD-Pipeline bereitgestellt.
3. **"Single Source of Truth" für Themen-Konfiguration**\
   Die vollständige Themen-Konfiguration ist an einem Ort zusammengeführt.

### Vorgehensziele

Die Konfiguration von QWC 2027 ist anders aufgeteilt als bisher, und mit QGIS Server 4.x kann eine
technische Schuld bei der Konfiguration von Facade-Layern aufgelöst werden.
Das bedingt eine Anpassung der Themen-Konfiguration und ihrer Transformation.
Diese Anpassung soll jedoch nicht gleichzeitig mit dem Umstieg von SIMI auf NETL stattfinden, damit
sich der Cutover auf den Wechsel der Konfigurationsquelle beschränkt, und die Ausgabe von NETL gegen
die Ausgabe der bisherigen Pipeline geprüft werden kann.
Daraus folgt: Next 1.0 soll die Komponenten-Konfiguration im Format der zum Zeitpunkt der
SIMI-Ablösung produktiven Komponentenversionen erzeugen.
QGIS Server 4.x und QWC 2027 werden vorgängig im Rahmen ihres Lifecycles eingeführt.
Dafür werden die bestehenden sql2json-Templates angepasst.

### Glossar

| Begriff | Erklärung |
| ------- | --------- |
| Thema | Fachlich definiertes Gefäss für Themenbereitstellungen. Einem Thema sind eine oder mehrere Themenbereitstellungen zugeordnet, die typischerweise in einem gemeinsamen Nachführungsablauf gepflegt werden. |
| Themenbereitstellung | Geodaten, die gemäss genau einem Datenmodell bereitgestellt werden. Für die Bereitstellung ist eine Themen-Konfiguration notwendig. Typischerweise umfasst die Themenbereitstellung ein ganzes Datenbankschema. |
| Themen-Konfiguration | Konfiguration, die für die Bereitstellung von Geodaten notwendig ist, beispielsweise bereitzustellende Dateiformate und Layerkonfiguration. Die Themen-Konfiguration wird künftig in einem sogenannten "Themen-Repository" verwaltet. |
| (Themenbezogene) Komponenten-Konfiguration | Themenbezogene und grösstenteils aus der Themen-Konfiguration abgeleitete Konfiguration einer Komponente. Einfachheitshalber nachfolgend nur noch als "Komponenten-Konfiguration" bezeichnet. |
| Applikations-Konfiguration | Themenunabhängige und applikationsspezifische Konfiguration einer Komponente, beispielsweise zu Arbeitsspeicher und Pfaden. |

### Ist-Zustand: Datenflüsse rund um SIMI

![Datenflüsse rund um SIMI: Eingaben und GRETL-Jobs schreiben in die SIMI-DB (INT und PROD); Pipelines, Jobs und der SIMI-Service versorgen daraus die Produkte](images/simi_konfigurationsfluesse.svg)

### Ist- vs. Soll-Zustand Themen-Rollout

Vorläufige bzw. laufend überarbeitete Visualisierung der Änderungen am Themen-Integration und -Rollout.
Aspekte, die noch nicht in der Übersicht enthalten sind:
- Testumgebung
- Lokale Validierung
- Publikationsdatum
- ...

![Vergleich des Ist-Zustands (Layer-Rollout) mit dem Soll-Zustand (Next 1.0, Next Endausbau)](images/next_themen-rollout_schritte.svg)

## Themen-Konfiguration: Metamodell und Migration

Dieses Kapitel behandelt Modell, Struktur, Ablage und Migration der Themen-Konfiguration.

### [OJ] INTERLIS-Modellierung

### [CR] Themen-Repository

Spezifikation, JSON-Schema, SchuBAn?

Gebietseinteilungen? -> Themenübergreifende Konfiguration?

Modellversionierung (replaced-Ordner)?

#### [OJ] Klassen- und Attributbeschreibungen

Ziel ist eine einzige Quelle: die Datenmodelle.

Das hat zur Folge, dass für Klassenbeschreibungen keine HTML-Tags mehr eingesetzt werden können.
Für Theme-Beschreibungen hingegen schon.

Wie fliesst diese Information zu den Komponenten?

Wo man diese Kommentare braucht:

- Attributbeschreibung für Datenbeschreibung (für Datenbezug)
- Klassenbeschreibung auch im WGC (Layer)

Problematisch am Modell als Quelle: objektrelational (Beispiel Vererbung) – wie werden Kommentare
übernommen?

Besprechung 1.12.2026 OJ, SZ & CR:
INTERLIS-Kommentar referenzieren im JSON.
Könnte der Schema-Reader-Ersatz übernehmen und für den Themenintegrator ein
Template vorausfüllen (das kann auch ein standalone SQL-Query sein) (wird definiert in
[Entwicklungsumgebung: Anforderungen](#oj-entwicklungsumgebung-anforderungen)).
Diese Lösung wird bevorzugt gegenüber: Kommentar im JSON, Modell ohne Kommentare.

Abbildung von Kommentaren im Modell: Titel und Keywords als Metaattribut, aber Attributkommentare
als Kommentare, damit sie via ili2pg/ModelBaker im Erfassungsformular landen ("Edge-Case"
Erfassung)?

### [CR] Themen-Migration

Methodik, PoC

ÖREB-Review-Layer: ist daran irgendetwas speziell abgesehen von der Datenquelle (DB) oereb_v2?

## Themen-Konfiguration: ETL und Deployment

Dieses Kapitel behandelt die Transformation von Themen-Konfiguration in Komponenten-Konfiguration
und wie diese auf Komponenten aktiviert wird.

### [CR] NETL: Integration und Validierung

tbd

### [OJ] NETL: Komponenten-Konfiguration

Suchindex: Bisher GRETL-Job auf SIMI-View; neu GRETL-Job auf NETL-Ausgabe? Direkt NETL?

NETL erstellt ein themenübergreifendes JSON mit Datenbeschreibungen (für den Datenbezug). Ablage des JSONs?

### [OJ] NETL: Schnittstelle

Damit die Themen-Rollout-Pipeline konzipiert werden kann, muss bekannt sein, wie NETL angesprochen wird: Aufruf, Output. Vgl. next_pipeline_aufteilung.svg unter [Jenkins-Pipeline Themen-Rollout](#mp-jenkins-pipeline-themen-rollout).

### [OJ] NETL: Image

### [SZ] Nationale Dateninfrastruktur (bisher geocat.ch)

Geobasisdaten nach Bundesrecht müssen in GM03 (zukünftig eCH-0271) beschrieben werden. Daraus kann man noch keine Lieferung an geocat.ch schliessen. Aber der Kanton muss GM03 für diese Themen bereitstellen. Hier könnte man wahrscheinlich argumentieren (müsste validiert werden), ob das nicht bereits via geodienste.ch geschieht. Wir haben im GeoIG noch die Aussage, dass wir uns möglichst and Bundes-Standards halten sollten.

Besprechung OJ, SZ & CR am 16.12.2026:\
Wir bleiben bei der Datenlieferung an geocat.ch, damit wir uns sicher an die Standards halten und weil
geocat für Geodaten optimiert ist. Der Export wird jedoch niederprioritär realisiert und kann notfalls
auch für eine Weile ausgesetzt werden. Umsetzung durch Stefan, voraussichtlich als Teil von NETL.
Umsetzungsvarianten: Wie bisher XML-Templating mit Prüfung gegen das XSD oder über ein globales XTF mit
Prüfung gegen das [INTERLIS-Modell](https://models.interlis.ch/geocat.ch/), je nach Unterstützung durch
geocat zum Zeitpunkt der Umsetzung. XTF Umsetzungsvarianten: Mittels ili2db oder ebenfalls via templating.

### [MP] Jenkins-Pipeline Themen-Rollout

Wird das App-Deployment vom Themen-Rollout getrennt, d.h. die alten Pipelines WebGISClient und
sodata bleiben bestehen, reduziert auf das App-Deployment? Wird sql2json für die 9 statischen
Configs abgelöst (ist abhängig von SIMI-DB)?
Wie umfangreich wären die Doppelspurigkeiten – evtl. nur der Neustart der Pods?

Vergleich Deployment-Pipelines IST vs. SOLL (Entwurf):
![Vergleich Deployment-Pipelines IST vs. SOLL](images/next_pipeline_aufteilung.svg)

## Anpassung von Funktionalen Einheiten

Die Ablösung von SIMI bedingt Anpassungen an Komponenten und Tools, welche direkt von SIMI abhängen.
Zudem wird der Datenbezug neu mit einer XTF-Datei konfiguriert.

### [OJ] GRETL Publisher

Publikationsdatum neu in Edit-DB persistiert anstatt SIMI.

**Publikationsdatum und Datenbeschreibung**

Idee 1: Das jeweilige Thema wird vom Publisher aus einem themenübergreifenden JSON
extrahiert (von NETL bereitgestellt) und auf der Dateiablage abgelegt und archiviert. Dieser Ablauf
hat zur Folge, dass das Publikationsdatum in der Datenbeschreibung bis zu 24h hinterherhinkt (NETL
schreibt beim nächtlichen Rollout ein globales JSON mit den zu diesem Zeitpunkt aktuellen
Publikationsdaten). Alternativ könnte der Publisher zur Laufzeit das Publikationsdatum anreichern.
Hier müssen Aufwand und Ertrag abgewogen werden.

```
NETL (Datenbeschreibung) -> Publisher ("Schnitz") -> files.geo.so.ch
                            Publisher (Publikationsdatum) -> Edit-DB -> NETL (Datenbeschreibung) -> ...
```

Besprechung OJ, SZ & CR am 16.12.2026:\
Folgende Idee wurde angenommen: Die Layerinformationen aus dem Themen-Repo genügen für die meisten Komponenten
als Datenbeschreibung. Nur der Datenbezug benötigt mehr (Attributbeschreibungen). Diese Informationen könnte der
Datenbezug aus dem INTERLIS-Datenmodell beziehen. Vorbild: Die Word-Ausgabe des INTERLIS-Editors.
Subvariante: Erweiterung des Model Browser mit einer Datenbeschreibung. Verweis von data.geo.so.ch auf
den Modelbrowser.

**Publikationsdaten, die nicht vom Publisher geschrieben werden**

Auf der Integrations-/Preview-Umgebung gibt es kein Publikationsdatum - bisher hat der
Layer-Rollout-Job "künstliche" Publikationsdaten geschrieben, damit die Datensuche etwas anzeigt.
Wie lösen ohne Layer-Rollout? Soll die Datensuche nicht filtern auf der Review-Umgebung?

Das Problem, dass das Publikationsdatum nicht vom Publisher kommt, muss auch für Rasterdaten gelöst
werden. Vermutlich wird sich der Themenintegrator händisch darum kümmern.

### [SZ] Datenbezug

Anpassung an neue Komponenten-Konfiguration im XTF-Format.
Abstimmung mit geplanten Änderungen anlässlich des Datenportals.

### [SZ] Modellablage

Migration und Anpassung der Github Action, welche das Image der Modellablage aktualisiert, von
`sogis-interlis-repository` in das Themen-Repository.

### [AS] GRETL-Job Build-Prozess

Die Job-Generatoren müssen neu das Themen-Repository auslesen anstelle von `gretljobs` und
`schema-jobs`.

### [OJ ?] QM-Bericht (agi_qm_betrieb)

Evtl. teilweise Übernahme in NETL

### [SZ] Kartenkatalog

Besprechung SZ & CR am 7.12.2026:\
Der Datenjob `agi_kartenkatalog` liest aus der SIMI-DB und schreibt einen Katalog in die Erfassungs-DB.
Die App ist jedoch noch nicht produktiv und es sind grundsätzliche Fragen offen, beispielsweise
dazu, was und wie wir eigentlich beschreiben wollen. Entscheid: Im Rahmen von Next Release 1.0 ignorieren.\
Weiterführender Link: [Kartenkatalog-Projekt](https://sogis.openproject.com/projects/task/work_packages/3430)

## Infrastruktur (Umgebungen)

Dieses Kapitel beschreibt Anpassungen an den verschiedenen Umgebungen:

- Integrationsumgebung
- Reviewumgebung
- Testumgebung
- Entwicklungsumgebung

### [CR] Integrations-DB beibehalten oder abbauen?

Der wesentliche Unterschied zwischen der heutigen Integrationsumgebung und der künftigen Review-Umgebung ist die dedizierte DB. Was bedeutet ihr Wegfall für Betrieb und Themenintegration konkret?

| | Pain | Gain |
|---|---|---|
| **Beibehaltung Int-DB** | • Datentransfer Prod -> Int als Voraussetzung für Review (lösen durch netl copy Ausbau?)<br>• Risiko, dass das prod. Schema vergessen geht (mit Themen-Rollout anstatt Layer-Rollout kleineres organisatorisches Risiko; NETL fängt den Fehler in der Vorprüfung ab)<br>• Erneute Kontrolle nach Produktivsetzung (höheres Risiko, dass etwas anders ist) | • Systematisches (potenziell schreibendes) Pre-Prod-Testing<br>• "Stabile" Test-Server-Umgebung für Themenintegratoren und Fachapplikationen |
| **Abbau Int-DB** | • Review direkt auf produktiven Daten: Kein systematisches (potenziell schreibendes) Pre-Prod-Testing (\*)<br>• Keine "stabile" Test-Server-Umgebung für Themenintegratoren und Fachapplikationen (\*)<br>• Mehr Nutzungskonflikte auf einziger Test-Server-Umgebung (Betrieb, Themenintegratoren, GIS-Koordinatoren, Fachapplikationen)<br>• Kein by-the-way Testing einer neuen DBMS-Version möglich | • Review direkt auf produktiven Daten: Nur selten Datentransfer Prod -> Test nötig<br>• Nahtlose Produktivsetzung, wenig potenzielle Stolpersteine |

(\*) Lösung: Test müsste stabiler gehalten werden und dafür Dev ausgebaut; Ausbau von Dev ist ohnehin vorgesehen, längerfristig.

Besprechung OJ, MP & CR am 22.12.2026:\
Alle Nutzergruppen (Betrieb, Themenintegration, Fachapplikationen, evtl. auch GIS-Koordinatoren) haben Bedarf für eine "stabile" Test-Serverumgebung inklusive dedizierte DB. Die Kernfrage lautet, ob die lokale Entwicklungsumgebung so ausgebaut werden kann, dass der Betrieb das Softwaretesting weitgehend auf diese auslagern kann, so dass die Testumgebung relativ stabil gehalten werden könnte. Beschluss: Anforderungen an die Entwicklungsumgebung vonseiten Betrieb und Themenintegration werden zusammengetragen und die Machbarkeit abgeklärt, bevor ein Beschluss zur Zukunft der Integrations-DB gefällt werden kann (was wollen wir mit Release 1.0 umsetzen, was im Endausbau).

### [OJ] Entwicklungsumgebung: Anforderungen der Themenintegration

Definition des gewünschten Funktionsumfangs der Entwicklungsumgebung für Release 1.0 (+/- NETL?) und in
groben Zügen für später (Datenbezug, QGIS Server, QWC, sonstiges).

Ersatz für den SIMI-Schema-Reader:

- Aspekt 1: Validierung – erledigt künftig NETL
- Aspekt 2: Erleichterung der Konfiguration durch Themenintegratoren

### [MP] Entwicklungsumgebung: Anforderungen des Betriebs

### [AS] Entwicklungsumgebung: Integration von NETL

### [MP] Testumgebung: Config Deployment

Config-Deployment auf Testumgebung gleich wie Review?
Config-Deployment auf Basis eines fixierten Repo-Zustands (git-Tag)?
Müsste der previous-Stand auf S3 ignoriert werden?
Der Datenstand in der DB muss zum Repo-Zustand passen.

## Übergeordnete Arbeiten

Dieses Kapitel beschreibt übergeordnete Arbeiten, die keiner der obigen "architektonischen Ebenen"
zugeordnet werden können, beispielsweise weil sie organisatorischer Natur sind.

### [CR] Umgang mit der ÖREB-Infrastruktur

Besprechung SZ & CR am 7.12.2026:\
Der ÖREB-Kataster ist als App zu verstehen, die auf eigener DB, eigenen Services und mit eigener
[Deployment-Pipeline](https://jenkins-agi-apps-production.apps.ocp.so.ch/job/agi-oerebv2/job/oereb-web-service/)
läuft. Die Layerkonfiguration erfolgt direkt durch ein dediziertes QGIS-Projekt und ist vergleichsweise
statisch. Insoweit ist der ÖREB-Kataster unabhängig von den Umstellungen im Rahmen von Next Release 1.0.
Die einzige Abhängigkeit ist der in SIMI konfigurierte interne Review-Layer. @CR: Im Rahmen des Konzepts
für die Themen-Migration abklären, ob diese gleich wie alle anderen Themen behandelt werden können.

### [CR] Cutover- und Rollback-Plan

Kann die Projektplanung beeinflussen (welche APs in welcher Reihenfolge)

Runbook

Pipelines: Abhängig vom Entscheid, ob die alten (oder neue) Pipelines für das App-Deployment separat
vom Themen-Rollout betrieben werden.

### [CR] Prozesseinführung Themen-Integration

Kommunikation, Schulung, Dokumentation

Benutzerhandbuch

### [CR] Rückbauten

tbd

## Post 1.0 / Ausblick

Hier alles festhalten, was bei der Konzeption von 1.0 auftaucht und bei der Planung des nächsten
Releases bedacht werden soll.

### Entwicklungsumgebung: Integration des Datenbezugs

### Entwicklungsumgebung: Integration von QGIS Server und QWC

### Review-Umgebung: Aufbau

### [MP] Integrationsumgebung: Rückbau

Abbau der Integrationsumgebung resp. Integrations-DBs? Abhängigkeiten identifizieren wie:

- eBauSO
- SoLocator Einstellungen
- QGIS pgservicefile
- GIS Koordinatoren
- GRETL-Jenkins Integration
- Suchindex
- …

Es gibt Günde, die Integrationsumgebung beizubehalten:
- Fachapplikationen (eBau, BauGK, ArtPlus, ...)
- neue Softwareversionen im "normalen" Betrieb testen

### Konsolidierung der Themen-Konfiguration

- Auflösung der Redundanz von Publisher userFormats und SIMI Dateitypen.
- Auflösung der Redundanz von Schema-Jobs und Informationen in der JSON-Struktur.
- Überführung der Sammelthemen in dedizierte Themen.
- Raster- und Vektordaten im gleichen Thema kombinierbar.
- Rote Fäden in die Themen migrieren oder sinnvolle Verknüpfung sicherstellen, falls in Next 1.0 noch nicht geschehen.

### GRETL Publisher Zeilenreduktion

- Übertragung der Daten aus dem primären, vollständigen Schema in das abgeleitete, um Spalten reduzierte Schema.
- Filterung der Zeilen gemäss im Themen-Repository hinterlegtem Filter (SQL oder ilishaper-INI).
- Integration der Reduktions-Funktionalität in den Publisher.
- Anpassung des Publishers, um Themen auf Basis des reduzierten DB-Schemas bereitzustellen.

### Datenklassierung publizierter Themen

- Durchführung einer Datenklassierung für migrierte Themen, die im Datenbezug publiziert sind.
- Überprüfung der Konfiguration auf Übereinstimmung mit der Datenklassierung und ggfs. Anpassung der Konfiguration.

### Publikation bisher nicht publizierter Themen

- Identifikation von in SIMI vorläufig zusammengefassten Themen ("Sammelthemen"). 
- Abgrenzung der identifizierten Themen, Definition der Themen-Namen und Anlage der Themen-Ordners für betroffene Themen.
- Durchführung einer Datenklassierung für bisher nicht im Datenbezug publizierte Themen.
- Erstellung der Themen-Konfiguration mit Spalten- und Zeilenreduktion gemäss Datenklassierung:
  - ggfs. Schema-Job für das abgeleitete Schema
  - ggfs. Publikations-Modell und -Job anpassen
- Datenbezug-Konfiguration
