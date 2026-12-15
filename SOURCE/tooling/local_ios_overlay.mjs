// Build-only offline projection of already cached public Swift packages.
// No SDK/source/dependency-cache edits, Git commands, downloads or stubs.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {createReviewWorkspace, assertReviewWorkspace} from './review_workspace.mjs';
const digest=b=>crypto.createHash('sha256').update(b).digest('hex');
const quote=s=>JSON.stringify(s);
const manifestName=name=>/^Package(?:@swift-\d+(?:\.\d+)*)?\.swift$/.test(name);
// SDK implementation headers named *_Private.h are public build inputs,
// not the Founder's exact prohibited credential directory.
const forbidden=name=>name==='.git'||name==='xcuserdata'||name==='PRIVATE — API KEYS — DO NOT SYNC';

function tree(root,exclude=()=>false) {
  const files={};
  function walk(dir) {
    for(const entry of fs.readdirSync(dir,{withFileTypes:true})) {
      if(forbidden(entry.name))continue;
      const file=path.join(dir,entry.name);
      if(exclude(path.relative(root,file)))continue;
      if(entry.isDirectory())walk(file);
      else if(entry.isFile())files[path.relative(root,file)]=digest(fs.readFileSync(file));
      else if(entry.isSymbolicLink()) {
        const link=fs.readlinkSync(file),target=path.resolve(path.dirname(file),link);
        if(path.isAbsolute(link)||!target.startsWith(root+path.sep)||target.split(path.sep).some(forbidden))throw Error('External cached source link: '+file);
        files[path.relative(root,file)]='link:'+link;
      }
    }
  }
  walk(root);return Object.fromEntries(Object.entries(files).sort(([a],[b])=>a.localeCompare(b)));
}

// Package manifests are Swift source. Match complete balanced calls while
// respecting strings/comments; never rewrite target source bodies.
function calls(text,name) {
  const found=[];const regex=new RegExp('\\.'+name+'\\s*\\(','g');let match;
  while((match=regex.exec(text))) {
    let depth=1,i=regex.lastIndex,string=false,escape=false,line=false,block=0;
    for(;i<text.length&&depth;i++) {
      const c=text[i],next=text[i+1];
      if(line){if(c==='\n')line=false;continue;}
      if(block){if(c==='/'&&next==='*'){block++;i++;}else if(c==='*'&&next==='/'){block--;i++;}continue;}
      if(string){if(escape)escape=false;else if(c==='\\')escape=true;else if(c==='"')string=false;continue;}
      if(c==='/'&&next==='/'){line=true;i++;continue;}
      if(c==='/'&&next==='*'){block=1;i++;continue;}
      if(c==='"'){string=true;continue;}
      if(c==='(')depth++;else if(c===')')depth--;
    }
    if(depth)throw Error('Unbalanced manifest call '+name);
    found.push({start:match.index,end:i,text:text.slice(match.index,i)});regex.lastIndex=i;
  }
  return found;
}
function replaceCalls(text,name,transform) {
  const list=calls(text,name);let result=text;
  for(const item of list.reverse()) {
    const replacement=transform(item.text);
    let end=item.end;
    if(replacement===''){while(/\s/.test(text[end]??'')&&end<text.length)end++;if(text[end]===',')end++;}
    result=result.slice(0,item.start)+replacement+result.slice(end);
  }
  return result;
}
function normalDeclarations(text) {
  return Object.fromEntries(['target','binaryTarget','product','library','executable'].map(name=>[name,calls(text,name).map(c=>c.text)]));
}
export function validateManifest(text) {
  if(!/^import PackageDescription$/m.test(text)||/^import (?!PackageDescription\b)/m.test(text)||/\bProcess\s*\(|\.plugin\s*\(/s.test(text)||
    ['package','binaryTarget'].some(name=>calls(text,name).some(call=>/\burl\s*:/.test(call.text))))throw Error('Non-local/executable manifest rejected');
  // SwiftPM allows absolute local package edges, but binary targets must be
  // relative to and remain inside their own package root.
  for(const item of calls(text,'binaryTarget')) {
    const local=item.text.match(/\bpath:\s*"([^"]+)"/);
    if(local&&(path.isAbsolute(local[1])||path.normalize(local[1]).split(path.sep)[0]==='..'))throw Error('Binary target path must be package-relative and remain inside package root');
  }
}

// Preserve local edges relative to the original logical symlink directory.
export function projectLocalPackageEdges(text,origin,onExternal=()=>{}) {
  return replaceCalls(text,'package',call=> {
    if(/\burl\s*:/.test(call))return call;
    const local=call.match(/\bpath:\s*"([^"]+)"/);
    if(!local)throw Error('Non-filesystem package edge');
    const destination=path.resolve(origin,local[1]);
    if(destination.split(path.sep).some(forbidden)||!fs.existsSync(path.join(destination,'Package.swift')))throw Error('Missing local package edge: '+destination);
    onExternal(destination);
    return call.replace(local[0],'path: '+quote(destination));
  });
}

