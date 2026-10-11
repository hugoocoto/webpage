---
title: CaminoVivo
categories:
  - Web and infrastructure
---

**CaminoVivo** is a data lake of weather and culture for the Camino de
Santiago in Galicia. It gathers public Galician data into one MariaDB database
and shows it on Grafana dashboards, so a pilgrim can check everything they need
for the next stage in one place.

It won **1st place at HackUDC 2026** in A Coruña, in the challenge proposed by
Grafana Labs. It was built in a weekend by a team of four: Xabier Nóvoa, Adrián
Quiroga, Antonio Vilares and me.

## Data

| Data | Source |
|---|---|
| Weather forecasts | MeteoGalicia API |
| Historical weather station data | MeteoGalicia stations (scraped) |
| Cultural events | Cultura.gal API |
| GPS geometry of the caminos | Xunta de Galicia (KML) |
| Official hostels (*albergues*) | Xunta de Galicia (CSV) |
| Public water fountains | Xunta de Galicia (CSV) |

## How it works

1. Python scripts in `backend/` download the data and write it as CSV or SQL.
   They are meant to run from cron, for example the forecast every 30 minutes
   and the events every 12 hours.
2. MariaDB is initialized from the SQL schema and the preloaded data.
3. Grafana reads MariaDB through a provisioned MySQL data source. The
   dashboards use Geomap, time series, table and stat panels, with a filter
   per camino.
4. A small web frontend embeds single Grafana panels in iframes and lets you
   pick a camino and a data layer.

## My part

- The script that downloads forecasts from the MeteoSIX API.
- Moving the local Grafana setup into Docker, plus the install script.
- The demo video in the README.

After the hackathon I turned that Docker setup into a reusable starting point
for Grafana projects: [grafana-template](grafana-template.md).

## Running it

It needs Docker and Docker Compose:

```
$ git clone https://github.com/xabiernovoa/CaminoVivo
$ cd CaminoVivo
$ sudo docker compose up --build
```

Grafana is then at `http://localhost:3000` (admin/admin) and MariaDB at
`localhost:3306`. The weather scripts need a MeteoGalicia API key in `.env`
(see `.env.example`).

## See also

- [grafana-template](grafana-template.md)
- [Source code](https://github.com/xabiernovoa/CaminoVivo) (MIT)
