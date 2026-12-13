"""Independent, dimensioned software model; no PLC or hardware connection."""
from collections import deque
from math import isfinite


def clamp(x, low, high):
    return max(low, min(high, x))


class Twin:
    dt = .1
    area = 2.
    capacity = 10.
    max_flow = .2
    def __init__(self):
        self.reset()
    def reset(self):
        self.running = False
        self.mode = 'Automatic'
        self.pid_enabled = True
        self.sp = 2.5
        self.manual = [0., 0., 0., 0.]
        self.v = [2., 2., 2.]
        self.q = [0.]*4
        self.ticks = 0
        self.inlet = self.outlet = self.integral = self.iae = 0.
        self.output = 0.
        self.sensor_fault = self.flow_fault = False
        self.mask = self.count = 0
        self.unack = False
        self.events = deque(maxlen=200)
        self.history = deque(maxlen=600)
        self.pid_ticks = 0
        self.record()
    @property
    def t(self): return self.ticks*self.dt
    @property
    def levels(self): return [v/self.area for v in self.v]
    @property
    def balance_error(self): return abs(sum(self.v)-(6+self.inlet-self.outlet))
    def configure(self, mode, sp, manual, pid_enabled):
        if self.running: raise ValueError('Stop the virtual simulation before configuring.')
        if mode not in ('Automatic','Manual'): raise ValueError('Invalid mode')
        sp = float(sp); manual = [float(x) for x in manual]
        if len(manual)!=4 or not all(isfinite(x) and 0<=x<=.2 for x in manual): raise ValueError('Four virtual flows must be between 0 and 0.2.')
        if not isfinite(sp) or not .5<=sp<=4.5: raise ValueError('Setpoint must be 0.5–4.5 m.')
        self.mode, self.sp, self.manual, self.pid_enabled = mode, sp, manual, bool(pid_enabled)
    def stop(self):
        self.running=False; self.q=[0.]*4; self.output=self.integral=0.; self.pid_ticks=0; self.diagnose()
    def step(self, n=1):
        if not self.running: return
        for _ in range(n):
            e=self.sp-self.levels[0]
            if self.mode=='Automatic':
                q=[.1,.06,.04,.02]
                if self.pid_enabled:
                    candidate=self.integral+.0032*e*self.dt
                    raw=.06+.16*e+candidate
                    if 0<=raw<=.2 or (raw>.2 and e<0) or (raw<0 and e>0): self.integral=candidate
                    self.output=clamp(.06+.16*e+self.integral,0,.2)
                    q[0]=self.output; self.iae+=abs(e)*self.dt; self.pid_ticks+=1
                else: self.output=self.integral=0.; self.pid_ticks=0
            else: q=self.manual[:]; self.output=self.integral=0.; self.pid_ticks=0
            a,b,c=self.v; dt=self.dt
            d=[min(q[0]*dt,max(0,10-a)), min(q[1]*dt,max(0,a),max(0,10-b)), min(q[2]*dt,max(0,b),max(0,10-c)), min(q[3]*dt,max(0,c))]
            self.v=[a+d[0]-d[1],b+d[1]-d[2],c+d[2]-d[3]]
            self.q=[x/dt for x in d]; self.inlet+=d[0]; self.outlet+=d[3]; self.ticks+=1
            self.diagnose()
            if self.ticks%10==0: self.record()
    def diagnose(self):
        p=[v*10 for v in self.v]
        bits=[max(p)>=90,min(p)<=10,self.sensor_fault,self.running and self.flow_fault and self.q[0]>.01,self.balance_error>=1e-6,self.running and self.mode=='Automatic' and self.pid_enabled and self.pid_ticks>=1800 and abs(self.sp-self.levels[0])>.2]
        mask=sum((1<<i) for i,on in enumerate(bits) if on)
        new=mask & ~self.mask
        if new:
            self.count+=1; self.unack=True
            self.events.append({'time':self.t,'new_mask':new,'active_mask':mask})
        self.mask=mask
    def record(self): self.history.append([self.t,*self.levels,self.sp])
    def snapshot(self):
        currents=[4+16*v/10 for v in self.v]+[4+16*q/.2 for q in self.q]+[7.2,12.]
        return dict(time=self.t, running=self.running, mode=self.mode, pid_enabled=self.pid_enabled, sp=self.sp, levels=self.levels, volumes=self.v, flows=self.q, manual=self.manual, output=self.output/.2*100, error=self.sp-self.levels[0], iae=self.iae, balance_error=self.balance_error, model_ok=self.balance_error<1e-6 and all(-1e-9<=v<=10+1e-9 for v in self.v), currents=currents, mask=self.mask,count=self.count,unack=self.unack,events=list(self.events),history=list(self.history),sensor_fault=self.sensor_fault,flow_fault=self.flow_fault)
