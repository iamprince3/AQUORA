# AQUORA | Independent Python simulator

Requires Python 3.10+; no third-party dependencies. Verified release runs are documented in [testing](../testing/).

From this directory:

```powershell
python -m unittest discover -v
python validate_aquora.py
python app.py
```

Visit http://127.0.0.1:8765/ in one browser tab. Stop with Ctrl+C. Browser tick requests advance simulated time; this is not a real-time controller.

The app creates a local SQLite database at `data/aquora.sqlite3`. Each restart or reset starts a new experiment. Samples are recorded every simulated second; alarm-mask changes and operator events are stored separately. In the historian panel, select an experiment to inspect its recent trends or export samples/events as CSV. Export important runs before deleting the local database; retention is not automatic.

The Python model operates independently of CODESYS and uses synthetic plant and instrument values. Keep the service on localhost. It is not a production SCADA system or a safety device.
