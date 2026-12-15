import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {verifyLanguagePins,projectMlKitManifest,validateManifest,projectLocalPackageEdges,verifyLocalPackageGraph} from './local_ios_overlay.mjs';
const policy=JSON.parse(fs.readFileSync(new URL('./language_ios_policy.json',import.meta.url)));
test('copied plugin keeps original logical local edge and nested graph rejects absent inputs',()=> {
  const root=fs.mkdtempSync(path.resolve('build/held/LINE191/2026-12-06_Q272_TOOLING_FIXTURES/graph-'));
  const logical=path.join(root,'original/plugin'),copy=path.join(root,'copy/plugin'),framework=path.join(root,'original/FlutterFramework');
  for(const dir of [logical,copy,framework])fs.mkdirSync(dir,{recursive:true});
  const empty='import PackageDescription\nlet p=Package()';
  fs.writeFileSync(path.join(framework,'Package.swift'),empty);
  const original='import PackageDescription\nlet p=Package(dependencies:[.package(name:"FlutterFramework",path:"../FlutterFramework")])';
  fs.writeFileSync(path.join(copy,'Package.swift'),original);
  assert.throws(()=>verifyLocalPackageGraph(copy),/Missing local graph edge/);
  const projected=projectLocalPackageEdges(original,logical);
  assert.ok(projected.includes(framework));fs.writeFileSync(path.join(copy,'Package.swift'),projected);
  assert.equal(verifyLocalPackageGraph(copy).packages,2);
  const bad='import PackageDescription\nlet p=Package(targets:[.binaryTarget(name:"Absent",path:"missing.xcframework")])';
  fs.writeFileSync(path.join(framework,'Package.swift'),bad);
  assert.throws(()=>verifyLocalPackageGraph(copy),/Missing local graph edge/);
  // Own ignored fixtures are retained for inspection, never deleted.
});
test('Q272 requires every exact approved identity, URL, version and revision',()=> {
  assert.equal(verifyLanguagePins(policy.pins).pins.length,11);
  for(const field of ['identity','kind','location']) {
    const changed=structuredClone(policy.pins);changed[0][field]+='changed';assert.throws(()=>verifyLanguagePins(changed),/authority/);
  }
  for(const field of ['version','revision']) {
    const changed=structuredClone(policy.pins);changed[0].state[field]+='changed';assert.throws(()=>verifyLanguagePins(changed),/authority/);
  }
  assert.throws(()=>verifyLanguagePins(policy.pins.slice(1)),/authority/);
  assert.throws(()=>verifyLanguagePins([...policy.pins.slice(0,10),policy.pins[0]]),/authority/);
});
test('remote package and binary target URLs cannot survive offline proof',()=> {
  for(const text of [
    'import PackageDescription\nlet p=Package(dependencies:[.package(url:"https://example.invalid/p",from:"1.0.0")])',
    'import PackageDescription\nlet p=Package(targets:[.binaryTarget(name:"extra",url:"https://example.invalid/x",checksum:"abc")])',
    'import PackageDescription\nlet p=Package(dependencies:[.package(name: String("nested"), url:"https://example.invalid/p",from:"1.0.0")])',
  ])assert.throws(()=>validateManifest(text),/Non-local/);
});
test('all ten approved binaries map exactly; foreign plugin binary cannot be projected',()=> {
  for(const asset of policy.assets.filter(a=>a.filename.endsWith('.xcframework.zip'))) {
    const name=asset.filename.replace('.xcframework.zip','');
    const declaration='.binaryTarget(name:"'+name+'",url:"'+asset.url+'",checksum:"'+asset.sha256+'")';
    // A remote binary outside the exact wrapper is refused, even with a known checksum.
    for(const plugin of ['google_mlkit_translation','google_mlkit_language_id','google_mlkit_commons'])assert.throws(()=>projectMlKitManifest(declaration,plugin+'/Package.swift','/fixture/ApprovedMLKitBinaries','/fixture'),/Unapproved/);
  }
});
test('wrapper retains exactly the approved products/closure and no remote binary declaration',()=> {
  const binaries=policy.assets.filter(a=>a.filename.endsWith('.xcframework.zip'));
  const all=binaries.map(a=>a.filename.replace('.xcframework.zip',''));
  const original='import PackageDescription\nlet package=Package(products:['+
    policy.wrapperProducts.map(name=>'.library(name:"'+name+'",targets:'+JSON.stringify([...all,'Common'])+')').join(',')+
    ',.library(name:"Unused",targets:["Unused"])],targets:['+
    binaries.map(a=>'.binaryTarget(name:"'+a.filename.replace('.xcframework.zip','')+'",url:"'+a.url+'",checksum:"'+a.sha256+'")').join(',')+
    ',.binaryTarget(name:"Unused",url:"https://example.invalid/unused",checksum:"not-approved"),.target(name:"Common",dependencies:["MLKitCommon","GoogleToolboxForMac"])])';
  const output=projectMlKitManifest(original,'google-mlkit-swiftpm/Package.swift','/fixture/ApprovedMLKitBinaries','/fixture');
  validateManifest(output.text);assert.equal(output.removed.length,2);assert.ok(!output.text.includes('Unused'));
  for(const name of all)assert.ok(output.text.includes('.binaryTarget(name: '+JSON.stringify(name)+', path: '+JSON.stringify('ApprovedMLKitBinaries/'+name+'.xcframework')+')'));
  assert.equal((output.text.match(/\.binaryTarget\(/g)||[]).length,10);
  assert.ok(!output.text.includes('/fixture/'));
  assert.throws(()=>projectMlKitManifest(original,'google-mlkit-swiftpm/Package.swift','/outside/ApprovedMLKitBinaries','/fixture'),/inside package root/);
  const corrupted=original.replace(binaries[0].sha256,'f'.repeat(64));
  assert.throws(()=>projectMlKitManifest(corrupted,'google-mlkit-swiftpm/Package.swift','/fixture/ApprovedMLKitBinaries','/fixture'),/Unapproved/);
});

test('binary paths obey package-root rules while absolute package paths stay legal',()=> {
  for(const bad of ['/fixture/Approved.xcframework','../Approved.xcframework','nested/../../Approved.xcframework']) {
    const manifest='import PackageDescription\nlet p=Package(targets:[.binaryTarget(name:"Approved",path:'+JSON.stringify(bad)+')])';
    assert.throws(()=>validateManifest(manifest),/package-relative/);
  }
  validateManifest('import PackageDescription\nlet p=Package(dependencies:[.package(path:"/fixture/dependency")],targets:[.binaryTarget(name:"Approved",path:"ApprovedMLKitBinaries/Approved.xcframework")])');
});
