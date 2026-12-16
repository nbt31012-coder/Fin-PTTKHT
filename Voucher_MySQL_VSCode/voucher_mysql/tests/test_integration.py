"""Chạy python tests/test_integration.py <file SQL gốc> để test cục bộ, không đụng MySQL thật."""
import pathlib, re, sqlite3, sys, tempfile
from datetime import datetime
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
from app import create_app
from app.modules.voucher import repositories, validators
from unittest.mock import patch
from app.extensions import db
from sqlalchemy import text

def main(sql_path):
    sql=pathlib.Path(sql_path).read_text(encoding="utf-8-sig")
    sql=re.sub(r'^(?:CREATE DATABASE|USE |SET NAMES|CREATE UNIQUE INDEX).*?;\s*$', '', sql,flags=re.M)
    sql=sql.replace(' ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci','').replace('START TRANSACTION;','BEGIN TRANSACTION;')
    with tempfile.TemporaryDirectory() as d:
        f=pathlib.Path(d)/'test.sqlite'
        with sqlite3.connect(str(f)) as conn:conn.executescript(sql)
        app=create_app({'TESTING':True,'SQLALCHEMY_DATABASE_URI':'sqlite:///'+str(f)})
        with patch.object(repositories,'now',return_value=datetime(2026,12,16,16,0)),patch.object(validators,'now',return_value='2026-12-16T09:00:00+00:00'):
            c=app.test_client()
            s=c.get('/api/state').json
            assert (len(s['members']),len(s['vouchers']),len(s['owned']),len(s['exchanges']))==(14,16,37,17)
            def act(a):return c.post('/api/action',json=a).json
            def getstate():return c.get('/api/state').json
            def balance(s):return s['members'][0]['balance']
            def stock(s):return next(v['stock'] for v in s['vouchers'] if v['id']=='VC07')
            a={'type':'exchange','id':'VC07','tx':'TEST-EX-001'}
            r=act(a);assert r['result']['ok'];s1=r['state']
            assert balance(s1)==balance(s)-1000 and stock(s1)==stock(s)-1 and len(s1['owned'])==38 and len(s1['exchanges'])==18
            assert act(a)['result']['ok'] and balance(getstate())==balance(s1)
            assert not act({'type':'exchange','id':'VC08','tx':'TEST-EX-002'})['result']['ok']
            assert not act({'type':'reset'})['result']['ok']
            with patch.object(repositories,'issue',side_effect=ValueError('test rollback')):
                r=c.post('/api/action',json={'type':'exchange','id':'VC07','tx':'TEST-ROLLBACK'})
                assert r.status_code==409
            assert balance(getstate())==balance(s1) and stock(getstate())==stock(s1)
            assert act({'type':'grant'})['result']['ok']
            n=len(getstate()['owned'])
            assert act({'type':'grant'})['result']['ok'] and len(getstate()['owned'])==n
            print('PASS: dữ liệu gốc, đổi Xu, chống trùng, hết suất, rollback, cấp theo hạng không trùng, chặn reset.')
        with app.app_context():db.engine.dispose()
if __name__=='__main__':main(sys.argv[1])
