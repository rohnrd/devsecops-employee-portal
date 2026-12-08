"""Offline integration contract checks; do not substitute for running workloads."""
from pathlib import Path
import json,re,xml.etree.ElementTree as ET
r=Path(__file__).resolve().parents[2]
ET.parse(r/'backend/pom.xml')
for p in r.rglob('*.json'): json.loads(p.read_text())
html=(r/'frontend/index.html').read_text();js=(r/'frontend/js/app.js').read_text()
assert 'innerHTML' not in js
for identifier in re.findall(r"\$\('([^']+)'\)",js): assert f'id="{identifier}"' in html,identifier
for p in (r/'helm/portal-chart/dashboards').glob('*.json'): assert p.read_bytes()==(r/'monitoring/dashboards'/p.name).read_bytes()
for script in re.findall(r'scripts/([a-z-]+)\.sh',(r/'Makefile').read_text()): assert (r/'scripts'/(script+'.sh')).is_file(),script
assert '../../gitops/application-values.yaml' in (r/'gitops/argo-application.yaml').read_text()
print('PASS: XML, JSON, DOM references, safe rendering, dashboard parity, Makefile scripts and GitOps path')
