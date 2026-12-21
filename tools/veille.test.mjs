// Exercice jetable dans un clone local. Aucun commit et aucun accès au dépôt distant.
import assert from 'node:assert/strict'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { execFileSync, spawnSync } from 'node:child_process'

const source = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const parent = fs.realpathSync(os.tmpdir())
const tmp = fs.mkdtempSync(path.join(parent, 'veille-workflow-'))
const root = path.join(tmp,'Veille')
const home = root+'-worktrees'
const pilot = path.join(home,'pilote')
const git = (...args) => execFileSync('git',args,{encoding:'utf8',windowsHide:true}).trim()
const write = (file,body) => fs.writeFileSync(file,body)
const at = (role,file) => path.join(pilot,role,file)
function run(expected,...args) {
  const r=spawnSync(process.execPath,['tools/veille.mjs',...args],{cwd:root,encoding:'utf8',windowsHide:true})
  const text=r.stdout+r.stderr
  if (expected) {
    assert.notEqual(r.status,0,text)
    assert.match(text,expected)
  } else assert.equal(r.status,0,text)
  return text
}
const ok=(...args)=>run(null,...args)
const planFile=path.join(tmp,'plan.json')
try {
  git('clone','--no-local','--quiet','--',source,root)
  for (const f of ['tools/veille.mjs','tools/veille.test.mjs','tools/Check-Agents.ps1',
    'docs/veille/WORKFLOW.md','README.md','AGENTS.md','docs/veille/PROGRESS.md','docs/veille/INDEX.md',
    '.codex/config.toml',...['implementation','art_director','qa'].map(r=>'.codex/agents/'+r+'.toml')]) {
    if (!fs.existsSync(path.join(source,f))) continue
    fs.mkdirSync(path.dirname(path.join(root,f)),{recursive:true})
    fs.copyFileSync(path.join(source,f),path.join(root,f))
  }
  const paths=['data/référence test.txt','veille_visuals/essai.bin','tests/témoin.txt']
  const plan={lot:'pilote',base:git('-C',root,'rev-parse','HEAD'),
    validation:'Exercice isolé du workflow uniquement',acceptance:'Copie et contrôles',tasks:{
      implementation:{goal:'Texte',files:[paths[0]]}, art_director:{goal:'Binaire',files:[paths[1]]},
      qa:{goal:'Témoin',files:[paths[2]]}, integration:{goal:'Revue',files:['src/main.gd']}}}
  for (const [file,pattern] of [['src/main.gd',/Hors périmètre/],['src/../data/test',/Chemin refusé/],
    ['data/Référence test.txt',/Double attribution/]]) {
    const bad=structuredClone(plan)
    bad.tasks.implementation.files.push(file)
    write(planFile,JSON.stringify(bad))
    run(pattern,'init',planFile)
  }
  const bad=structuredClone(plan)
  bad.tasks.qa.files.push('tests/fixtures/history.json')
  write(planFile,JSON.stringify(bad))
  run(/Hors périmètre/,'init',planFile)
  write(planFile,JSON.stringify(plan))
  const local=path.join(root,'travail-local.txt')
  write(local,'préserver')
  run(/Travaux locaux/,'init',planFile)
  assert.equal(fs.readFileSync(local,'utf8'),'préserver')
  fs.unlinkSync(local)
  ok('init',planFile)
  run(/déjà utilisé/,'init',planFile)
  write(path.join(home,'lock'),'occupé')
  run(/verrouillé/,'resume')
  fs.unlinkSync(path.join(home,'lock'))
  assert.equal(git('-C',root,'worktree','list','--porcelain').match(/^detached$/gm).length,4)
  console.log('OK / plan, propriété, base, quatre worktrees, concurrence et protection des références')
  const latest=()=>fs.readdirSync(pilot).filter(f=>f.endsWith('.json')).sort().at(-1)
  const journal='000002.json'
  const saved=fs.readFileSync(path.join(pilot,journal))
  write(path.join(pilot,journal),'{')
  run(/JSON|Unexpected|Expected/,'resume')
  write(path.join(pilot,journal),saved)
  ok('resume')
  const stray=at('qa','tests/imprévu.txt')
  write(stray,'hors périmètre')
  run(/hors mission/,'submit','qa','Bilan')
  fs.unlinkSync(stray)
  const pic=Buffer.from([0,10,13,10,255,1])
  write(at('art_director',paths[1]),pic)
  write(at('implementation',paths[0]),'version 1')
  write(at('qa',paths[2]),'essai')
  for(const r of ['implementation','art_director','qa']) ok('submit',r,'Première livraison')
  write(at('implementation',paths[0]),'version 2')
  run(/Livraison modifiée/,'collect','implementation')
  ok('revise','implementation','Réviser')
  ok('submit','implementation','Livraison corrigée')
  write(at('integration',paths[1]),'concurrent')
  run(/Divergence/,'collect','art_director')
  assert.equal(fs.readFileSync(at('integration',paths[1]),'utf8'),'concurrent')
  fs.unlinkSync(at('integration',paths[1]))
  ok('collect','art_director')
  assert.deepEqual(fs.readFileSync(at('integration',paths[1])),pic)
  run(/déjà intégrée/,'collect','art_director')
  // Rejouer un arrêt après copie et avant l'enregistrement final, puis une correction de la source.
  fs.unlinkSync(path.join(pilot,latest()))
  write(at('art_director',paths[1]),Buffer.from([5,4]))
  run(/Copie interrompue/,'resume')
  run(/modifiée depuis la revue/,'collect','art_director')
  ok('recover','Inspection des deux versions')
  assert.deepEqual(fs.readFileSync(at('integration',paths[1])),pic)
  ok('submit','art_director','Après interruption')
  ok('collect','art_director')
  assert.deepEqual(fs.readFileSync(at('integration',paths[1])),Buffer.from([5,4]))
  ok('collect','implementation')
  ok('collect','qa')
  ok('revise','implementation','Retour QA')
  write(at('implementation',paths[0]),'version 3')
  ok('submit','implementation','Révision 3')
  ok('collect','implementation')
  assert.equal(fs.readFileSync(at('integration',paths[0]),'utf8'),'version 3')
  run(/Tests à refaire/,'close','Fin')
  console.log('OK / journal, reprise, conflit, octets, corrections, double intégration et clôture prématurée')
  if(process.argv.includes('--godot')) {
    console.log(ok('test'))
    assert.match(ok('resume'),/à jour : true/)
    ok('close','Fin de qualification isolée')
    assert.match(ok('status'),/Aucun lot actif/)
    assert.equal(git('-C',root,'rev-parse','HEAD'),plan.base)
    console.log('OK / import, régressions sur intégration, reprise et clôture sans commit')
  }
} finally {
  const real=fs.realpathSync(tmp)
  assert.equal(path.dirname(real),parent)
  assert.match(path.basename(real),/^veille-workflow-[a-zA-Z0-9]{6}$/)
  fs.rmSync(real,{recursive:true,maxRetries:3})
}
