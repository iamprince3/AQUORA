# 06 · SQLite historian and localhost API reference

[Documentation contents](README.md) · [Operator manual](05-scada-operator-manual.md) · [Historian implementation](../scada/historian.py) · [HTTP handler](../scada/app.py)

The SQLite historian belongs to the independent Python simulator. It does not record CODESYS scans, hardware telemetry or physical measurements. Startup creates `scada/data/aquora.sqlite3` if absent. The Python driver enables foreign keys and SQLite WAL journaling for the connection. No SQLite database, WAL or SHM files are bundled in the release.

## 06.1 Data model

| Table | Columns (in CREATE / CSV order) | Keys and meaning |
| --- | --- | --- |
| `runs` | `id INTEGER, created_utc TEXT NOT NULL` | `id` integer primary key. Each server startup and each reset creates a new run; the prior rows remain. |
| `samples` | `run_id INTEGER, tick INTEGER, simulated_s REAL, recorded_utc TEXT, mode TEXT, level1 REAL, level2 REAL, level3 REAL, setpoint REAL, inlet REAL, transfer1 REAL, transfer2 REAL, outlet REAL, output_pct REAL, error_m REAL, iae REAL, balance_error REAL, alarm_mask INTEGER` | Composite primary key `(run_id, tick)`, `run_id` references `runs(id)`. Rows capture one simulated state at an integer tick; duplicate keys are ignored. |
| `events` | `id INTEGER, run_id INTEGER, simulated_s REAL, recorded_utc TEXT, kind TEXT, old_mask INTEGER, new_mask INTEGER, detail TEXT` | `id` integer primary key; `run_id` references `runs(id)`. `old_mask` and `new_mask` represent complete active masks before and after the event, not just the changed bits. |

*Table 06-1. SQLite storage schema. Aside from runs.created_utc, the source does not declare additional explicit NOT NULL constraints. Types shown are declared SQLite types.*

Each run starts with a **tick-zero sample**. The model uses 0.1 s per tick, records a sample every ten ticks and computes `simulated_s = tick × 0.1`. A stopped model does not advance or add periodic samples. Event timestamps can exist between sample rows. The server’s UTC recording timestamps use ISO 8601 with millisecond precision and UTC offset; they are not synchronized plant timestamps. Read `level1..3` and `setpoint` in m, flows in m³/s, PI request as 0–100%, `error_m` in m, IAE in m·s and `balance_error` in m³.

On reset, the old run gets **RESET**, then the new run receives its initial sample and **NEW_RUN**. The first run after server startup has **NEW_RUN** without a preceding RESET. Explicit controls log **START**, **STOP**, **CONFIGURE**, **FAULT** or **ACK**; changes in the active mask log **ALARM_CHANGE**, including clearances. **ACK** writes the same active mask to the old/new columns and clears only the unacknowledged flag. Live model event history, which records only newly raised bits, is a separate in-memory feed from these SQLite events.

![SQLite historian engineering plate](../docs/architecture/07-historian.svg)

*Figure 06-1. The historian connects simulated ticks to a persisted experiment, readings and event exports.*

## 06.2 Read endpoints and response contract

Base: `http://127.0.0.1:8765`. Responses produced by the handler carry `Cache-Control: no-store`. Use a single browser tab; reads are observational, but browser ticks and other writes change the single shared model.

| Method and path | Response on success | Invalid-parameter behavior |
| --- | --- | --- |
| `GET /` | 200, the dashboard HTML in UTF-8. | Path matching is exact. |
| `GET /api/state` | 200, live state JSON; read does not advance the model. | Path matching is exact. |
| `GET /api/runs` | 200 JSON: `{"runs":[{"id":2,"created_utc":"…"}]}`; descending IDs. | Does not accept a run-selection contract. |
| `GET /api/history?run=2` | 200 JSON: `run`, `samples` (total), `events` (total), `recent` (up to 12 latest event objects), `history` (up to 600 most recent sample rows in chronological order). Omitted run defaults to the live run. | 400 JSON error for a non-integer or unknown run. |
| `GET /api/export?run=2&table=samples` | 200, UTF-8 `text/csv` with headers. `samples` sorted by tick; `events` sorted by ID. Omitted table defaults to samples; omitted run defaults to the live run. | 400 JSON error for a non-integer, unknown run or table other than samples/events. |

