from pathlib import Path
import sqlite3,csv
db=sqlite3.connect(':memory:',isolation_level=None)
db.executescript((Path(__file__).parent/'seed.sql').read_text(encoding='utf-8'))
def expected_error(sql):
    try:db.execute(sql)
    except sqlite3.Error as e: print(type(e).__name__+': '+str(e))
    else: raise AssertionError('Expected an error')

expected_error('CREATE TABLE clients(id INTEGER)')
db.execute('CREATE TABLE tools_stage(name TEXT NOT NULL,category TEXT NOT NULL,price_per_day INTEGER NOT NULL)')
rows=[('Стремянка 2 м','высота',110),('Перфоратор SDS-Plus','электро',420),('Стремянка 3 м','высота',130)]
db.executemany('INSERT INTO tools_stage VALUES(?,?,?)',rows)
print('First import:',db.execute('SELECT COUNT(*) FROM tools_stage').fetchone()[0])
db.executemany('INSERT INTO tools_stage VALUES(?,?,?)',rows)
print('Repeated import without clearing:',db.execute('SELECT COUNT(*) FROM tools_stage').fetchone()[0])
db.execute('DELETE FROM tools_stage')
db.executemany('INSERT INTO tools_stage VALUES(?,?,?)',rows)
print('After clearing and reimport:',db.execute('SELECT COUNT(*) FROM tools_stage').fetchone()[0])
bad=list(csv.reader(['Стремянка 2 мвысота,110']))[0]
print('Malformed CSV fields:',len(bad),'expected 3; run.py rejects the batch before insertion')
assert len(bad)!=3
