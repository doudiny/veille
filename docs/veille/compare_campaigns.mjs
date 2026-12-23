// Comparaison hors jeu. Les fichiers RUN et les sauvegardes restent hors du dépôt.
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'

const [legacyPath, specialPath, originalPath] = process.argv.slice(2)
assert(legacyPath && specialPath, 'Appel attendu : node docs/veille/compare_campaigns.mjs temoin.log special.log [reference.log]')
const models = JSON.parse(readFileSync(new URL('../../data/relics.json', import.meta.url))).models
const ids = models.map(m => m.id)
const heroes = ['rogue', 'mage', 'warrior']
const profiles = ['beginner', 'intermediate', 'experienced']
const kinds = ['combat', 'elite', 'event', 'boss']
const bosses = ['great_ringer', 'faceless_abbot', 'candle_widow']
const sum = (xs, f) => xs.reduce((s, x) => s + Number(f(x)), 0)
const round = x => Math.round(x * 100) / 100
const rate = (n, d) => d ? round(100 * n / d) : null
const key = r => [r.profile, r.hero, r.seed].join('/')
const wonElite = r => r.rooms.filter(f => f.kind === 'elite' && f.won).length

function readRuns(file, special) {
  const log = readFileSync(file, 'utf8')
  assert(!/ERROR|WARNING|Assertion failed|interrompu /i.test(log) && /^OK \/ /m.test(log), 'Journal incomplet ou en erreur : ' + file)
  if (log.includes('Abbaye v')) assert(/^Abbaye v6 · Cloche fendue · /m.test(log), file)
  const rows = new Map()
  for (const line of log.split(/\r?\n/)) {
    if (!line.startsWith('RUN ')) continue
    const r = JSON.parse(line.slice(4))
    const id = key(r)
    assert(!rows.has(id) && profiles.includes(r.profile) && heroes.includes(r.hero), id)
    assert(Number.isInteger(r.seed) && r.seed >= 1 && r.seed <= 300, id)
    assert(['complete', 'death'].includes(r.result) && r.won === (r.result === 'complete'), id)
    assert(bosses.includes(r.boss) && r.path.length === r.depth && r.depth >= 1 && r.depth <= 15, id)
    if (special !== undefined) {
      assert.equal(r.special, special, id)
      assert.equal(r.rooms.length, r.fights, id)
      assert(r.rooms.every((f, i) => kinds.includes(f.kind) && f.depth > (r.rooms[i-1]?.depth ?? 0)
        && f.depth <= r.depth && f.encounter && (f.won || i === r.rooms.length-1)), id)
      assert(r.rooms.every(f => f.hp_in > 0 && f.hp_out >= 0 && (f.hp_out > 0) === f.won), id)
      const last = r.rooms.at(-1)
      assert(last && last.won === r.won && last.depth === r.depth, id)
      assert.equal(last.kind === 'boss', r.depth === 15, id)
      if (last.kind === 'boss') {
        assert.equal(last.encounter, r.boss, id)
        assert.equal(last.hp_in, r.boss_hp, id)
      }
      assert.equal(r.offers, r.rooms.filter(f => f.won && f.kind !== 'boss' && (special || f.kind !== 'elite')).length, id)
      assert.equal(r.elites, r.rooms.filter(f => f.kind === 'elite').length, id)
      assert.equal(new Set(r.artifacts).size, r.artifacts.length, id)
      assert.equal(r.artifacts.filter(a => ids.includes(a)).length, special ? wonElite(r) : 0, id)
      const grant = r.boss_choice
      if (special && r.won) {
        assert(grant.relic ? ids.includes(grant.relic) && !r.artifacts.includes(grant.relic)
          : grant.stat && [2, 3].includes(grant.amount), id)
      } else assert.deepEqual(grant, {}, id)
      if (!special) assert.deepEqual(r.effects, {}, id)
      for (const [item, effect] of Object.entries(r.effects)) {
        assert(ids.includes(item) && r.artifacts.includes(item), id + ' / ' + item)
        assert(Object.values(effect).every(x => Number.isSafeInteger(x) && x >= 0), id)
        assert(effect.triggers >= 0 && effect.amount >= 0, id)
        if ('used' in effect) assert(effect.used <= effect.amount, id)
        if ('gross' in effect) assert(effect.amount <= effect.gross, id)
      }
    }
    rows.set(id, r)
  }
  assert.equal(rows.size, 2700, file)
  return rows
}

