import argparse,hashlib,json,re,plistlib,subprocess
from pathlib import Path
P=Path(__file__).resolve().parents[1];F=P.parents[3]
parser=argparse.ArgumentParser()
parser.add_argument('--bundle',type=Path,help='Audit compiled app and widget localization resources')
args=parser.parse_args()
locale_sets={}
for path in sorted((P/'Resources').glob('*.lproj/Localizable.strings')):
 l=path.parent.stem
 locale_sets[l]=set(re.findall(r'^"([\w.-]+)"',path.read_text(),re.M))

def localized_plist(path):
 return json.loads(subprocess.check_output(['plutil','-convert','json','-o','-',str(path)]))

if args.bundle:
 markets={
  'en-US':'en','en-GB':'en','en-CA':'en','en-AU':'en','fr-CA':'fr-CA','de-DE':'de','fr-FR':'fr',
  'it-IT':'it','nl-NL':'nl','ja-JP':'ja','ko-KR':'ko','sv-SE':'sv','da-DK':'da','nb-NO':'nb','fi-FI':'fi',
 }
 localized_markets=set(markets.values())|{'es','pt-BR'}
 payload_languages=localized_markets-{'fr-CA'}
 source=P/'Resources'
 app=args.bundle.resolve()
 widgets=sorted((app/'PlugIns').glob('*.appex'))
 assert len(widgets)==1,widgets
 results={}
 obsolete_brand=re.compile(r'Smoothie[-\s]+Book|Sweethie[-\u00a0]Book',re.I)
 format_argument=re.compile(r'%(?:[12]\$)?@')
 for bundle in [app]+widgets:
  info=localized_plist(bundle/'Info.plist')
  expected_info_keys={'CFBundleDisplayName'}
  if bundle==app:
   expected_info_keys.update({'NSRemindersUsageDescription','NSRemindersFullAccessUsageDescription'})
  assert info['CFBundleDevelopmentRegion']=='en',bundle
  assert info['CFBundleDisplayName']=='Sweethie Book',bundle
  assert set(path.parent.stem for path in bundle.glob('*.lproj/Localizable.strings'))==localized_markets,bundle
  assert set(path.parent.stem for path in bundle.glob('*.lproj/InfoPlist.strings'))==localized_markets,bundle
  english=localized_plist(bundle/'en.lproj/Localizable.strings')
  english_info_keys=set(localized_plist(bundle/'en.lproj/InfoPlist.strings'))
  localized={}
  for language in sorted(localized_markets):
   folder=bundle/f'{language}.lproj'
   strings=localized_plist(folder/'Localizable.strings')
   names=localized_plist(folder/'InfoPlist.strings')
   assert set(strings)==locale_sets['en'] and all(strings.values()),(bundle,language)
   if language!='en':
    # Acronyms, measurement units and short words can be identical in both languages.
    untranslated=[key for key,value in strings.items() if value==english[key] and len(value.split())>=4]
    assert not untranslated,(bundle,language,untranslated)
   assert expected_info_keys<=set(names)==english_info_keys and all(names.values()),(bundle,language)
   assert not any(obsolete_brand.search(text) for text in [*strings.values(),*names.values()]),(bundle,language)
   assert 'Sweethie Book' in strings['reminders.note'],(bundle,language)
   assert names['CFBundleDisplayName']==strings['notice']==strings['widgets.name']=='Sweethie Book',(bundle,language)
   assert all('Sweethie Book' in names[key] for key in expected_info_keys),(bundle,language)
   for key in ('challenge.rule','fridge.stock.count','quantity.g','quantity.ml','quantity.min','quantity.kcal'):
    assert sorted(format_argument.findall(strings[key]))==sorted(format_argument.findall(english[key])),(bundle,language,key)
   localized[language]={'interfaceKeys':len(strings),'infoPlistKeys':sorted(names)}
  assert localized_plist(bundle/'fr-CA.lproj/Localizable.strings')['shopping']=='Liste d’épicerie'
  catalogs={}
  for file,count in [('Drinks.json',100),('Pantry.json',24)]:
   source_bytes=(source/file).read_bytes()
   assert (bundle/file).read_bytes()==source_bytes,(bundle,file)
   rows=json.loads(source_bytes)
   ids=[row['id'] for row in rows]
   assert len(set(ids))==len(ids)==count,(bundle,file)
   for language in sorted(payload_languages):
    titles=[row['names'].get(language) for row in rows]
    assert all(titles) and len(set(titles))==count,(bundle,file,language)
    if file=='Drinks.json' and language!='en':
     assert all(row['names'][language]!=row['names']['en'] for row in rows),(bundle,file,language)
   assert all(set(row['names'])==payload_languages for row in rows),(bundle,file)
   catalogs[file]={'ids':len(ids),'languages':sorted(payload_languages),'idSHA256':hashlib.sha256('\n'.join(ids).encode()).hexdigest()}
  results[bundle.name]={'bundleID':info['CFBundleIdentifier'],'displayName':info['CFBundleDisplayName'],
                        'developmentLanguage':info['CFBundleDevelopmentRegion'],'resources':localized,'catalogs':catalogs}
 assert results[app.name]['bundleID']=='com.smoothiebook.app'
 storyboard=localized_plist(app/'Info.plist')['UILaunchStoryboardName']
 launch_nibs=list((app/f'{storyboard}.storyboardc').glob('*.nib'))
 assert any(b'Sweethie Book' in path.read_bytes() for path in launch_nibs)
 assert all(b'Smoothie Book' not in path.read_bytes() for path in launch_nibs)
 output={'marketToResource':markets,'fallback':'en-US','bundles':results,
         'compiledLaunchWordmark':'Sweethie Book',
         'brandCodePoints':[f'U+{ord(letter):04X}' for letter in 'Sweethie Book'],
         'embeddedWatchApp':bool(list(app.glob('Watch/*.app'))),'passed':True}
 destination=P/'QA/tier1-bundle-audit.json'
 destination.write_text(json.dumps(output,ensure_ascii=False,indent=2)+'\n')
 print(f'Passed compiled localization audit for {len(markets)} Tier-1 markets and {len(localized_markets)} resource locales.')
 raise SystemExit(0)

