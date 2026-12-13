import unittest
from model import Twin
class TestTwin(unittest.TestCase):
    def test_initial(self):
        m=Twin(); self.assertEqual(m.levels,[1,1,1]); self.assertEqual(m.balance_error,0)
    def test_pi(self):
        m=Twin(); m.running=True; m.step(1800); self.assertLess(abs(m.levels[0]-2.5),.05)
    def test_bounds_and_balance(self):
        m=Twin(); m.running=True; m.step(30000); self.assertTrue(all(-1e-9<=v<=10+1e-9 for v in m.v)); self.assertLess(m.balance_error,1e-6)
    def test_high_alarm(self):
        m=Twin(); m.running=True; m.step(3600); self.assertTrue(m.mask&1)
    def test_fault_ack(self):
        m=Twin(); m.sensor_fault=True; m.diagnose(); self.assertEqual(m.mask,4); self.assertTrue(m.unack); m.unack=False; m.diagnose(); self.assertFalse(m.unack); self.assertEqual(m.mask,4)
    def test_flow_fault(self):
        m=Twin(); m.running=True; m.step(); m.flow_fault=True; m.diagnose(); self.assertTrue(m.mask&8)
    def test_stop_reset(self):
        m=Twin(); m.running=True; m.step(100); m.stop(); old=m.v[:]; m.step(100); self.assertEqual(m.v,old); self.assertEqual(m.q,[0]*4); m.reset(); self.assertEqual(m.t,0); self.assertEqual(m.v,[2]*3)
    def test_manual(self):
        m=Twin(); m.configure('Manual',2.5,[.08,.04,.02,.01],False); m.running=True; m.step(); self.assertAlmostEqual(m.q[0],.08); self.assertAlmostEqual(m.v[0],2.004)
    def test_config_guard(self):
        m=Twin(); m.running=True
        with self.assertRaises(ValueError): m.configure('Manual',2.5,[0]*4,False)
    def test_invalid_range(self):
        m=Twin()
        with self.assertRaises(ValueError): m.configure('Manual',2.5,[0,0,0,.3],False)
if __name__=='__main__': unittest.main()
