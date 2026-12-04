import uuid,json
from pathlib import Path
P=Path(__file__).resolve().parents[1];objects={}
def obj(isa,**kw):
 id=uuid.uuid4().hex[:24].upper();objects[id]=dict(isa=isa,**kw);return id
def ref(path,typ):return obj('PBXFileReference',lastKnownFileType=typ,path=path,sourceTree='<group>')
def fileBuild(r,**kw):return obj('PBXBuildFile',fileRef=r,**kw)
black_sources=[ref('Black/'+name,'sourcecode.swift') for name in ('WebViewIntegration.swift','LaunchContent.swift')]
black_bundle=ref('Black/BlackResources.bundle','wrapper.plug-in')
sw={n:ref('Sources/'+n,'sourcecode.swift') for n in ['Koru.swift','Vela.swift','Petal9c1e22.swift','Ember.swift','Sprig.swift']}
check=ref('QA/Checks.swift','sourcecode.swift')
res={n:ref('Resources/'+n,t) for n,t in [('Pantry.json','text.json'),('Drinks.json','text.json'),('Palette.xcassets','folder.assetcatalog'),('InfoPlist.xcstrings','text.json.xcstrings'),('PrivacyInfo.xcprivacy','text.xml')]}
loc=[]
locale_codes=sorted(folder.stem for folder in (P/'Resources').glob('*.lproj') if (folder/'Localizable.strings').is_file())
for l in locale_codes:
 r=ref('Resources/'+l+'.lproj/Localizable.strings','text.plist.strings');objects[r]['name']=l;loc.append(r)
local=obj('PBXVariantGroup',children=loc,name='Localizable.strings',sourceTree='<group>')
appProduct=obj('PBXFileReference',explicitFileType='wrapper.application',includeInIndex='0',path='OrchardLeaf.app',sourceTree='BUILT_PRODUCTS_DIR')
widProduct=obj('PBXFileReference',explicitFileType='wrapper.app-extension',includeInIndex='0',path='GlassNote.appex',sourceTree='BUILT_PRODUCTS_DIR')
testProduct=obj('PBXFileReference',explicitFileType='wrapper.cfbundle',includeInIndex='0',path='OrchardChecks.xctest',sourceTree='BUILT_PRODUCTS_DIR')
products=obj('PBXGroup',children=[appProduct,widProduct,testProduct],name='Products',sourceTree='<group>')
group=obj('PBXGroup',children=black_sources+[black_bundle]+list(sw.values())+[check]+list(res.values())+[local,products],sourceTree='<group>')
def phase(isa,refs,**kw):return obj(isa,buildActionMask='2147483647',files=[fileBuild(r) for r in refs],runOnlyForDeploymentPostprocessing='0',**kw)
def configList(settings):
 cfg=[]
 for name in ['Debug','Release']:
  s=dict(settings);s['SWIFT_OPTIMIZATION_LEVEL']='-Onone' if name=='Debug' else '-O'
  if name=='Debug':s['SWIFT_ACTIVE_COMPILATION_CONDITIONS']=(s.get('SWIFT_ACTIVE_COMPILATION_CONDITIONS','')+' DEBUG').strip()
  cfg.append(obj('XCBuildConfiguration',buildSettings=s,name=name))
 return obj('XCConfigurationList',buildConfigurations=cfg,defaultConfigurationIsVisible='0',defaultConfigurationName='Release')
