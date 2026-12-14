# Spezifikation S3 - GIT Merge

## Anforderungen

* S3 Pfad mit Manifest, welches pro Thema festhält, welchem Commit eine Themenkonfiguration entspricht
* Lokale und transparente Ausführbarkeit der "Weichenstellung". Quelle Git oder S3. Commit
* Alltägliche lokale Entwicklung ohne S3 - alles kommt aus git.
* Abbruch, sofern ein Thema aus S3 geladen werden sollte, dort aber nicht existiert

# Ablauf

Für R1 wird mit dieser einfachen Umsetzung gestartet. Die Logik für das S3-Handling sind in einem Prebuild 
und einem "Postbuild". 

Aufgabe des Prebuilds ist das lokale Zusammenführen der Themen aus git und s3 für den eigentlichen Build. 
Der Build arbeitet ausschliesslich auf lokalen Dateien und weiss nichts von Git oder S3.

Der Postbuild lädt alle Themen mit theme_in_review = false nach s3 hoch, damit die Themendateien
für nachfolgende builds auf S3 zur Verfügung stehen. Der Postbuild muss auch von Hand ausführbar sein,
um in Ausnahmesituationen S3 mit den entsprechenden Themen bespielen zu können.

Die Themenintegratoren arbeiten lokal ausschliesslich mit dem Build. Der Pre- und Postbuild existieren und laufen
nur für die Produktivumgebung. 

## Prebuild detailliert

* Herunterladen aller Themenzips des Bucket
* Mittels duckdb aus den review_config.json die Liste merge_plan.json erstellen. Sie hält pro Thema fest, ob die Konfiguration eines Thema aus git_local/ oder s3_local/ nach merged/ kopiert werden soll.
* Mergen von git_local/ und s3_local/ in merged/ mittels dynamischem Gradle Task unter Verwendung von copy(...). review_config.json nach Möglichkeit nicht kopieren (oder gar nicht erst nach s3 hochladen), da in merged/ sonst irreführend. Grund: für review_config.json ist immer git die "source of truth".

Für den letzten Punkt in dynamischem Task mittels JsonSlurper über merge_plan.json iterieren. A la:

```groovy
import groovy.json.JsonSlurper

tasks.register('mergeThemes') {

    dependsOn 'createMergePlan', 'downloadPrevious'

    doLast {
        def plan = new JsonSlurper().parse(
            file('build/merge/merge_plan.json')
        )

        delete 'build/merged'

        def merged = "$build/merged/"

        plan.each { theme ->
            def path = theme.theme_path //zeigt auf git_local/ oder s3_local/
            copy {
                from path
                into merged
            }
        }
    }
}        
```

### Mögliche Optimierungen (Post R1)

* Nur die effektiv benötigten Themen aus S3 herunterladen (und nicht alle)
* Daten nicht in einen Ordner mergen, sondern in duckdb direkt aus git_local/ respektive s3_local/ einlesen. (Mittels auflösen der globs in ein duckdb "Dateikatalog" resultset, welches jede Datei entweder aus git_local/ oder aus s3_local/ referenziert. Dann "SELECT * FROM read_json(getvariable('filecatalogue')) WHERE file like '%layers.json';". Damit wandert aber die Komplexität des Quellmerge vom Prebuild in den Build.

8:15 bis 18:48. 55 minunten pause

## Postbuild detailliert

Der Postbuild besteht aus drei Tasks:
* Mittels duckdb die Liste uploads.json aus den review_config.json erstellen
* In dynamischem Task über die Einträge in uploads.json iterieren und die zip's in einen Unterordner innerhalb $buildDir erstellen.
* Alle im Unterordner enthaltenen zip's mittels Gretl S3Upload nach S3 hochladen.

Ausschnitt zu dynamischem Task:

```groovy
import groovy.json.JsonSlurper

tasks.register('zipThemes') {

    doLast {
        def uploads = new JsonSlurper().parse(
            file('uploads.json')
        )

        def zipdir = "$build/uploads/"

        delete zipdir

        uploads.each { theme ->
            def path = uploads.theme_path //zeigt auf git_local/
            copy {
                //alles in path rekursiv zippen und zip in zipdir ablegen
            }
        }
    }
}        
```