*Table 06-2. Implemented GET endpoints. Unknown GET paths return 404 JSON.*

History rows use exactly `[simulated_s, level1, level2, level3, setpoint]`. Recent event objects use `time, kind, old, new, detail` and are returned newest first. Full CSV export includes the complete columns from Table 06-1 and is not capped to the chart/list limits. The HTTP handler serves raw CSV; it is the UI that supplies the default download filename.

The live-state JSON and all successful action responses use the same field set:

| Group | Fields and interpretation |
| --- | --- |
| Run and mode | `run_id, time, running, mode, pid_enabled, sp`. `time` is simulated seconds; `sp` is metres. |
| Process | `levels, volumes` (three tanks, in order); `flows, manual` (four values in order: inlet, Transfer 1, Transfer 2, outlet). `flows` are realized and `manual` is the stored manual request. |
| Control and checks | `output` is PI percent, `error` equals setpoint minus TK-101 level (m), `iae` is integrated absolute error (m·s), `balance_error` is m³ and `model_ok` is the Boolean numerical health check. |
| Instrumentation | `currents` in mA, order: LT101, LT102, LT103, FT101, FT102, FT104, FT103, PT101, AIT101. |
| Diagnostics | `mask, count, unack, sensor_fault, flow_fault`; `events` is an in-memory list (up to 200 new-alarm entries) with `time, new_mask, active_mask`. |
| Trend | `history`: up to 600 live rows in the same column order as the archived chart. |

*Table 06-3. Operator state and API response fields.*

## 06.4 Command endpoint

Method `POST /api/action`: submit a JSON object with an `action` field and the specified optional fields. Send `Content-Type: application/json` (optional parameters accepted). The body must contain 1–4096 bytes. Success returns **200** and the live state snapshot.

| Action | Payload fields in addition to `action` | Behavior |
| --- | --- | --- |
| `start` | None | Sets running; does not advance time by itself. |
| `stop` | None | Clears realized flows and PI output/integral, stops advancing, preserves run history and tank volumes. |
| `reset` | None | Creates a new run at tick zero in stopped/default configuration. |
| `tick` | None | Requests ten 0.1 s steps; advances **1.0 simulated second only while running**. |
| `configure` | `mode` (Automatic/Manual), `sp` (0.5–4.5 m), `manual` (four numbers 0–0.20 m³/s), `pid` (Boolean) | Requires stopped state. Does not begin a new run. |
| `fault` | `sensor`, `flow` (Booleans) | Sets virtual injection flags and recomputes alarm conditions; flags do not alter physical I/O. |
| `ack` | None | Clears the notification flag and logs ACK, without clearing the active conditions or mask. |

*Table 06-4. Local JSON action contract. Use real JSON booleans; the implementation coerces values using Python truthiness rather than enforcing a typed schema.*

Example: a stopped experiment can be configured with the following valid body:

```json
{"action":"configure","mode":"Manual","sp":2.5,"manual":[0.08,0.05,0.04,0.02],"pid":false}
```

- **400** JSON `{"error":"…"}` for handled invalid request size/JSON, missing required fields, unknown action, invalid configuration, or trying to reconfigure a running experiment.
- **403** JSON `{"error":"Local JSON requests only"}` if the content type is not JSON or the Origin is not absent, `http://127.0.0.1:8765`, or `http://localhost:8765`.
- **404** JSON for POST to any other path. Only GET and POST are project-defined; other HTTP methods are not part of the API contract.
- There is no authn/authz layer, API version negotiation, strict schema validation, generic failure envelope or multi-user isolation. Loopback binding is the intended usage boundary; do not publish the service or forward the port. A second browser tab acts on the same process. Keep this interface local.

## 06.5 Verification and limitations

The [Windows unit rerun](../testing/unit-test-rerun.txt) covered the model and historian. The [isolated Chromium rerun](../testing/browser-rerun.txt) covered archive persistence after reset and application restart, and parsing of both CSV downloads. A historical event chart is not a live CODESYS feed. The Python app has no automatic retention, archival schedule, external identity, external database, or production fault protection. Stop the server before copying/moving its local database, and preserve the original file if further analysis is required. Prefer browser CSV exports when sharing a selected virtual run rather than including private local databases in a repository.
