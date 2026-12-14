# Next programme prototypes

This repository collects proposals, technical experiments, and design notes for
the “Next” programme. The folders are independent proofs of concept rather than
parts of one buildable application.

| Folder | Purpose |
| --- | --- |
| [`ablauf`](ablauf/) | End-to-end dry run for taking a data theme from object catalogue through schema, application, review, and production configuration. |
| [`ablauf_task`](ablauf_task/) | Compact matrix of the local, review, and production application/schema states across that rollout workflow. |
| [`featureinfo`](featureinfo/) | Draft JSON configuration and rendering model for row-oriented QGIS feature-information output, including list attributes and Jinja templates. |
| [`fl_test`](fl_test/) | Acceptance-test setup for QGIS Server opaque/facade layers and their WMS GetCapabilities, GetMap, GetFeatureInfo, and legend behaviour. |
| [`haproxy`](haproxy/) | Docker/Gradle experiment testing FIFO request-start ordering across QGIS Server replicas behind HAProxy. |
| [`json_schema`](json_schema/) | Small trial of JSON Schema-assisted editing and schema references in VS Code. |
| [`netl_volumes`](netl_volumes/) | Prototype for a transparent Docker/host directory and volume layout for local NETL development. |
| [`proxy`](proxy/) | Apache APISIX and OPA proof of concept for protecting HTTP endpoints with token-based read/write access policies. |
| [`qgis_server_plugins`](qgis_server_plugins/) | Proposed QGIS Server plugin architecture separating access management, Web GIS Client feature info, and facade-layer handling. |
| [`task_as_cli`](task_as_cli/) | Self-contained Gradle example of exposing deployment lifecycle tasks as a clean command-line interface. |

POC's in other Repos:

| Repo | Purpose |
| --- | --- |
| [`dbt_duck`](https://github.com/ojeker/dbt_duck) | POC for auto testing complex sql data transformations with users, groups and roles as sample data |