// IC de Wilson par classe. Les trois classes partagent les graines.
function wilson(k, n) {
  const z = 1.96, p = k/n, d = 1 + z*z/n
  const c = (p + z*z/(2*n)) / d
  const e = z * Math.sqrt((p*(1-p) + z*z/(4*n))/n) / d
  return [round(100*(c-e)), round(100*(c+e))]
}
function summarize(rows) {
  const n = rows.length, wins = sum(rows, r => r.won)
  const arrivals = rows.filter(r => r.depth === 15)
  const combats = rows.flatMap(r => r.rooms)
  const stages = Array.from({length: 15}, (_, i) => sum(rows, r => !r.won && r.depth === i+1))
  const group = (values, fn) => Object.fromEntries(values.map(v => [v, fn(v)]))
  const vs = group(bosses, id => {
    const seen = arrivals.filter(r => r.boss === id)
    const beat = sum(seen, r => r.won)
    return { starts: sum(rows, r => r.boss === id), seen: seen.length, beat, pct: rate(beat, seen.length) }
  })
  const losses = group(kinds, k => {
    const rooms = combats.filter(f => f.kind === k)
    const deaths = sum(rooms, f => !f.won)
    return { fights: rooms.length, deaths, pct: rate(deaths, rooms.length) }
  })
  const fights = {}
  for (const f of combats) {
    const stat = fights[f.encounter] ??= [0,0]
    stat[0]++
    if (!f.won) stat[1]++
  }
  const reached = arrivals.length
  return {
    n, half: sum(rows, r => r.depth >= 8), reached, wins, pct: rate(wins,n),
    ...(n === 300 ? { wilson95: wilson(wins,n) } : {}),
    bossPct: rate(wins, reached), vs, losses, stages, fights,
    hpBoss: reached ? round(sum(arrivals,r => r.boss_hp) / reached) : null,
    deckBoss: reached ? round(sum(arrivals,r => r.boss_deck) / reached) : null,
    clears: sum(rows,wonElite), withEliteClear: sum(rows,r => wonElite(r) > 0),
    bonusBoss: sum(rows, r => Boolean(r.boss_choice.relic)),
    skips: sum(rows,r => r.skips), offers: sum(rows,r => r.offers)
  }
}
function compare(pairs) {
  const before = summarize(pairs.map(p => p.a))
  const after = summarize(pairs.map(p => p.b))
  const gained = sum(pairs, ({a,b}) => b.won && !a.won)
  const lost = sum(pairs, ({a,b}) => a.won && !b.won)
  const differentPaths = sum(pairs, ({a,b}) => a.path.some((room,i) => i < b.path.length && room !== b.path[i]))
  const delta = rate(gained-lost, pairs.length)
  const holders = pairs.filter(({b}) => wonElite(b) > 0)
  const earlyLoss = sum(pairs, ({a}) => !wonElite(a) && a.depth < 15)
  const items = {}
  for (const id of ids) {
    const samples = holders.filter(({b}) => b.artifacts.includes(id))
    const contribution = {}
    for (const {b} of samples) {
      for (const [field, value] of Object.entries(b.effects[id] ?? {})) {
        contribution[field] = (contribution[field] ?? 0) + value
      }
    }
    items[id] = { acquired: samples.length, activated: sum(samples, ({b}) => !!b.effects[id]?.triggers),
      seen: sum(samples, ({b}) => b.depth === 15), wins: sum(samples, ({b}) => b.won), ...contribution }
  }
  return { before, after, gained, lost, delta, differentPaths, earlyLoss, items }
}
const historical = readRuns(legacyPath, false)
const current = readRuns(specialPath, true)
const reference = originalPath && readRuns(originalPath)
const pairs = [...historical.keys()].sort().map(id => {
  const a = historical.get(id), b = current.get(id)
  if (reference) {
    const ref = reference.get(id)
    for (const [field, value] of Object.entries(ref)) assert.deepEqual(a[field], value, id + ' / ' + field)
  }
  assert.equal(a.boss, b.boss, id)
  // Jusqu'à la première récompense d'élite, les règles des deux groupes coïncident.
  const first = a.rooms.findIndex(f => f.kind === 'elite' && f.won)
  const prefix = first < 0 ? a.rooms : a.rooms.slice(0, first + 1)
  assert.deepEqual(prefix, first < 0 ? b.rooms : b.rooms.slice(0, first + 1), id + ' / combats')
  const depth = prefix.at(-1).depth
  assert.deepEqual(a.path.slice(0, depth), b.path.slice(0, depth), id + ' / chemin')
  return {a,b}
})
const report = {
  worldVersion: 6, startingArtifact: 'bell', seeds: [1, 300],
  referenceVerified: Boolean(reference),
  fingerprint: createHash('sha256').update(JSON.stringify(pairs)).digest('hex'),
  profiles: {}
}
for (const profile of profiles) {
  const sample = pairs.filter(p => p.a.profile === profile)
  const all = compare(sample)
  const classes = Object.fromEntries(heroes.map(h => [h, compare(sample.filter(p => p.a.hero === h))]))
  report.profiles[profile] = {all, classes}
}
console.log(JSON.stringify(report,null,2))
