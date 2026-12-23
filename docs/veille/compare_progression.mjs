// Comparer les distributions à graine, classe, profil et règles de récompense identiques.
import { readFileSync } from 'node:fs'
import { createHash } from 'node:crypto'
import assert from 'node:assert/strict'

const profiles = ['beginner', 'intermediate', 'experienced']
const heroes = ['rogue', 'mage', 'warrior']
const id = r => [r.profile, r.hero, r.seed].join('/')
const sum = (xs, fn) => xs.reduce((n, x, i) => n + Number(fn(x, i)), 0)
const ratio = (a, b) => b ? Math.round(100 * a / b) / 100 : null
const ordinary = r => r.rooms.filter(f => f.kind === 'combat')
const by = (keys, fn) => Object.fromEntries(keys.map(k => [k, fn(k)]))

function repeats(r) {
  const fights = ordinary(r)
  return sum(fights, (f, i) => f.depth >= 4 && f.encounter === fights[i - 1]?.encounter)
}

function read(file, version) {
  const log = readFileSync(file, 'utf8')
  const lines = log.split(/\r?\n/)
  const headers = lines.filter(l => l.startsWith('Abbaye v'))
  assert(headers.length === 1 && headers[0].startsWith('Abbaye v' + version + ' · Cloche fendue · graines 1 à 300'), file)
  assert(!/ERROR|WARNING|interrompu|Assertion failed/i.test(log) && /^OK \/ .*2700 parcours/m.test(log), file)
  const rows = new Map()
  for (const line of lines) {
    if (!line.startsWith('RUN ')) continue
    const r = JSON.parse(line.slice(4))
    const key = id(r)
    assert(!rows.has(key) && profiles.includes(r.profile) && heroes.includes(r.hero), key)
    assert(Number.isInteger(r.seed) && r.seed >= 1 && r.seed <= 300 && r.special === true, key)
    assert(['complete', 'death'].includes(r.result) && r.won === (r.result === 'complete'), key)
    assert(r.path.length === r.depth && r.depth <= 15 && r.rooms.length === r.fights, key)
    const last = r.rooms.at(-1)
    assert(last?.won === r.won && last.depth === r.depth && last.encounter === r.encounter, key)
    assert((last.kind === 'boss') === (r.depth === 15) && (!r.won || r.depth === 15), key)
    assert(['great_ringer', 'faceless_abbot', 'candle_widow'].includes(r.boss), key)
    if (r.depth === 15) assert.equal(last.encounter, r.boss, key)
    assert.equal(Object.keys(r.boss_choice).length > 0, r.won, key)
    for (const [i, f] of r.rooms.entries()) {
      assert(['combat','event','elite','boss'].includes(f.kind) && f.encounter, key)
      assert(f.depth > (r.rooms[i - 1]?.depth ?? 0) && f.hp_in > 0 && f.hp_out >= 0, key)
      assert((f.hp_out > 0) === f.won && (f.won || f === last), key)
      if (version === 7 && f.depth < 12) assert(!['grave_pack', 'bound_choir'].includes(f.encounter), key)
    }
    if (version === 7) assert.equal(repeats(r), 0, key)
    rows.set(key, r)
  }
  assert.equal(rows.size, 2700, file)
  return rows
}

function stats(rows) {
  const fights = rows.flatMap(ordinary)
  const depths = by(Array.from({length: 14}, (_, i) => i+1), d => {
    const rooms = fights.filter(f => f.depth === d)
    return {
      fights: rooms.length,
      meanNetLoss: ratio(sum(rooms, f => f.hp_in - f.hp_out), rooms.length),
      deaths: sum(rooms, f => !f.won),
      allDeaths: sum(rows, r => !r.won && r.depth === d)
    }
  })
  const arrivals = rows.filter(r => r.depth === 15)
  return {
    starts: rows.length, at8: sum(rows, r => r.depth >= 8), arrivals: arrivals.length,
    wins: sum(rows, r => r.won), hpBoss: ratio(sum(arrivals, r => r.boss_hp), arrivals.length),
    repeats: sum(rows, repeats), depths
  }
}

function compare(pairs) {
  return {
    v6: stats(pairs.map(p => p.a)), v7: stats(pairs.map(p => p.b)),
    gained: sum(pairs, p => p.b.won && !p.a.won), lost: sum(pairs, p => p.a.won && !p.b.won)
  }
}

assert.equal(process.argv.length, 4, 'Utiliser deux journaux runs, v6 special puis v7 special')
const baseline = read(process.argv[2], 6)
const current = read(process.argv[3], 7)
const pairs = [...baseline.keys()].sort().map(key => {
  const a = baseline.get(key), b = current.get(key)
  assert.equal(a.boss, b.boss, key)
  assert.deepEqual(a.path.slice(0, 3), b.path.slice(0, 3), key)
  assert.deepEqual(a.rooms.filter(f => f.depth <= 3), b.rooms.filter(f => f.depth <= 3), key)
  return {a, b}
})
const report = {
  fingerprint: createHash('sha256').update(JSON.stringify(pairs)).digest('hex'),
  profiles: by(profiles, profile => {
    const sample = pairs.filter(p => p.a.profile === profile)
    return { all: compare(sample), classes: by(heroes, hero => compare(sample.filter(p => p.a.hero === hero))) }
  })
}
console.log(JSON.stringify(report, null, 2))
