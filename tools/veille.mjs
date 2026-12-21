// Pilotage local de Veille. Node 20+, sans paquet externe, sans opération de publication.
import fs from 'node:fs'
import path from 'node:path'
import { execFileSync, spawnSync } from 'node:child_process'
import { createHash, randomUUID } from 'node:crypto'
import { fileURLToPath } from 'node:url'

const root = fs.realpathSync(path.join(path.dirname(fileURLToPath(import.meta.url)), '..'))
const home = root + '-worktrees'
const active = path.join(home, 'active')
const lock = path.join(home, 'lock')
const workers = ['implementation', 'art_director', 'qa']
const roles = [...workers, 'integration']
const shared = ['src/main.gd', 'src/duel_stage.gd', 'veille_visuals/battle_view.gd']
const setup = ['AGENTS.md', 'README.md', 'docs/veille/INDEX.md', 'docs/veille/PROGRESS.md',
  'docs/veille/WORKFLOW.md', '.codex/config.toml', ...workers.map(r => '.codex/agents/' + r + '.toml'),
  'tools/veille.mjs', 'tools/veille.test.mjs', 'tools/Check-Agents.ps1']
const [action, arg, ...rest] = process.argv.slice(2)
const ensure = (ok, message) => { if (!ok) throw new Error(message) }
const read = f => fs.readFileSync(f, 'utf8')
const json = f => JSON.parse(read(f))
const digest = data => createHash('sha256').update(data).digest('hex')
const hash = f => fs.existsSync(f) ? digest(fs.readFileSync(f)) : null
const same = (a,b) => JSON.stringify(a) === JSON.stringify(b)
const git = (cwd, ...args) => execFileSync('git', args, { cwd, encoding:'utf8', windowsHide:true,
  env:{...process.env, GIT_OPTIONAL_LOCKS:'0'}, maxBuffer: 8*1024*1024 })
const head = cwd => git(cwd,'rev-parse','HEAD').trim()
let commonDir
const note = words => {
  const s = words.join(' ').trim()
  ensure(s, 'Préciser le compte rendu ou le motif.')
  return s
}

