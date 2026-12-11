# Laboratori 3 · Comprovació de les mesures de bastionatge de Windows.
$script:ok = 0; $script:ko = 0
function Comprova([string]$Descripcio, [scriptblock]$Prova) {
  $resultat = $false
  try { $resultat = [bool](& $Prova) } catch { $resultat = $false }
  if ($resultat) { Write-Output "[OK] $Descripcio"; $script:ok++ }
  else           { Write-Output "[KO] $Descripcio"; $script:ko++ }
}

Comprova "Tallafocs actiu i entrada bloquejada a tots els perfils" {
  @(Get-NetFirewallProfile | Where-Object { -not $_.Enabled -or $_.DefaultInboundAction -ne 'Block' }).Count -eq 0
}
Comprova "SMBv1 desactivat"               { -not (Get-SmbServerConfiguration).EnableSMB1Protocol }
Comprova "Signatura SMB obligatòria"      { (Get-SmbServerConfiguration).RequireSecuritySignature }
Comprova "Defender en temps real"         { (Get-MpComputerStatus).RealTimeProtectionEnabled }
Comprova "Bloqueig de compte als 5 intents" { [string](net accounts | Select-String "Lockout threshold|Umbral|Llindar") -match "\b5\b" }
Comprova "Auditoria de creació de processos" {
  (auditpol /get /subcategory:"{0CCE922B-69AE-11D9-BED3-505054503030}" /r | ConvertFrom-Csv).'Inclusion Setting' -match "Success and Failure|xito y error|xit i error"
}
Comprova "Línia d'ordres als esdeveniments 4688" {
  (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit").ProcessCreationIncludeCmdLine_Enabled -eq 1
}
Comprova "Registre de blocs de script de PowerShell" {
  (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging").EnableScriptBlockLogging -eq 1
}
Comprova "LLMNR desactivat" {
  (Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient").EnableMulticast -eq 0
}
Comprova "RDP amb NLA" {
  (Get-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp").UserAuthentication -eq 1
}

Write-Output ""
Write-Output "Resultat: $script:ok correctes, $script:ko incorrectes"
