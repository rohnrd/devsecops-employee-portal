"""Read-only full-profile checks of real targets, loaded alerts and Grafana dashboards."""
import json,subprocess,base64

def kubectl(*args,stdin=None):
 return subprocess.run(['kubectl',*args],input=stdin,capture_output=True,text=True,check=True,timeout=30).stdout

def get(url,config=None):
 args=['-n','portal','exec']
 if config:args.append('-i')
 args+=['deploy/employee-portal','--','curl','-fsS','--max-time','15']
 if config:args+=['--config','-']
 args.append(url)
 return json.loads(kubectl(*args,stdin=config))

prom='http://monitoring-kube-prometheus-prometheus.monitoring.svc:9090'
targets=get(prom+'/api/v1/targets')['data']['activeTargets']
for service,namespace in [('employee-portal','portal'),('postgres-exporter','portal'),('vault','vault')]:
 matching=[t for t in targets if t['labels'].get('service')==service and t['labels'].get('namespace')==namespace]
 assert matching and all(t['health']=='up' for t in matching),f'Target unavailable: {namespace}/{service}'
 print('Target UP:',namespace+'/'+service)
rules=get(prom+'/api/v1/rules')['data']['groups']
loaded={rule['name'] for group in rules for rule in group['rules']}
assert {'ApplicationInstanceDown','HighHttpServerErrorRate','HighResponseLatency','JVMHeapMemoryHigh','PostgreSQLDatabaseDown'}<=loaded
print('Required alert rules loaded')
# Secret is read into memory, never printed or passed through command-line arguments.
secret=json.loads(kubectl('-n','monitoring','get','secret','grafana-admin','-o','json'))['data']
user=base64.b64decode(secret['username']).decode();password=base64.b64decode(secret['password']).decode()
header=base64.b64encode((user+':'+password).encode()).decode()
config='header = "Authorization: Basic '+header+'"\n'
dashboards=get('http://monitoring-grafana.monitoring.svc/api/search?type=dash-db',config)
uids={d['uid'] for d in dashboards}
assert {'city-'+str(n) for n in range(6)}<=uids,'Six portal dashboards not provisioned'
print('Six Grafana dashboards provisioned; inspect real metric series for data completeness')
