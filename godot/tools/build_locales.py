"""Compile the reviewed parallel text table into runtime locale dictionaries."""
from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
sources=json.loads((root/'tools/locale_sources.json').read_text())
lookup={e['id']:e['source'] for e in sources}
rows={}
for line in (root/'tools/locale_rows.tsv').read_text().splitlines():
 if not line or line.startswith('#'):continue
 columns=line.split('|');assert len(columns)==6,(line[:100],len(columns))
 id=int(columns[0]);assert id not in rows,('duplicate',id)
 rows[id]=[x.replace('\\n','\n').replace('\\s',' ') for x in columns[1:]]
proper=set(range(156,353))|{146,148,150,152,154,450,455,605,606,622,625,713,860,862,864,866,871,873,876,878}
proper|={884,885,886,890,891,892,893,894,895}
fmt=re.compile(r'%[-+0-9.]*[sdf]')
missing=[e for e in sources if e['id'] not in rows and e['id'] not in proper]
for locale,column in zip(['en','it','de','es','ru'],range(5)):
 data={}
 for id,values in rows.items():
  source=lookup[id];target=values[column]
  assert fmt.findall(source)==fmt.findall(target),(id,locale,fmt.findall(source),fmt.findall(target))
  data[source]=target
  if source.strip()!=source:data.setdefault(source.strip(),target.strip())
 # Whole galaxy names retain word order, without translating proper ship/captain names.
 for left in range(34,44):
  for right in range(44,54): data[lookup[left]+' '+lookup[right]]=rows[left][column]+' '+rows[right][column]
 data['%s UZMANLIĞI']=['%s SPECIALIZATION','SPECIALIZZAZIONE: %s','SPEZIALISIERUNG: %s','ESPECIALIDAD: %s','СПЕЦИАЛИЗАЦИЯ: %s'][column]
 data['%s SINIFI']='%s '+['CLASS','CLASSE','KLASSE','CLASE','КЛАСС'][column]
 # Keep dynamic compound fields as complete templates. Splitting their
 # slash-separated counters or multiline prefixes loses the original key.
 position='GALAKSİ %03d / 100 · STAGE %02d / 10'
 stop=' · BAKIM %d/3 · SEFER KAYDI MANUEL'
 data[position+stop]=data[position]+data[stop]
 for prefix in ['120 güç / 100 hız, son galaksiye dek.\nToplu ücret: ', 'MODÜLÜ TAK · ']:
  data[prefix+'%s']=data[prefix]+'%s'
 (root/'data/locales'/f'{locale}.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
print('Translated rows:',len(rows),'intentional proper/technical names:',len(proper),'missing:',len(missing))
for e in missing:print(e['id'],e['source'].replace('\n','\\n'))
