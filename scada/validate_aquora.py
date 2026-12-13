"""AQUORA M10: reproducible tests of the independent software simulator.
Run from scada/. Writes only validation/; never opens the production database.
"""
import csv
import json
import math
import random
from pathlib import Path
from model import Twin


def main():
    out = Path(__file__).resolve().parent / 'validation'
    out.mkdir(exist_ok=True)
    checks = []
    def check(name, passed, detail):
        checks.append({'test': name, 'passed': bool(passed), 'detail': detail})
        print(f"{'PASS' if passed else 'FAIL'} | {name} | {detail}")

    # Reference PI run. The observation horizon ends before downstream tanks fill.
    m = Twin(); m.running = True
    rows = []
    for tick in range(3001):
        if tick: m.step()
        rows.append([m.t, *m.levels, m.sp, m.output, m.balance_error, m.mask])
    levels = [r[1] for r in rows]
    peak = max(levels)
    last_outside = max((i for i,x in enumerate(levels) if abs(x-2.5) > .05), default=-1)
    settling = rows[last_outside+1][0] if last_outside+1 < len(rows) else None
    at180 = rows[1800][1]
    max_res = max(r[6] for r in rows)
    overshoot = max(0,peak-2.5)/1.5*100
    check('PI tracking at 180 s', abs(at180-2.5)<=.05, f'{at180:.6f} m')
    check('Settling within +/-0.05 m through 300 s', settling is not None and settling <=180, f'{settling} simulated s')
    check('Downstream analytical levels at 300 s', all(abs(x-4)<1e-8 for x in m.levels[1:]), str(m.levels[1:]))
    check('Reference run volume balance', max_res < 1e-6, f'{max_res:.3e} m^3')
    check('PI output bounds', all(0<=r[5]<=.2 for r in rows), '0 to 0.2 m^3/s')
    with (out/'pi_reference.csv').open('w',newline='',encoding='utf-8') as f:
        w=csv.writer(f); w.writerow(['simulated_s','tk101_m','tk102_m','tk103_m','setpoint_m','pi_request_m3_s','balance_error_m3','alarm_mask']); w.writerows(rows)

    # Extended run: validate alarm onset and bounded storage, not plant-wide regulation.
    alarm_time=None; long_res=0
    for _ in range(7000):
        m.step()
        long_res=max(long_res,m.balance_error)
        if alarm_time is None and m.mask&1: alarm_time=m.t
    check('High-level alarm onset', alarm_time is not None and abs(alarm_time-350)<=.11, f'{alarm_time} simulated s')
    check('Extended run capacity and balance', all(-1e-9<=v<=10+1e-9 for v in m.v) and long_res<1e-6, f'{m.t:.0f} s; residual {long_res:.3e}')

    # Seeded experiments covering virtual flows and boundary conditions.
    rng=random.Random(20261213); worst=0.; valid=True
    scenarios=40; steps=1000
    for _ in range(scenarios):
        a=Twin(); a.configure('Manual',2.5,[rng.uniform(0,.2) for _ in range(4)],False); a.running=True
        for _ in range(steps):
            a.step(); worst=max(worst,a.balance_error)
            valid=valid and all(math.isfinite(v) and -1e-9<=v<=10+1e-9 for v in a.v) and a.balance_error<1e-6 and all(-1e-9<=q<=.2+1e-9 for q in a.q)
    check('Seeded virtual-flow stress checks', valid, f'{scenarios} experiments / {scenarios*steps} steps; residual {worst:.3e}')
    a=Twin(); a.running=True; a.step(); a.sensor_fault=True; a.flow_fault=True; a.diagnose()
    check('Combined fault mask', a.mask==12 and a.unack, f'mask={a.mask}')
    a.unack=False; a.diagnose()
    check('Acknowledgement does not clear active faults', a.mask==12 and not a.unack, f'mask={a.mask}')
    a.sensor_fault=a.flow_fault=False; a.diagnose()
    check('Fault clearance', a.mask==0, f'mask={a.mask}')
    summary={'scope':'Independent Python model only; not PLC connectivity or physical plant validation','reference_horizon_s':300,'initial_level_m':1,'setpoint_m':2.5,'peak_level_m':peak,'overshoot_percent_of_step':overshoot,'settling_s_observed_through_300s':settling,'level_at_180s_m':at180,'reference_max_balance_error_m3':max_res,'high_alarm_s':alarm_time,'stress_scenarios':scenarios,'stress_steps':scenarios*steps,'stress_max_balance_error_m3':worst,'passed':sum(c['passed'] for c in checks),'total':len(checks),'checks':checks}
    (out/'validation_summary.json').write_text(json.dumps(summary,indent=2),encoding='utf-8')
    print(f"\n{summary['passed']}/{summary['total']} M10 checks passed. Reports: {out}")
    print(f'Peak: {peak:.6f} m; overshoot: {overshoot:.3f}%; observed settling: {settling} s')
    return 0 if summary['passed']==summary['total'] else 1

if __name__=='__main__':
    raise SystemExit(main())
