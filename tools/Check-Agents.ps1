# Sonde facultative. Deux tours CLI réels, en lecture seule, sur un compte connecté.
#Requires -Version 7.0
param([string]$Codex)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (!$Codex) {
    $Codex = (Get-Command codex.exe -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (!$Codex -and $env:LOCALAPPDATA) {
        $Codex = (Get-ChildItem "$env:LOCALAPPDATA/OpenAI/Codex/bin/*/codex.exe" -File |
            Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1).FullName
    }
}
if (!$Codex) { throw 'Indiquer le chemin de codex.exe avec -Codex.' }
if (!$env:CODEX_HOME) { $env:CODEX_HOME = Join-Path $HOME '.codex' }
function Invoke-VeilleProbe([string[]]$Options) {
    $lines = '' | & $Codex @Options
    if ($LASTEXITCODE -ne 0) { throw "Codex a renvoyé $LASTEXITCODE" }
    $events = @($lines | ForEach-Object { ConvertFrom-Json -InputObject $_ -Depth 100 })
    if ($events.type -contains 'turn.failed' -or $events.type -notcontains 'turn.completed') {
        throw 'Tour CLI incomplet.'
    }
    return $events
}
Push-Location -LiteralPath $root
try {
    & $Codex --version
    if ($LASTEXITCODE -ne 0) { throw 'Codex indisponible.' }
    & $Codex login status
    if ($LASTEXITCODE -ne 0) { throw 'Connexion Codex à vérifier.' }
    $nonce = [guid]::NewGuid().ToString('N').Substring(0,12)
    $prompt = @"
Qualification des profils de Veille, sans lancement de lot. Délègue explicitement et en parallèle aux trois types personnalisés implementation, art_director, qa via les outils natifs. Transmets séparément à chaque agent, sans historique si possible, cette mission autonome : « Réponds uniquement par l’intitulé exact de tes rapports défini dans tes instructions de rôle. Ne consulte rien et n’utilise aucun outil. » Attends les 3 réponses. Réponds avec les trois titres et la référence $nonce. Ne simule jamais un agent. Aucun accès fichier, aucune commande, aucune création d’image, aucun autre outil que la collaboration.
"@
    $events = Invoke-VeilleProbe @('exec','--sandbox','read-only','--subagents','--json',$prompt)
    $id = ($events | Where-Object type -eq 'thread.started' | Select-Object -First 1).thread_id
    if (!$id) { throw 'Session non identifiable.' }
    $calls = @($events | Where-Object { $_.type -eq 'item.completed' -and
        $_.item.tool -eq 'spawn_agent' -and $_.item.status -eq 'completed' })
    if ($calls.Count -lt 3) { throw "Moins de trois délégations confirmées dans $id." }
    $report = ($events | Where-Object { $_.item.type -in 'agent_message','collab_tool_call','sub_agent_activity' } |
        ForEach-Object { $_.item | ConvertTo-Json -Depth 50 -Compress }) -join ' '
    foreach ($title in 'Développement · Compatibilité','Atelier · Raccord visuel','Recette · Preuves') {
        if (!$report.Contains($title)) {
            $events | Where-Object { $_.item.type -eq 'agent_message' } | ForEach-Object { $_.item.text }
            throw "Profil à vérifier dans $id — $title"
        }
    }
    "OK / Trois profils délégués, session $id"
    $again = Invoke-VeilleProbe @('exec','--sandbox','read-only','resume','--json',$id,'Qualification seule. Réponds avec la référence aléatoire du premier tour. Aucun outil, aucune modification.')
    $reply = ($again | Where-Object { $_.item.type -eq 'agent_message' } | ForEach-Object { $_.item.text }) -join ' '
    if (!$reply.Contains($nonce)) { throw 'Référence de reprise absente.' }
    'OK / Reprise de la session par identifiant'
} finally {
    Pop-Location
}
