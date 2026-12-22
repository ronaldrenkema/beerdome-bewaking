# Taakplanner op de mini-pc: elke 10 minuten (en maandag 08:00 met -Weekbericht).
param([switch]$Weekbericht)
$ErrorActionPreference = 'Continue'
$map = Split-Path $PSScriptRoot -Parent
Set-Location $map
$env:NTFY_TOPIC = (Get-Content "$env:USERPROFILE\geheim\ntfy-topic.txt" -Raw).Trim()
# Meldingen via Home Assistant (22-12-2026: KPN Veilig browsen blokkeert ntfy.sh thuis). Adres + token uit Projects\home-assistant\.env.
$haEnv = "$env:USERPROFILE\Projects\home-assistant\.env"
if (Test-Path $haEnv) {
  foreach ($r in Get-Content $haEnv) { if ($r -match '^(HA_URL|HA_TOKEN)=(.+)$') { Set-Item "env:$($Matches[1])" $Matches[2].Trim() } }
}
# Voorraadcontrole NL/EN/DE (11-12-2026): WP-applicatiewachtwoord uit Windows Referentiebeheer (alleen als het er is).
try {
  Add-Type -TypeDefinition (Get-Content "$env:USERPROFILE\.claude\scripts\WinCred.cs" -Raw) -ErrorAction Stop
  $wp = [WinCred]::Read('beerdome.nl-wp-app-password')
  if ($wp) { $env:WP_AUTH = $wp[0] + ':' + $wp[1] }
} catch { }
$log = Join-Path $map 'state\log.txt'
New-Item -ItemType Directory -Force (Join-Path $map 'state') | Out-Null
$args2 = @('check.mjs', '--rol', 'hoofd')
if ($Weekbericht) { $args2 += '--weekbericht' }
$uit = & node @args2 2>&1 | Out-String
Add-Content $log ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'), $uit.Trim()) -Encoding utf8
# log klein houden
$regels = Get-Content $log -Encoding utf8
if ($regels.Count -gt 3000) { $regels | Select-Object -Last 2000 | Set-Content $log -Encoding utf8 }