export function verifyLocalPackageGraph(root) {
  const seen=new Set(),edges=[];
  function visit(logical) {
    const real=fs.realpathSync(logical);
    if(seen.has(real))return;seen.add(real);
    const manifests=fs.readdirSync(logical).filter(manifestName);
    if(!manifests.includes('Package.swift'))throw Error('Missing local Package.swift');
    for(const name of manifests) {
      const text=fs.readFileSync(path.join(logical,name),'utf8');validateManifest(text);
      for(const kind of ['package','binaryTarget'])for(const item of calls(text,kind)) {
        const local=item.text.match(/\bpath:\s*"([^"]+)"/);
        if(!local)throw Error('Non-filesystem local graph edge');
        const destination=path.resolve(logical,local[1]);
        if(destination.split(path.sep).some(forbidden)||!fs.existsSync(destination))throw Error('Missing local graph edge: '+destination);
        edges.push({from:path.join(logical,name),kind,to:destination});
        if(kind==='package')visit(destination);
      }
    }
  }
  visit(root);return {packages:seen.size,edges};
}

// Recompute Git object identities directly. SDK/native subprocesses never run Git.
function gitTreeSha1(root,gitlinks=[]) {
  const blob=(kind,bytes)=>crypto.createHash('sha1').update(Buffer.from(kind+' '+bytes.length+'\0')).update(bytes).digest();
  const links=new Map(gitlinks.map(row=>[row.path,row.sha]));
  function directory(dir) {
    const entries=[];
    for(const item of fs.readdirSync(dir,{withFileTypes:true})) {
      if(forbidden(item.name))continue;
      const file=path.join(dir,item.name),relative=path.relative(root,file);
      if(links.has(relative))continue;
      if(item.isDirectory()) {
        const hash=directory(file);
        if(hash)entries.push({name:item.name,mode:'40000',hash,directory:true});
      }
      else if(item.isSymbolicLink())entries.push({name:item.name,mode:'120000',hash:blob('blob',Buffer.from(fs.readlinkSync(file)))});
      else if(item.isFile())entries.push({name:item.name,mode:fs.statSync(file).mode&0o111?'100755':'100644',hash:blob('blob',fs.readFileSync(file))});
      else throw Error('Unexpected source input');
    }
    for(const [relative,sha] of links)if(path.dirname(path.join(root,relative))===dir)entries.push({name:path.basename(relative),mode:'160000',hash:Buffer.from(sha,'hex')});
    entries.sort((a,b)=>Buffer.compare(Buffer.from(a.name+(a.directory?'/':'')),Buffer.from(b.name+(b.directory?'/':''))));
    return entries.length?blob('tree',Buffer.concat(entries.map(e=>Buffer.concat([Buffer.from(e.mode+' '+e.name+'\0'),e.hash])))):null;
  }
  return (directory(root)??blob('tree',Buffer.alloc(0))).toString('hex');
}

