"""Local-only browser interface. Run python app.py."""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from historian import Historian, LoggedTwin
from urllib.parse import urlsplit, parse_qs

historian=Historian(Path(__file__).parent / "data" / "aquora.sqlite3")
model=LoggedTwin(historian)
class Handler(BaseHTTPRequestHandler):
    def send(self, content, status=200, kind='application/json'):
        if isinstance(content,dict): content=json.dumps(content).encode()
        self.send_response(status); self.send_header('Content-Type',kind); self.send_header('Content-Length',str(len(content))); self.send_header('Cache-Control','no-store'); self.end_headers(); self.wfile.write(content)
    def do_GET(self):
        if self.path=='/': self.send(Path(__file__).with_name('dashboard.html').read_bytes(),kind='text/html; charset=utf-8')
        elif self.path=='/api/state': self.send(model.snapshot())
        elif urlsplit(self.path).path in ('/api/history','/api/export','/api/runs'):
            path=urlsplit(self.path); args=parse_qs(path.query)
            try:
                if path.path=='/api/runs': return self.send({'runs':historian.runs()})
                run=int(args.get('run',[model.run_id])[0])
                if run not in {r['id'] for r in historian.runs()}: raise ValueError('Unknown experiment')
                if path.path=='/api/history': return self.send(historian.summary(run))
                table=args.get('table',['samples'])[0]
                return self.send(historian.export(table,run),kind='text/csv; charset=utf-8')
            except ValueError as e: return self.send({'error':str(e)},400)
        else: self.send({'error':'Not found'},404)
    def do_POST(self):
        if self.path!='/api/action': return self.send({'error':'Not found'},404)
        # Reject cross-origin browser requests; interface is intended for localhost only.
        if self.headers.get('Origin') not in (None,'http://127.0.0.1:8765','http://localhost:8765') or self.headers.get('Content-Type','').split(';')[0]!='application/json': return self.send({'error':'Local JSON requests only'},403)
        try:
            size=int(self.headers.get('Content-Length','0'))
            if not 0<size<=4096: raise ValueError('Invalid request size')
            d=json.loads(self.rfile.read(size)); a=d['action']
            if a=='start': model.running=True
            elif a=='stop': model.stop()
            elif a=='reset': model.reset()
            elif a=='tick': model.step(10)
            elif a=='ack': model.acknowledge()
            elif a=='fault': model.sensor_fault=bool(d['sensor']); model.flow_fault=bool(d['flow']); model.diagnose()
            elif a=='configure': model.configure(d['mode'],d['sp'],d['manual'],d['pid'])
            else: raise ValueError('Unknown action')
            if a in ('start','stop','configure','fault'): historian.event(model,a.upper(),model.mask,model.mask,'Virtual experiment action')
            self.send(model.snapshot())
        except (ValueError, KeyError, TypeError) as e: self.send({'error':str(e)},400)
    def log_message(self,*args): pass
if __name__=='__main__':
    print('AQUORA — independent Python simulation | http://127.0.0.1:8765',flush=True)
    HTTPServer(('127.0.0.1',8765),Handler).serve_forever()