common={'SDKROOT':'iphoneos','IPHONEOS_DEPLOYMENT_TARGET':'17.4','SWIFT_VERSION':'5.0','TARGETED_DEVICE_FAMILY':'1,2','MARKETING_VERSION':'1.3.3','CURRENT_PROJECT_VERSION':'17','CODE_SIGN_STYLE':'Automatic','CLANG_ENABLE_MODULES':'YES','SWIFT_EMIT_LOC_STRINGS':'YES','ENABLE_USER_SCRIPT_SANDBOXING':'YES','SUPPORTED_PLATFORMS':'iphoneos iphonesimulator','SUPPORTS_MACCATALYST':'NO','SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD':'NO','SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD':'NO','ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME':'AccentColor','LD_RUNPATH_SEARCH_PATHS':['$(inherited)','@executable_path/Frameworks']}
appSet=dict(common,PRODUCT_BUNDLE_IDENTIFIER='com.smoothiebook.app',PRODUCT_NAME='$(TARGET_NAME)',INFOPLIST_FILE='Resources/App.plist',CODE_SIGN_ENTITLEMENTS='Resources/Leaf.entitlements',ASSETCATALOG_COMPILER_APPICON_NAME='AppIcon')
widSet=dict(common,PRODUCT_BUNDLE_IDENTIFIER='com.smoothiebook.app.glassnote',PRODUCT_NAME='$(TARGET_NAME)',INFOPLIST_FILE='Resources/Widget.plist',CODE_SIGN_ENTITLEMENTS='Resources/Glass.entitlements',SWIFT_ACTIVE_COMPILATION_CONDITIONS='ORCHARD_EXTENSION',APPLICATION_EXTENSION_API_ONLY='YES',SKIP_INSTALL='YES',LD_RUNPATH_SEARCH_PATHS=['$(inherited)','@executable_path/Frameworks','@executable_path/../../Frameworks'])
appId=uuid.uuid4().hex[:24].upper();widId=uuid.uuid4().hex[:24].upper();testId=uuid.uuid4().hex[:24].upper();projId=uuid.uuid4().hex[:24].upper()
proxy=obj('PBXContainerItemProxy',containerPortal=projId,proxyType='1',remoteGlobalIDString=widId,remoteInfo='GlassNote')
dep=obj('PBXTargetDependency',target=widId,targetProxy=proxy)
embed=obj('PBXCopyFilesBuildPhase',buildActionMask='2147483647',dstPath='',dstSubfolderSpec='13',files=[fileBuild(widProduct,settings={'ATTRIBUTES':['RemoveHeadersOnCopy']})],name='Embed GlassNote',runOnlyForDeploymentPostprocessing='0')
resources=list(res.values())+[local]
objects[appId]=dict(isa='PBXNativeTarget',buildConfigurationList=configList(appSet),buildPhases=[phase('PBXSourcesBuildPhase',list(sw.values())+black_sources),phase('PBXFrameworksBuildPhase',[]),phase('PBXResourcesBuildPhase',resources+[black_bundle]),embed],buildRules=[],dependencies=[dep],name='OrchardLeaf',productName='OrchardLeaf',productReference=appProduct,productType='com.apple.product-type.application')
objects[widId]=dict(isa='PBXNativeTarget',buildConfigurationList=configList(widSet),buildPhases=[phase('PBXSourcesBuildPhase',[sw['Koru.swift'],sw['Sprig.swift']]),phase('PBXFrameworksBuildPhase',[]),phase('PBXResourcesBuildPhase',resources)],buildRules=[],dependencies=[],name='GlassNote',productName='GlassNote',productReference=widProduct,productType='com.apple.product-type.app-extension')
proxy2=obj('PBXContainerItemProxy',containerPortal=projId,proxyType='1',remoteGlobalIDString=appId,remoteInfo='OrchardLeaf')
dep2=obj('PBXTargetDependency',target=appId,targetProxy=proxy2)
testSet=dict(common,PRODUCT_BUNDLE_IDENTIFIER='com.smoothiebook.app.checks',PRODUCT_NAME='$(TARGET_NAME)',GENERATE_INFOPLIST_FILE='YES',TEST_TARGET_NAME='OrchardLeaf',ENABLE_TESTING_SEARCH_PATHS='YES')
objects[testId]=dict(isa='PBXNativeTarget',buildConfigurationList=configList(testSet),buildPhases=[phase('PBXSourcesBuildPhase',[check,sw['Koru.swift']]),phase('PBXFrameworksBuildPhase',[]),phase('PBXResourcesBuildPhase',[res['Pantry.json'],res['Drinks.json']])],buildRules=[],dependencies=[dep2],name='OrchardChecks',productName='OrchardChecks',productReference=testProduct,productType='com.apple.product-type.bundle.ui-testing')
objects[projId]=dict(isa='PBXProject',attributes={'BuildIndependentTargetsInParallel':'YES','LastUpgradeCheck':'2720','ORGANIZATIONNAME':'Orchard Folio Studio','TargetAttributes':{appId:{'CreatedOnToolsVersion':'27.2','SystemCapabilities':{'com.apple.ApplicationGroups.iOS':{'enabled':'1'},'com.apple.iCloud':{'enabled':'1'},'com.apple.Push':{'enabled':'1'}}},widId:{'CreatedOnToolsVersion':'27.2'},testId:{'TestTargetID':appId}}},buildConfigurationList=configList({'ALWAYS_SEARCH_USER_PATHS':'NO','CLANG_ENABLE_OBJC_ARC':'YES','DEBUG_INFORMATION_FORMAT':'dwarf','ENABLE_STRICT_OBJC_MSGSEND':'YES'}),compatibilityVersion='Xcode 14.0',developmentRegion='en',hasScannedForEncodings='0',knownRegions=locale_codes+['Base'],mainGroup=group,productRefGroup=products,projectDirPath='',projectRoot='',targets=[appId,widId,testId])
def ser(v,level=0):
 if isinstance(v,dict):return '{\n'+''.join('\t'*(level+1)+json.dumps(k)+' = '+ser(val,level+1)+';\n' for k,val in v.items())+'\t'*level+'}'
 if isinstance(v,list):return '( '+', '.join(ser(x,level+1) for x in v)+' )'
 return json.dumps(str(v))