function freeze(value) {
  if(value&&typeof value==='object') {Object.values(value).forEach(freeze);Object.freeze(value);}
  return value;
}
const mlkitPolicy=freeze(JSON.parse(fs.readFileSync(new URL('./language_ios_policy.json',import.meta.url),'utf8')));
const pinKey=p=>JSON.stringify([p.identity,p.kind,p.location,p.state]);
export function verifyLanguagePins(pins) {
  if(!Array.isArray(pins)||pins.length!==11||
    JSON.stringify(pins.map(pinKey).sort())!==JSON.stringify(mlkitPolicy.pins.map(pinKey).sort()))throw Error('Q272 exact eleven-pin authority changed');
  return mlkitPolicy;
}

// Only the three approved products and their complete target closure are used.
// Unused remote targets are removed, never left for SwiftPM to fetch eagerly.
export function projectMlKitManifest(original,label,binaryRoot,packageRoot) {
  let text=original;
  const removed=[];
  if(label.startsWith('google-mlkit-swiftpm/')) {
    const selected=mlkitPolicy.wrapperProducts;
    const libraries=calls(text,'library');
    const closure=new Set(['Common']);
    for(const product of selected) {
      const item=libraries.find(c=>c.text.match(/name:\s*"([^"]+)"/)?.[1]===product);
      if(!item)throw Error('Missing approved MLKit product: '+product);
      const targets=item.text.match(/targets:\s*\[([^\]]+)\]/)?.[1];
      if(!targets)throw Error('Unknown MLKit product shape');
      for(const match of targets.matchAll(/"([^"]+)"/g))closure.add(match[1]);
    }
    const approved=new Set(mlkitPolicy.assets.filter(a=>a.filename.endsWith('.xcframework.zip')).map(a=>a.filename.replace('.xcframework.zip','')));
    if(closure.size!==approved.size+1||[...closure].some(n=>n!=='Common'&&!approved.has(n)))throw Error('Unexpected MLKit binary closure');
    text=replaceCalls(text,'library',call=> {
      if(selected.includes(call.match(/name:\s*"([^"]+)"/)?.[1]))return call;
      removed.push(call);return '';
    });
    text=replaceCalls(text,'binaryTarget',call=> {
      if(approved.has(call.match(/name:\s*"([^"]+)"/)?.[1]))return call;
      removed.push(call);return '';
    });
    if(calls(text,'target').some(c=>c.text.match(/name:\s*"([^"]+)"/)?.[1]!=='Common'))throw Error('Unexpected MLKit source target');
    const common=calls(text,'target')[0]?.text;
    if(!common||!common.includes('"MLKitCommon"')||!common.includes('"GoogleToolboxForMac"'))throw Error('MLKit Common dependency changed');
  }
  text=replaceCalls(text,'binaryTarget',call=> {
    const remote=call.match(/url:\s*"([^"]+)"/);
    if(!remote)return call;
    const name=call.match(/name:\s*"([^"]+)"/)?.[1];
    const asset=mlkitPolicy.assets.find(a=>a.filename===name+'.xcframework.zip');
    if(!label.startsWith('google-mlkit-swiftpm/')||!asset||remote[1]!==asset.url||call.match(/checksum:\s*"([^"]+)"/)?.[1]!==asset.sha256)throw Error('Unapproved remote binary target');
    if(!packageRoot||!binaryRoot||!path.isAbsolute(packageRoot)||!path.isAbsolute(binaryRoot))throw Error('Missing absolute projected binary package root');
    const relative=path.relative(packageRoot,path.join(binaryRoot,name+'.xcframework'));
    if(!relative||path.isAbsolute(relative)||relative.split(path.sep)[0]==='..')throw Error('Approved binary must remain inside package root');
    return '.binaryTarget(name: '+quote(name)+', path: '+quote(relative.split(path.sep).join('/'))+')';
  });
  return {text,removed};
}

