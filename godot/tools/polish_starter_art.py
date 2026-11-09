"""Add clipped hull fasteners and light channels without altering silhouettes."""
from pathlib import Path
import xml.etree.ElementTree as ET
ET.register_namespace('', 'http://www.w3.org/2000/svg')
ns='{http://www.w3.org/2000/svg}'
root=Path(__file__).resolve().parents[1]/'assets/ships'
for name in ['kestrel','aegis','ravager']:
 p=root/(name+'.svg');svg=ET.fromstring(p.read_text())
 for child in list(svg):
  if child.attrib.get('id') in ['finish-clip','finish-detail']:svg.remove(child)
 clip=ET.SubElement(svg,ns+'clipPath',{'id':'finish-clip'})
 for shape in list(svg):
  if shape.tag in [ns+'path',ns+'polygon',ns+'rect']:
   item=ET.SubElement(clip,shape.tag,{k:v for k,v in shape.attrib.items() if k in ['d','points','x','y','width','height']})
 group=ET.SubElement(svg,ns+'g',{'id':'finish-detail','clip-path':'url(#finish-clip)'})
 for x in [-86,-64,-42,-20,2,24,46,68]:
  for sign in [-1,1]:
   for y in [19,44,66]:
    ET.SubElement(group,ns+'circle',{'cx':str(x),'cy':str(sign*y),'r':'.85','fill':'#c7d9e2','opacity':'.62'})
    ET.SubElement(group,ns+'path',{'d':f'M{x-4} {sign*y+3}h8','stroke':'#081e30','stroke-width':'.7','opacity':'.7'})
 p.write_text(ET.tostring(svg,encoding='unicode'))
print('Polished three starter hulls; silhouettes and colors retained.')