root={'archiveVersion':'1','classes':{},'objectVersion':'56','objects':objects,'rootObject':projId}
(P/'SmoothieBook.xcodeproj/project.pbxproj').write_text('// !$*UTF8*$!\n'+ser(root)+'\n')
scheme=f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="2720" version="1.7"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES"><BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{appId}" BuildableName="OrchardLeaf.app" BlueprintName="OrchardLeaf" ReferencedContainer="container:SmoothieBook.xcodeproj"/></BuildActionEntry></BuildActionEntries></BuildAction><TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES"><Testables><TestableReference skipped="NO"><BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{testId}" BuildableName="OrchardChecks.xctest" BlueprintName="OrchardChecks" ReferencedContainer="container:SmoothieBook.xcodeproj"/></TestableReference></Testables></TestAction><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="NO"><BuildableProductRunnable runnableDebuggingMode="0"><BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{appId}" BuildableName="OrchardLeaf.app" BlueprintName="OrchardLeaf" ReferencedContainer="container:SmoothieBook.xcodeproj"/></BuildableProductRunnable></LaunchAction><ProfileAction buildConfiguration="Release" shouldUseLaunchSchemeArgsEnv="YES" savedToolIdentifier="" useCustomWorkingDirectory="NO" debugDocumentVersioning="YES"/><AnalyzeAction buildConfiguration="Debug"/><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>'''
(P/'SmoothieBook.xcodeproj/xcshareddata/xcschemes/SmoothieBook.xcscheme').write_text(scheme+'\n')
(P/'QA/project-identity.json').write_text(json.dumps({'objectCount':len(objects),'appBundle':'com.smoothiebook.app','widgetBundle':'com.smoothiebook.app.glassnote','cloudContainer':'iCloud.com.smoothiebook.app','appGroup':'group.com.smoothiebook.app','versions':'1.3.3 (17)','deployment':'17.4'},indent=2)+'\n')
print('Generated project with',len(objects),'fresh object IDs')