export function prepareLocalIosOverlay(source,packet,label) {
  const review=path.resolve(source,'../REPORTS/EVIDENCE');
  if(path.dirname(packet)!==review||!path.basename(packet).startsWith('OA305_NO_GIT_OPTION2_DELIVERY_'))throw Error('Use the exact scoped delivery packet');
  if(!/^LOCAL_IOS_PROJECTION(?:_\d+)?$/.test(label)||fs.existsSync(path.join(packet,label+'.json')))throw Error('Use a new immutable projection label');
  const root=createReviewWorkspace(source,packet,label);
  const resolvedFile=path.join(source,'ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved');
  const resolved=fs.readFileSync(resolvedFile),pins=JSON.parse(resolved).pins;
  if(![8,11].includes(pins.length)||pins.some(p=>p.kind!=='remoteSourceControl'||!p.state.revision))throw Error('Pinned dependency graph changed');
  const languagePolicy=pins.length===11?verifyLanguagePins(pins):null;
  const packages=path.join(root,'packages');fs.mkdirSync(packages);
  let binaryRoot,binarySource,verifiedBinaryFiles;
  if(languagePolicy) {
    const preparation=path.join(source,'build/line191-q272');
    const inspected=JSON.parse(fs.readFileSync(path.join(preparation,'INSPECTION.json'),'utf8'));
    if(inspected.success!==true||inspected.floor!=='15.5'||inspected.modelDownloads!==0)throw Error('Q272 binaries not inspected');
    for(const asset of languagePolicy.assets) {
      const bytes=fs.readFileSync(path.join(preparation,'archives',asset.filename));
      if(bytes.length!==asset.bytes||digest(bytes)!==asset.sha256)throw Error('Approved binary archive drift');
    }
    const actual=tree(path.join(preparation,'binaries')),expected=inspected.extractedFiles;
    if(Object.keys(actual).length!==Object.keys(expected).length||Object.keys(actual).some(file=>actual[file]!==expected[file]))throw Error('Inspected binary content drift');
    binaryRoot=path.join(packages,'google-mlkit-swiftpm','ApprovedMLKitBinaries');
    binarySource=path.join(preparation,'binaries');verifiedBinaryFiles=expected;
  }
  const urls=new Map(),records=[];
  for(const pin of pins) {
    const name=pin.location.split('/').at(-1).replace(/\.git$/,'');
    if(!/^[A-Za-z0-9_-]+$/.test(name))throw Error('Unexpected package name');
    urls.set(pin.location.toLowerCase().replace(/\.git$/,''),path.join(packages,name));
  }
  const localExternalEdges=new Set();
  function projectManifest(original,label,origin,packageRoot) {
    const removedTests=calls(original,'testTarget').map(c=>c.text);
    const trimmed=replaceCalls(original,'testTarget',()=> '');
    const binaryProjection=languagePolicy?projectMlKitManifest(trimmed,label,binaryRoot,packageRoot):{text:trimmed,removed:[]};
    const withoutTests=binaryProjection.text;
    let projected=projectLocalPackageEdges(withoutTests,origin,p=>localExternalEdges.add(p));const removedDependencies=[];
    projected=replaceCalls(projected,'package',call=> {
      const remote=call.match(/url:\s*"([^"]+)"/);
      if(!remote)return call;
      const url=remote[1],key=url.toLowerCase().replace(/\.git$/,'');
      if(key.endsWith('/ocmock')){removedDependencies.push(call);return '';}
      const local=urls.get(key);if(!local)throw Error('Uncached remote dependency: '+url);
      const alias=call.match(/name:\s*"([^"]+)"/);
      return '.package('+(alias?'name: '+quote(alias[1])+', ':'')+'path: '+quote(local)+')';
    });
    if(JSON.stringify(normalDeclarations(withoutTests))!==JSON.stringify(normalDeclarations(projected)))throw Error('Normal target/product drift in '+label);
    validateManifest(projected);
    return {projected,removedTests,removedDependencies,removedUnreachable:binaryProjection.removed};
  }
  for(const pin of pins) {
    const destination=urls.get(pin.location.toLowerCase().replace(/\.git$/,''));
    const isNew=languagePolicy&&['google-mlkit-swiftpm','googleDataTransport'.toLowerCase(),'nanopb'].includes(pin.identity);
    const cache=isNew?path.join(source,'build/line191-q272/sources',pin.location.split('/').at(-1).replace(/\.git$/,'')):path.join(source,'build/ios/SourcePackages/checkouts',path.basename(destination));
    const before=tree(cache);
    if(languagePolicy) {
      const authority=languagePolicy.sourceTrees[pin.identity];
      if(!authority||authority.revision!==pin.state.revision||gitTreeSha1(cache,authority.gitlinks)!==authority.gitTreeSha1)throw Error('Source commit tree mismatch: '+pin.identity);
    }
    if(isNew) {
      const seal=JSON.parse(fs.readFileSync(path.join(source,'build/line191-q272/SOURCE_SEALS.json'),'utf8'))[pin.identity];
      if(!seal||seal.revision!==pin.state.revision||Object.keys(before).length!==Object.keys(seal.files).length||Object.keys(before).some(file=>before[file]!==seal.files[file]))throw Error('Verified source cache drift: '+pin.identity);
    }
    fs.cpSync(cache,destination,{recursive:true,verbatimSymlinks:true,filter:file=>!forbidden(path.basename(file))});
    const manifests={};
    for(const name of fs.readdirSync(destination).filter(manifestName)) {
      const manifest=path.join(destination,name);
      const original=fs.readFileSync(manifest,'utf8'),projection=projectManifest(original,pin.identity+'/'+name,cache,destination);
      fs.chmodSync(manifest,0o644);fs.writeFileSync(manifest,projection.projected);
      manifests[name]={before:digest(Buffer.from(original)),after:digest(Buffer.from(projection.projected)),removedTestTargets:projection.removedTests,removedUnusedDependencies:projection.removedDependencies,removedUnreachable:projection.removedUnreachable};
    }
    const after=tree(destination);
    for(const file of Object.keys(before))if(!manifests[file]&&before[file]!==after[file])throw Error('Copied source drift: '+pin.identity+'/'+file);
    if(Object.keys(before).length!==Object.keys(after).length)throw Error('Copied package inventory drift');
    records.push({identity:pin.identity,declaredPin:pin.state,cache,destination,before,after,manifests});
  }
  // Verify copied source first; then add only the already inspected binary
  // payload inside the projected wrapper, covered by localOverlayFiles.
  if(languagePolicy) {
    const wrapper=records.find(entry=>entry.identity==='google-mlkit-swiftpm');
    if(!wrapper||path.dirname(binaryRoot)!==wrapper.destination||fs.existsSync(binaryRoot))throw Error('Unexpected approved binary destination');
    fs.cpSync(binarySource,binaryRoot,{recursive:true});
    const copied=tree(binaryRoot);
    if(Object.keys(copied).length!==Object.keys(verifiedBinaryFiles).length||Object.keys(copied).some(file=>copied[file]!==verifiedBinaryFiles[file]))throw Error('Projected inspected binary content drift');
  }
  const generated=path.join(source,'ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage');
  const generatedCopy=path.join(packages,'FlutterGeneratedPluginSwiftPackage');
  fs.cpSync(generated,generatedCopy,{recursive:true,filter:file=>!forbidden(path.basename(file))});
  const plugin=path.join(source,'ios/Flutter/ephemeral/Packages/.packages/google_sign_in_ios-6.3.0');
  const pluginCopy=path.join(packages,'google_sign_in_ios');
  // The generated plugin path is a public pub-cache source symlink. Copy the
  // real package contents, not repository metadata or a fake dependency.
  fs.cpSync(fs.realpathSync(plugin),pluginCopy,{recursive:true,filter:file=>!forbidden(path.basename(file))});
  const pluginBefore=tree(fs.realpathSync(plugin)),pluginManifest=path.join(pluginCopy,'Package.swift');
  const originalPlugin=fs.readFileSync(pluginManifest,'utf8'),projectedPlugin=projectManifest(originalPlugin,'google_sign_in_ios',plugin,pluginCopy);
  fs.chmodSync(pluginManifest,0o644);
  fs.writeFileSync(pluginManifest,projectedPlugin.projected);
  const pluginAfter=tree(pluginCopy);
  for(const file of Object.keys(pluginBefore))if(file!=='Package.swift'&&pluginBefore[file]!==pluginAfter[file])throw Error('Plugin source drift');
  const languagePlugins=[];
  if(languagePolicy)for(const name of ['google_mlkit_commons','google_mlkit_language_id','google_mlkit_translation']) {
    const logical=path.join(source,'ios/Flutter/ephemeral/Packages/.packages',name+'-1.0.3');
    const real=fs.realpathSync(logical),destination=path.join(packages,name),before=tree(real);
    fs.cpSync(real,destination,{recursive:true,filter:file=>!forbidden(path.basename(file))});
    const manifests={};
    for(const manifest of fs.readdirSync(destination).filter(manifestName)) {
      const file=path.join(destination,manifest),original=fs.readFileSync(file,'utf8'),projection=projectManifest(original,name+'/'+manifest,logical,destination);
      fs.chmodSync(file,0o644);fs.writeFileSync(file,projection.projected);
      manifests[manifest]={before:digest(Buffer.from(original)),after:digest(Buffer.from(projection.projected))};
    }
    const after=tree(destination);
    if(Object.keys(before).length!==Object.keys(after).length||Object.keys(before).some(file=>!manifests[file]&&before[file]!==after[file]))throw Error('MLKit plugin source drift');
    languagePlugins.push({name,logical,real,destination,before,after,manifests});
  }
  const externalPackages=[];const externalSeen=new Set();
  function pinExternal(logical) {
    if(externalSeen.has(logical))return;externalSeen.add(logical);
    const real=fs.realpathSync(logical);
    externalPackages.push({logical,real,files:tree(real)});
    for(const name of fs.readdirSync(logical).filter(manifestName)) {
      const manifest=fs.readFileSync(path.join(logical,name),'utf8');validateManifest(manifest);
      for(const item of calls(manifest,'package')) {
        const local=item.text.match(/path:\s*"([^"]+)"/);
        if(!local)throw Error('Non-filesystem external package edge');
        pinExternal(path.resolve(logical,local[1]));
      }
    }
  }
  for(const local of localExternalEdges)pinExternal(local);
  const rootManifest=path.join(generatedCopy,'Package.swift'),rootOriginal=fs.readFileSync(rootManifest,'utf8');
  if(languagePolicy) {
    const names=calls(rootOriginal,'package').map(c=>c.text.match(/name:\s*"([^"]+)"/)?.[1]).sort();
    if(JSON.stringify(names)!==JSON.stringify(languagePolicy.generatedPlugins))throw Error('Unexpected generated plugin entity');
  }
  const rootProjected=replaceCalls(rootOriginal,'package',call=> {
    const match=call.match(/name:\s*"([^"]+)"\s*,\s*path:\s*"([^"]+)"/);
    if(!match)throw Error('Unexpected generated dependency');
    const mlkit=languagePlugins.find(p=>p.name===match[1]);
    const dependency=match[1]==='google_sign_in_ios'?pluginCopy:mlkit?mlkit.destination:path.resolve(generated,match[2]);
    if(match[1]!=='google_sign_in_ios'&&!mlkit)pinExternal(dependency);
    validateManifest(fs.readFileSync(path.join(dependency,'Package.swift'),'utf8'));
    return '.package(name: '+quote(match[1])+', path: '+quote(dependency)+')';
  });
  if(languagePolicy&&languagePlugins.some(p=>!rootOriginal.includes('name: "'+p.name+'"')))throw Error('Generated root lacks approved MLKit plugin');
  if(JSON.stringify(normalDeclarations(rootOriginal))!==JSON.stringify(normalDeclarations(rootProjected)))throw Error('Generated product/target drift');
  validateManifest(rootProjected);fs.writeFileSync(rootManifest,rootProjected);
  const localGraph=verifyLocalPackageGraph(generatedCopy);
  const ios=path.join(root,'ios');
  const nativeExclude=relative=>relative.startsWith('Flutter/ephemeral/Packages')||relative.endsWith('Package.resolved');
  const nativeSourceFiles=tree(path.join(source,'ios'),nativeExclude);
  fs.cpSync(path.join(source,'ios'),ios,{recursive:true,filter:file=> {
    const relative=path.relative(path.join(source,'ios'),file);
    return !forbidden(path.basename(file))&&!relative.startsWith('Flutter/ephemeral/Packages')&&!file.endsWith('Package.resolved');
  }});
  fs.cpSync(path.join(source,'tooling'),path.join(root,'tooling'),{recursive:true});
  const pbx=path.join(ios,'Runner.xcodeproj/project.pbxproj'),originalPbx=fs.readFileSync(pbx,'utf8');
  const needle='relativePath = Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage;';
  if(originalPbx.split(needle).length!==2)throw Error('Expected one local root package reference');
  let projectedPbx=originalPbx.replace(needle,'relativePath = '+quote(generatedCopy)+';');
  if(languagePolicy) {
    const resource='path = "../build/line191-q272/binaries/MLKitTranslate_resource.bundle";';
    if(projectedPbx.split(resource).length!==2)throw Error('Expected one approved MLKit resource reference');
    projectedPbx=projectedPbx.replace(resource,'path = '+quote(path.join(binaryRoot,'MLKitTranslate_resource.bundle'))+';');
  }
  fs.writeFileSync(pbx,projectedPbx);
  const receipt={schema:3,at:new Date().toISOString(),source,root,ios,sourceFilter:'exact credential directory only',resolvedSha256:digest(resolved),packages:records,externalPackages,languagePlugins,nativeSourceFiles,localGraph,plugin:{before:pluginBefore,after:pluginAfter,manifestOriginal:originalPlugin,manifestProjection:projectedPlugin.projected},generated:{original:rootOriginal,projection:rootProjected},nativeProject:{originalSha256:digest(Buffer.from(originalPbx)),projectedSha256:digest(Buffer.from(projectedPbx)),onlyChange:languagePolicy?'absolute local generated-package and verified MLKit resource addresses':'absolute local generated-package address'},localOverlayFiles:tree(root)};
  // The full receipt embeds source manifests, so it belongs with the build
  // workspace. Evidence receives only a text pointer and a content hash.
  const receiptFile=path.join(root,'PROJECTION.json'),receiptText=JSON.stringify(receipt,null,2)+'\n';
  fs.writeFileSync(receiptFile,receiptText,{flag:'wx'});
  fs.writeFileSync(path.join(packet,label+'.json'),JSON.stringify({schema:4,at:receipt.at,source,root,
    receipt:receiptFile,receiptSha256:digest(Buffer.from(receiptText))},null,2)+'\n',{flag:'wx'});
  return {ios,root,receipt};
}