checks={}

for file,expected in [('concepts15nov/README.md','f0134d4bc1eab47d1b8d3e37be06fc510be0744a7dc17b95e258885e08ef7e93'),('concepts15nov/03_slots/03_smoothie_book.md','83995d12ad59c6ced0523801a3758082efba2834e5414217b68773ec6a32f8ef')]:
 checks[file]=hashlib.sha256((F/file).read_bytes()).hexdigest()==expected
swift=list((P/'Sources').glob('*.swift'))+list((P/'QA').glob('*.swift'));checks['swiftFiles']=len(swift);checks['swiftBudget']=len(swift)<=6
source=list((P/'Sources').glob('*'))+list((P/'Tools').glob('*'))+list((P/'Resources').rglob('*'))+list((P/'SmoothieBook.xcodeproj').rglob('*'))
checks['machinePathsInSource']=[str(x.relative_to(P)) for x in source if x.is_file() and re.search(re.escape(str(Path.home())),x.read_text(errors='ignore'))]
proj=(P/'SmoothieBook.xcodeproj/project.pbxproj').read_text();ids=set(re.findall(r'"([A-F0-9]{24})" = \{',proj));collisions=[];compared=0
files=subprocess.run(['rg','--files','--hidden','--no-ignore','-g','project.pbxproj','-g','!**/Artifacts/**','-g','!**/DerivedData/**','-g','!**/node_modules/**','-g','!**/.git/**'],cwd=F/'output',capture_output=True,text=True,check=True).stdout.splitlines()
for name in files:
 p=F/'output'/name
 if P in p.parents:continue
 compared+=1;other=p.read_text(errors='ignore');matches=ids & set(re.findall(r'\b[A-F0-9]{24}\b',other))
 if matches or 'com.smoothiebook.app' in other:collisions.append(str(p.relative_to(F)))
checks['otherProjectsCompared']=compared;checks['identityCollisions']=collisions
text='\n'.join(x.read_text() for x in swift);used=set(re.findall(r'qL\("([\w.]+)"(?=\s*[,)])',text))
used.update('texture.'+k for k in ('light','creamy','thick'))
used.update('challenge.month-'+str(month) for month in range(1,13))
used.update(prefix+k for prefix in ('technique.','method.') for k in ('liquidFirst','softenOats','frozenFruit','blendGreens'))
checks['missingLiteralLocalizations']={l:sorted(used-keys) for l,keys in locale_sets.items()};checks['localeKeyParity']=all(x==locale_sets['en'] for x in locale_sets.values())
checks['forbiddenUIWords']=[]
for l in locale_sets:
 for line in (P/'Resources'/f'{l}.lproj/Localizable.strings').read_text().splitlines():
  value=line.split(' = ',1)[-1]
  if re.search(r'\b(bet|casino|slot|jackpot|odds|cashout|lottery)\b',value,re.I):checks['forbiddenUIWords'].append(line)
recipes=json.loads((P/'Resources/Drinks.json').read_text())
photos={}
for recipe in recipes:
 folder=P/'Resources/Palette.xcassets'/f"{recipe['picture']}.imageset"
 manifest=folder/'Contents.json'
 if manifest.is_file():
  file=folder/json.loads(manifest.read_text())['images'][0]['filename']
  if file.is_file():
   photos[recipe['id']]=hashlib.sha256(file.read_bytes()).hexdigest()
checks['catalogPhotos']=len(photos)
checks['uniqueCatalogPhotos']=len(set(photos.values()))
checks['catalogPhotoCoverage']=len(photos)==len(set(photos.values()))==len(recipes)
checks['appCapabilities']=plistlib.loads((P/'Resources/Leaf.entitlements').read_bytes());checks['widgetCapabilities']=plistlib.loads((P/'Resources/Glass.entitlements').read_bytes())
checks['passed']=all(checks[x] for x in ['swiftBudget','localeKeyParity','catalogPhotoCoverage']) and all(checks[x]==[] for x in ['machinePathsInSource','identityCollisions','forbiddenUIWords']) and all(not x for x in checks['missingLiteralLocalizations'].values()) and all(checks[f] for f in ['concepts15nov/README.md','concepts15nov/03_slots/03_smoothie_book.md'])
(P/'QA/source-audit.json').write_text(json.dumps(checks,ensure_ascii=False,indent=2)+'\n');print(json.dumps(checks,ensure_ascii=False,indent=2));assert checks['passed']