// Les réservations sont des fichiers précis, y compris les métadonnées Godot.
function safePath(base, name) {
  ensure(typeof name === 'string' && name.split('/').every(p =>
    p && !p.startsWith('.') && !/[. ]$|[<>:"\\|?*\x00-\x1f]/.test(p) &&
    !/^(con|nul|aux|prn|com\d|lpt\d)(\.|$)/i.test(p)), 'Chemin refusé : '+name)
  let f = base
  for (const p of name.split('/')) {
    f = path.join(f,p)
    const st = fs.lstatSync(f,{throwIfNoEntry:false})
    ensure(!st || !st.isSymbolicLink(), 'Lien ou jonction : '+f)
  }
  ensure(!fs.existsSync(f) || fs.statSync(f).isFile(), 'Fichier attendu : '+f)
  return f
}
function validate(plan) {
  ensure(/^[a-z0-9][a-z0-9_-]{0,39}$/.test(plan.lot || '') && typeof plan.lot === 'string',
    'Identifiant de lot invalide.')
  safePath(home,plan.lot + '/plan.json')
  ensure(plan.base === head(root), 'Le HEAD diffère du plan.')
  for (const k of ['validation','acceptance']) ensure(typeof plan[k] === 'string' && plan[k].trim(), k+' requis')
  ensure(same(Object.keys(plan.tasks).sort(), [...roles].sort()), 'Quatre missions attendues.')
  const reserved = new Set()
  for (const role of roles) {
    const task = plan.tasks[role]
    ensure(typeof task.goal === 'string' && task.goal.trim() && Array.isArray(task.files), 'Mission invalide : '+role)
    for (const f of task.files) {
      safePath(root,f)
      const key = f.normalize('NFC').toLowerCase()
      ensure(![...reserved].some(old=>old===key || old.startsWith(key+'/') || key.startsWith(old+'/')),
        'Double attribution : '+f)
      reserved.add(key)
      const allowed = {
        implementation:/^(src|data)\//,
        art_director:/^(veille_visuals\/|src\/(?:[a-z_]+_view|card_button|route_map)\.gd(?:\.uid)?$)/,
        qa:/^tests\//,
        integration:/^(src\/|veille_visuals\/|docs\/veille\/|README\.md$|main\.tscn$|project\.godot$|export_presets\.cfg$)/
      }[role]
      ensure(allowed.test(f) && !/^tests\/fixtures(\/|$)|^docs\/veille\/archives\//i.test(f) &&
        (role === 'integration' || !shared.some(s=>s.toLowerCase() === key || s+'.uid' === key)) &&
        !/\.(tmp|bak|pck|exe|log|pem|key)$|(^|\/)profile\.json/i.test(f), 'Hors périmètre : '+f)
    }
  }
}

function changes(cwd) {
  const list = git(cwd,'status','--porcelain=v1','--untracked-files=all','-z').split('\0').filter(Boolean)
  return list.map(line => {
    ensure([' M','??'].includes(line.slice(0,2)), 'Index, déplacement ou suppression à examiner : '+line)
    return line.slice(3)
  }).sort()
}
function bootstrap() {
  const files = changes(root)
  ensure(files.every(f=>setup.includes(f)), 'Travaux locaux à isoler avant le lot : '+files.join(', '))
  return Object.fromEntries(files.map(f=>[f,hash(path.join(root,f))]))
}

let dir, state
const work = role => path.join(dir,role)
function save(event) {
  state.events.push({time:new Date().toISOString(), event})
  const tmp = path.join(dir,randomUUID()+'.tmp')
  const target = path.join(dir,String(state.events.length).padStart(6,'0')+'.json')
  const record={checksum:digest(JSON.stringify(state)),state}
  fs.writeFileSync(tmp,JSON.stringify(record,null,2)+'\n',{flag:'wx',flush:true})
  fs.linkSync(tmp,target) // Publication atomique sans remplacer une révision précédente.
  fs.unlinkSync(tmp)
}
function load() {
  const id = read(active).trim()
  ensure(/^[a-z0-9][a-z0-9_-]{0,39}$/.test(id),'Identifiant actif illisible.')
  dir = path.join(home,id)
  ensure(!fs.lstatSync(dir).isSymbolicLink(),'Dossier de lot redirigé.')
  const files = fs.readdirSync(dir).filter(f=>/^\d{6}\.json$/.test(f)).sort()
  ensure(files.length && files.every((f,i)=>parseInt(f,10)===i+1),'Historique incomplet dans '+dir)
  for (const [i,name] of files.entries()) {
    const {checksum,state:next}=json(safePath(dir,name))
    ensure(next && checksum===digest(JSON.stringify(next)) && next.plan.lot===id &&
      next.events.length===i+1 && (!state || (same(next.plan,state.plan) &&
      same(next.events.slice(0,-1),state.events))), 'Journal incohérent : '+name)
    state=next
  }
}
function guard() {
  validate(state.plan)
  ensure(same(bootstrap(),state.overlay),'État du dépôt principal modifié depuis le départ.')
}
function verifyTree(cwd) {
  commonDir ??= fs.realpathSync(git(root,'rev-parse','--path-format=absolute','--git-common-dir').trim())
  const [top,common,sha,branch]=git(cwd,'rev-parse','--show-toplevel','--path-format=absolute',
    '--git-common-dir','HEAD','--abbrev-ref','HEAD').trim().split(/\r?\n/)
  ensure(!fs.lstatSync(cwd).isSymbolicLink() && fs.realpathSync(top)===fs.realpathSync(cwd)
    && fs.realpathSync(common)===commonDir && sha===state.plan.base && branch==='HEAD',
    'Worktree inattendu : '+cwd)
}
function prepare() {
  guard()
  for (const role of roles) {
    if (state.ready.includes(role)) { verifyTree(work(role)); continue }
    const cwd=work(role)
    if (!fs.existsSync(cwd)) git(root,'worktree','add','--detach',cwd,state.plan.base)
    verifyTree(cwd)
    ensure(changes(cwd).every(f=>Object.hasOwn(state.overlay,f) && hash(path.join(cwd,f))===state.overlay[f]),
      'Travaux inattendus dans '+cwd)
    // Permet de qualifier le workflow lui-même avant son premier commit.
    for (const [f,expected] of Object.entries(state.overlay)) {
      const dest=path.join(cwd,f)
      if (hash(dest)===expected) continue
      fs.mkdirSync(path.dirname(dest),{recursive:true})
      fs.copyFileSync(path.join(root,f),dest)
      ensure(hash(dest)===expected,'Copie de configuration instable : '+f)
    }
    if (role==='integration') {
      ensure(changes(cwd).every(f=>Object.hasOwn(state.overlay,f)), 'Intégration déjà modifiée.')
      for (const r of workers) state.integrated[r]=filesAt(r)
    }
    state.ready.push(role)
    save('Prêt : '+cwd)
  }
}
function snapshot(role) {
  const cwd=work(role)
  verifyTree(cwd)
  const owned=state.plan.tasks[role].files
  const paths=changes(cwd)
  for (const f of Object.keys(state.overlay)) {
    if (!owned.includes(f)) ensure(hash(path.join(cwd,f))===state.overlay[f], 'Configuration modifiée : '+f)
  }
  for (const f of paths) {
    if (owned.includes(f) || Object.hasOwn(state.overlay,f)) continue
    if (role==='integration' && workers.some(r=>state.plan.tasks[r].files.includes(f))) continue
    throw new Error('Modification hors mission de '+role+' : '+f)
  }
  return Object.fromEntries(owned.map(f=>[f,hash(safePath(cwd,f))]))
}

function filesAt(role) {
  return Object.fromEntries(state.plan.tasks[role].files.map(f=>[f,hash(safePath(work('integration'),f))]))
}
function audit() {
  guard()
  ensure(state.ready.length===roles.length,'Préparation interrompue. Utiliser resume.')
  const current={}
  for (const r of roles) {
    current[r]=snapshot(r)
    if (workers.includes(r)) {
      if (state.reports[r]) ensure(same(current[r],state.reports[r]),'Livraison modifiée : '+r)
      ensure(same(filesAt(r),state.integrated[r]),'Divergence dans la copie intégrée : '+r)
    }
  }
  return digest(JSON.stringify(current))
}
function collect(role) {
  ensure(workers.includes(role) && state.reports[role] && !state.done.includes(role),'Livraison absente ou déjà intégrée.')
  if (!state.pending) {
    audit()
    state.pending=role
    save('Revue effectuée, copie en attente : '+role)
  }
  ensure(state.pending===role,'Terminer la copie de '+state.pending)
  guard()
  const src=snapshot(role)
  ensure(same(src,state.reports[role]), 'Livraison modifiée depuis la revue.')
  snapshot('integration')
  for (const [f,h] of Object.entries(src)) {
    const dest=safePath(work('integration'),f)
    const previous=state.integrated[role][f]
    if (hash(dest)===h) continue // Reprise après copie partielle.
    ensure(h && hash(dest)===previous,'Destination divergente ou suppression : '+f)
    fs.mkdirSync(path.dirname(dest),{recursive:true})
    const data=fs.readFileSync(safePath(work(role),f))
    ensure(digest(data)===h,'Source modifiée : '+f)
    const tmp=dest+'.'+randomUUID()+'.tmp'
    fs.writeFileSync(tmp,data,{flag:'wx',flush:true})
    ensure(hash(dest)===previous,'Modification concurrente : '+f)
    if (previous===null) { fs.linkSync(tmp,dest); fs.unlinkSync(tmp) }
    else fs.renameSync(tmp,dest)
    ensure(hash(dest)===h,'Copie incomplète : '+f)
  }
  state.integrated[role]=src
  state.done.push(role)
  state.pending=null
  state.tested=null
  audit()
  save('Intégré après revue : '+role)
}
function recover(reason) {
  // Ne reconnaître que les octets antérieurs ou ceux d'une livraison déjà examinée.
  const r=state.pending
  ensure(workers.includes(r),'Aucune copie interrompue.')
  guard()
  snapshot('integration')
  const actual=filesAt(r)
  for (const [f,h] of Object.entries(actual)) {
    ensure(h===state.integrated[r][f] || h===state.reports[r][f], 'Conflit manuel : '+f)
  }
  state.integrated[r]=actual
  state.pending=null
  state.tested=null
  delete state.reports[r]
  save('Reprise partielle de '+r+', nouvelle livraison obligatoire — '+reason)
}
function test() {
  const before=audit()
  ensure(state.done.length===workers.length,'Livraisons incomplètes.')
  const cwd=work('integration')
  const exe=process.env.GODOT || (process.platform==='win32' ?
    path.join(process.env.USERPROFILE,'Downloads','Godot_v4.8-stable_win64.exe','Godot_v4.8-stable_win64_console.exe') : 'godot')
  state.tested=null
  const log=path.join(dir,'godot-'+randomUUID()+'.log')
  save('Début des régressions : '+log)
  function run(args, marker) {
    const res=spawnSync(exe,['--headless',...args],{cwd,encoding:'utf8',timeout:180000,windowsHide:true})
    const out=res.stdout+'\n'+res.stderr
    fs.appendFileSync(log,'--headless '+args.join(' ')+' (code '+res.status+')\n'+out+'\n')
    if (res.error) throw res.error
    ensure(res.status===0 && !/\bERROR\b|Assertion failed/i.test(out) && out.includes(marker),
      'Contrôle Godot en échec, voir '+log)
  }
  run(['--import'],'Godot Engine v4.8.')
  run(['--quit'],'Godot Engine v4.8.')
  run(['--script','tests/check.gd'],'OK / 1 000 graines, 9 combinaisons, duel, victoire, défaite et revanche')
  ensure(audit()===before,'Modifications pendant les tests.')
  state.tested=before
  save('Régressions réussies : '+log)
}
function run() {
  if (action==='init') {
    ensure(arg,'Fichier de plan requis.')
    const plan=json(arg)
    validate(plan)
    const overlay=bootstrap()
    dir=path.join(home,plan.lot)
    ensure(!fs.existsSync(active) && !fs.existsSync(dir),'Autre lot actif ou identifiant déjà utilisé.')
    fs.mkdirSync(dir)
    state={plan,overlay,ready:[],reports:{},integrated:{},done:[],pending:null,tested:null,events:[]}
    save('Plan validé par le joueur selon la référence fournie.')
    fs.writeFileSync(active,plan.lot,{flag:'wx',flush:true})
  } else {
    if (action==='status' && !fs.existsSync(active)) return console.log('Aucun lot actif.')
    load()
  }
  if (action==='init' || action==='resume') {
    prepare()
  }
  if (action==='status' || action==='resume' || action==='init') {
    console.log(dir,JSON.stringify(state,null,2))
    ensure(!state.pending,'Copie interrompue. Examiner puis relancer collect '+state.pending)
    const current=audit()
    console.log('Régressions à jour : '+(state.tested===current))
    return
  }
  if (action==='recover') return recover(note([arg,...rest]))
  ensure(state.ready.length===roles.length,'Utiliser resume avant toute intervention.')
  ensure(!state.pending || action==='collect','Copie interrompue : '+state.pending)
  if (action==='note') {
    ensure(roles.includes(arg),'Responsable inconnu.')
    save(arg+' — '+note(rest))
  } else if (action==='revise') {
    ensure(workers.includes(arg),'Rôle inconnu.')
    const why=note(rest)
    delete state.reports[arg]
    state.done=state.done.filter(r=>r!==arg)
    state.tested=null
    save('Correction demandée à '+arg+' — '+why)
  } else if (action==='submit') {
    ensure(workers.includes(arg) && !state.reports[arg],'Rôle absent ou livraison déjà enregistrée.')
    guard()
    state.reports[arg]=snapshot(arg)
    save('Livré par '+arg+' — '+note(rest))
  } else if (action==='collect') collect(arg)
  else if (action==='test') test()
  else if (action==='close') {
    ensure(state.done.length===workers.length && audit()===state.tested,'Tests à refaire ou livraisons manquantes.')
    save('Fin de suivi local sans publication — '+note([arg,...rest]))
    fs.unlinkSync(active)
  } else throw new Error('Commande inconnue.')
  console.log(state.events.at(-1))
}

function main() {
  if (!action || action==='--help') return console.log(
    'Veille : init PLAN.json | status | resume | note RÔLE TEXTE | submit RÔLE BILAN | revise RÔLE MOTIF | collect RÔLE | recover MOTIF | test | close JUSTIFICATIF')
  if (!fs.existsSync(home) && action==='status') return console.log('Aucun lot actif.')
  fs.mkdirSync(home,{recursive:true})
  ensure(!fs.lstatSync(home).isSymbolicLink(),'Dossier de travail redirigé.')
  if (action==='status') {
    if (fs.existsSync(lock)) console.log('Opération en cours ou interrompue : '+read(lock))
    return run()
  }
  try { fs.writeFileSync(lock,JSON.stringify({pid:process.pid,action,time:new Date()}),{flag:'wx'}) }
  catch (err) {
    if (err.code==='EEXIST') throw new Error('Pilotage verrouillé. Examiner '+lock)
    throw err
  }
  try { run() } finally { fs.unlinkSync(lock) }
}
try { main() } catch (err) { console.error(err.message); process.exitCode=1 }