export function verifyLocalIosOverlay(source,projectionFile) {
  const packet=path.dirname(projectionFile);
  if(!/^LOCAL_IOS_PROJECTION(?:_\d+)?\.json$/.test(path.basename(projectionFile)))throw Error('Unknown offline projection receipt');
  const record=JSON.parse(fs.readFileSync(projectionFile,'utf8'));
  const review=path.resolve(source,'../REPORTS/EVIDENCE');
  if(path.dirname(packet)!==review||!path.basename(packet).startsWith('OA305_NO_GIT_OPTION2_DELIVERY_')||record.schema!==4||record.source!==source)throw Error('Wrong offline projection owner');
  assertReviewWorkspace(source,packet,path.basename(projectionFile,'.json'),record.root);
  if(record.receipt!==path.join(record.root,'PROJECTION.json')||!fs.lstatSync(record.receipt).isFile())throw Error('Wrong offline projection receipt');
  const bytes=fs.readFileSync(record.receipt);
  if(digest(bytes)!==record.receiptSha256)throw Error('Offline projection receipt content drift');
  const receipt=JSON.parse(bytes);
  if(receipt.schema!==3||receipt.sourceFilter!=='exact credential directory only'||receipt.source!==source||receipt.root!==record.root)throw Error('Wrong offline projection owner');
  if(receipt.packages.length===11) {
    verifyLanguagePins(JSON.parse(fs.readFileSync(path.join(source,'ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved'))).pins);
    if(receipt.languagePlugins?.length!==3)throw Error('Missing MLKit plugin projections');
    if(!receipt.nativeSourceFiles)throw Error('Missing current native input inventory');
  }
  if(receipt.nativeSourceFiles&&JSON.stringify(tree(path.join(source,'ios'),relative=>relative.startsWith('Flutter/ephemeral/Packages')||relative.endsWith('Package.resolved')))!==JSON.stringify(receipt.nativeSourceFiles))throw Error('Native source inventory/content drift');
  if(receipt.packages.length===11)for(const entry of receipt.packages) {
    const authority=mlkitPolicy.sourceTrees[entry.identity];
    if(gitTreeSha1(entry.cache,authority.gitlinks)!==authority.gitTreeSha1)throw Error('Source commit tree drift: '+entry.identity);
  }
  for(const domain of ['ios','tooling','packages']) {
    const current=tree(path.join(receipt.root,domain));
    const expected=Object.fromEntries(Object.entries(receipt.localOverlayFiles).filter(([name])=>name.startsWith(domain+'/')).map(([name,value])=>[name.slice(domain.length+1),value]));
    const generated='Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved';
    if(domain==='ios'&&current[generated]&&!expected[generated]) {
      const pins=JSON.parse(fs.readFileSync(path.join(receipt.root,domain,generated),'utf8')).pins;
      if(!Array.isArray(pins)||pins.length)throw Error('Unexpected generated remote resolution');
      delete current[generated];
    }
    if(JSON.stringify(current)!==JSON.stringify(expected))throw Error('Frozen overlay inventory/content drift: '+domain);
  }
  for(const item of receipt.externalPackages) {
    if(fs.realpathSync(item.logical)!==item.real||JSON.stringify(tree(item.real))!==JSON.stringify(item.files))throw Error('External plugin input drift: '+item.logical);
    for(const name of fs.readdirSync(item.logical).filter(manifestName))validateManifest(fs.readFileSync(path.join(item.logical,name),'utf8'));
  }
  for(const item of receipt.languagePlugins??[]) {
    if(fs.realpathSync(item.logical)!==item.real||JSON.stringify(tree(item.real))!==JSON.stringify(item.before))throw Error('MLKit cache input drift');
  }
  for(const entry of receipt.packages.concat((receipt.languagePlugins??[]))) {
    for(const name of fs.readdirSync(entry.destination).filter(manifestName))validateManifest(fs.readFileSync(path.join(entry.destination,name),'utf8'));
  }
  const graph=verifyLocalPackageGraph(path.join(receipt.root,'packages/FlutterGeneratedPluginSwiftPackage'));
  if(receipt.localGraph&&JSON.stringify(graph)!==JSON.stringify(receipt.localGraph))throw Error('Local package graph drift');
  const resolved=fs.readFileSync(path.join(source,'ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved'));
  if(digest(resolved)!==receipt.resolvedSha256||digest(fs.readFileSync(path.join(source,'ios/Runner.xcodeproj/project.pbxproj')))!==receipt.nativeProject.originalSha256)throw Error('Native input authority drift');
  for(const name of ['zyra_xcode_backend.sh','zyra_xcode_backend.dart','no_git.sb','sdk_pins.json']) {
    if(digest(fs.readFileSync(path.join(source,'tooling',name)))!==digest(fs.readFileSync(path.join(receipt.root,'tooling',name))))throw Error('Native phase guard drift');
  }
  return receipt;
}
