# Konfigurationsablauf für Themenintegratoren bei Vektordaten

## Häufigkeiten

### Meistens (90%) 

Ein Teil der Quellattribute wird durch Setzen des statischen Alias und ggf. der Formatierung
für das eine Quellattribut gesetzt.

### Manchmal (10%)

Definieren von Jinja-Templates, bei welchen die Darstellungsanpassung über einen
statischen Alias mit Formatierung hinausgeht. Beispielsweise auch durch die 
Verarbeitung mehrerer Quellattribute für die Ausgabe.

## Konfigurationsablauf

Die Attribute werden immer auf der Ebene der Datasetview konfiguriert, 
egal ob die vom Featureinfo zurückgegebenen Features via Facadelayer abgefragt wurden.

Ideal: Copy/Paste der Liste der Darstellungsattribute. Im Authoring-Tool werden die 
entsprechenden Zeilen gerendert.

Wenn es absolut sein muss: Copy/Paste von nur einem Darstellungsattribut. Im Authoring-Tool
wird nur die eine Zeile gerendert.








