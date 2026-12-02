import hashlib,json,zipfile
from pathlib import Path
P=Path(__file__).resolve().parents[1];A=P/'Artifacts';A.mkdir(exist_ok=True)
files=[]
for name in ['Sources','Resources','Tools','SmoothieBook.xcodeproj']:
 files += [x for x in (P/name).rglob('*') if x.is_file() and 'xcuserdata' not in x.parts and x.name!='.DS_Store' and '__pycache__' not in x.parts]
files += [x for x in [P/'README.md',P/'REPORT.md',P/'StoreMetadata.json',P/'.gitignore',P/'QA/Checks.swift'] if x.exists()]
files += list((P/'QA').glob('*.json'))
for base in ['Screenshots','VerifiedLogs']:
 if (P/'QA'/base).exists():files += [x for x in (P/'QA'/base).rglob('*') if x.is_file()]
with zipfile.ZipFile(A/'SmoothieBook-Source.zip','w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for f in sorted(set(files)):z.write(f,'SmoothieBook/'+str(f.relative_to(P)))
archives=sorted(A.glob('SmoothieBook-unsigned-*.xcarchive'),key=lambda x:x.stat().st_mtime)
if archives:
 archive=archives[-1]
 with zipfile.ZipFile(A/'SmoothieBook-UnsignedArchive.zip','w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
  for f in sorted(archive.rglob('*')):
   if f.is_file():z.write(f,archive.name+'/'+str(f.relative_to(archive)))
manifest={f.name:{'sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'bytes':f.stat().st_size} for f in [A/'SmoothieBook-Source.zip',A/'SmoothieBook-UnsignedArchive.zip'] if f.exists()}
(A/'Delivery.json').write_text(json.dumps(manifest,indent=2)+'\n');print(json.dumps(manifest,indent=2))
