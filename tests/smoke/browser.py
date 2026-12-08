"""UI tests against explicit API fixtures, not database integration evidence."""
import json, threading, os
from pathlib import Path
from functools import partial
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[2]
class Quiet(SimpleHTTPRequestHandler):
 def log_message(self,*args): pass
server=ThreadingHTTPServer(('127.0.0.1',0),partial(Quiet,directory=str(root/'frontend')))
threading.Thread(target=server.serve_forever,daemon=True).start()
employees=[dict(id=1,firstName='<img src=x onerror=alert(1)>',lastName='Synthetic',email='browser@example.test',department='Engineering',salary=85000,hireDate='2024-01-01')]
with sync_playwright() as p:
 options={'headless':True}
 if os.getenv('CHROME_BIN'): options['executable_path']=os.environ['CHROME_BIN']
 elif Path('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome').exists(): options['executable_path']='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
 browser=p.chromium.launch(**options)
 page=browser.new_page(viewport={'width':1440,'height':1000})
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 def api(route):
  url=route.request.url
  if '/application/info' in url: data={'version':'1.0.0','environment':'browser-fixture'}
  elif '/actuator/health' in url: data={'status':'UP'}
  elif '/dashboard/summary' in url: data={'totalEmployees':len(employees),'totalDepartments':1,'departments':[{'name':'Engineering','count':len(employees)}]}
  elif route.request.method=='POST':
   value=route.request.post_data_json;value['id']=2;employees.append(value);route.fulfill(status=201,json=value);return
  else: data={'content':employees,'totalElements':len(employees),'totalPages':1}
  route.fulfill(json=data)
 page.route('**/api/**',api);page.route('**/actuator/**',api)
 page.goto('http://127.0.0.1:'+str(server.server_port))
 page.get_by_text('1 employees',exact=True).wait_for()
 assert page.locator('#rows img').count()==0,'Untrusted text must not render as HTML'
 page.get_by_role('button',name='+ Add employee').click()
 page.locator('[name=firstName]').fill('Browser')
 page.locator('[name=lastName]').fill('Fixture')
 page.locator('[name=email]').fill('fixture@example.test')
 page.locator('[name=department]').fill('Engineering')
 page.locator('[name=salary]').fill('50000')
 page.locator('[name=hireDate]').fill('2024-01-01')
 page.get_by_role('button',name='Save employee').click()
 page.get_by_text('Employee saved',exact=True).wait_for()
 assert len(employees)==2
 assert page.locator('dialog[open]').count()==0
 (root/'reports').mkdir(exist_ok=True)
 page.screenshot(path=str(root/'reports/frontend-desktop.png'),full_page=True)
 page.set_viewport_size({'width':390,'height':844})
 page.screenshot(path=str(root/'reports/frontend-mobile.png'),full_page=True)
 assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth'),'Page overflows mobile viewport'
 assert not errors,errors
 browser.close()
server.shutdown()
print('PASS: browser fixture loading, safe text rendering, add form submission, dialog, desktop/mobile screenshots; APIs were mocked')
