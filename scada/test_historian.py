import csv, io, tempfile, unittest
from pathlib import Path
from historian import Historian, LoggedTwin

class TestHistorian(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory(); self.path=Path(self.tmp.name)/'data.db'; self.h=Historian(self.path); self.m=LoggedTwin(self.h)
    def tearDown(self):
        self.h.db.close(); self.tmp.cleanup()
    def test_sample_cadence(self):
        self.m.running=True; self.m.step(25); self.assertEqual(self.h.summary(self.m.run_id)['samples'],3)
    def test_alarm_transition_and_ack(self):
        self.m.sensor_fault=True; self.m.diagnose(); self.m.acknowledge(); self.assertEqual(self.m.mask,4); self.m.sensor_fault=False; self.m.diagnose()
        events=self.h.summary(self.m.run_id)['recent']; self.assertEqual([x['kind'] for x in events],['ALARM_CHANGE','ACK','ALARM_CHANGE','NEW_RUN']); self.assertEqual(events[0]['new'],0)
    def test_reset_retains_history(self):
        self.m.running=True; self.m.step(10); old=self.m.run_id; self.m.reset(); self.assertNotEqual(old,self.m.run_id); self.assertEqual(self.h.summary(old)['samples'],2)
    def test_reopen(self):
        old=self.m.run_id; self.m.running=True; self.m.step(20); self.h.db.close(); self.h=Historian(self.path); self.assertEqual(self.h.summary(old)['samples'],3); self.assertNotEqual(LoggedTwin(self.h).run_id,old)
    def test_csv(self):
        rows=list(csv.DictReader(io.StringIO(self.h.export('samples',self.m.run_id).decode()))); self.assertEqual(len(rows),1); self.assertEqual(float(rows[0]['level1']),1.)
    def test_paused_no_duplicate_samples(self):
        self.m.step(100); self.assertEqual(self.h.summary(self.m.run_id)['samples'],1)
