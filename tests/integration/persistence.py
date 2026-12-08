"""Requires existing port-forward; explicitly approved by wrapper."""
import os,sys,time,subprocess
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'e2e'))
# Do not import lifecycle.py, which intentionally executes its full lifecycle.
import urllib.request,json,uuid
base=os.getenv('BASE_URL','http://127.0.0.1:8080')
def call(path,method='GET',body=None):
 with urllib.request.urlopen(urllib.request.Request(base+path,data=json.dumps(body).encode() if body else None,method=method,headers={'Content-Type':'application/json'}),timeout=10) as r:
  data=r.read();return json.loads(data) if data else None
employee={'firstName':'Persistent','lastName':'Synthetic','email':str(uuid.uuid4())+'@example.test','department':'QA','salary':1,'hireDate':'2024-01-01'}
e=call('/api/employees','POST',employee)
try:
 subprocess.run(['kubectl','-n','portal','delete','pod','postgresql-0','--wait=true','--timeout=120s'],check=True,timeout=130)
 subprocess.run(['kubectl','-n','portal','rollout','status','statefulset/postgresql','--timeout=180s'],check=True,timeout=190)
 for n in range(30):
  try:
   assert call('/api/employees/'+str(e['id']))['email']==employee['email'];break
  except Exception:
   if n==29: raise
   time.sleep(2)
 print('PASS: synthetic employee survived PostgreSQL pod restart')
finally:
 call('/api/employees/'+str(e['id']),'DELETE')
