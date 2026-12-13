"""Persistent historian for the independent virtual process only."""
import csv
import io
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from model import Twin


def utc():
    return datetime.now(timezone.utc).isoformat(timespec='milliseconds')


class Historian:
    def __init__(self, path):
        path = Path(path); path.parent.mkdir(parents=True, exist_ok=True)
        self.db = sqlite3.connect(path)
        self.db.execute('PRAGMA foreign_keys=ON')
        self.db.execute('PRAGMA journal_mode=WAL')
        self.db.executescript('''
        CREATE TABLE IF NOT EXISTS runs(id INTEGER PRIMARY KEY, created_utc TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS samples(run_id INTEGER REFERENCES runs(id), tick INTEGER, simulated_s REAL, recorded_utc TEXT, mode TEXT, level1 REAL, level2 REAL, level3 REAL, setpoint REAL, inlet REAL, transfer1 REAL, transfer2 REAL, outlet REAL, output_pct REAL, error_m REAL, iae REAL, balance_error REAL, alarm_mask INTEGER, PRIMARY KEY(run_id,tick));
        CREATE TABLE IF NOT EXISTS events(id INTEGER PRIMARY KEY, run_id INTEGER REFERENCES runs(id), simulated_s REAL, recorded_utc TEXT, kind TEXT, old_mask INTEGER, new_mask INTEGER, detail TEXT);
        ''')
    def new_run(self):
        with self.db:
            return self.db.execute('INSERT INTO runs(created_utc) VALUES (?)',(utc(),)).lastrowid
    def sample(self, m):
        with self.db:
            self.db.execute('INSERT OR IGNORE INTO samples VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',(m.run_id,m.ticks,m.t,utc(),m.mode,*m.levels,m.sp,*m.q,m.output/.2*100,m.sp-m.levels[0],m.iae,m.balance_error,m.mask))
    def event(self,m,kind,old,new,detail=''):
        with self.db:
            self.db.execute('INSERT INTO events(run_id,simulated_s,recorded_utc,kind,old_mask,new_mask,detail) VALUES (?,?,?,?,?,?,?)',(m.run_id,m.t,utc(),kind,old,new,detail))
    def runs(self):
        return [dict(id=r[0],created_utc=r[1]) for r in self.db.execute('SELECT id,created_utc FROM runs ORDER BY id DESC')]
    def summary(self, run):
        samples=self.db.execute('SELECT count(*) FROM samples WHERE run_id=?',(run,)).fetchone()[0]
        events=self.db.execute('SELECT count(*) FROM events WHERE run_id=?',(run,)).fetchone()[0]
        recent=[dict(time=r[0],kind=r[1],old=r[2],new=r[3],detail=r[4]) for r in self.db.execute('SELECT simulated_s,kind,old_mask,new_mask,detail FROM events WHERE run_id=? ORDER BY id DESC LIMIT 12',(run,))]
        rows=[list(r) for r in self.db.execute('SELECT simulated_s,level1,level2,level3,setpoint FROM samples WHERE run_id=? ORDER BY tick DESC LIMIT 600',(run,))][::-1]
        return dict(run=run,samples=samples,events=events,recent=recent,history=rows)
    def export(self, table, run):
        if table not in ('samples','events'): raise ValueError('Invalid export')
        cur=self.db.execute(f'SELECT * FROM {table} WHERE run_id=? ORDER BY '+('tick' if table=='samples' else 'id'),(run,))
        out=io.StringIO(); w=csv.writer(out); w.writerow([x[0] for x in cur.description]); w.writerows(cur); return out.getvalue().encode('utf-8')


class LoggedTwin(Twin):
    def __init__(self, historian):
        self.historian=historian
        super().__init__()
    def reset(self):
        if hasattr(self,'run_id'):
            self.historian.event(self,'RESET',self.mask,self.mask,'Previous experiment closed')
        self.run_id=self.historian.new_run()
        super().reset()
        self.historian.event(self,'NEW_RUN',0,0,'Initial virtual conditions')
    def record(self):
        super().record(); self.historian.sample(self)
    def diagnose(self):
        old=self.mask; super().diagnose()
        if old!=self.mask:
            self.historian.event(self,'ALARM_CHANGE',old,self.mask,f'Raised {self.mask & ~old}; cleared {old & ~self.mask}')
    def snapshot(self):
        s=super().snapshot(); s['run_id']=self.run_id; return s
    def acknowledge(self):
        self.unack=False; self.historian.event(self,'ACK',self.mask,self.mask,'Acknowledgement only; no fault cleared')
