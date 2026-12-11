# Laboratori 3 · Bastionatge bàsic de Windows Server 2025 / Windows 11.
# Les subcategories d'auditoria es posen pel GUID perquè el nom canvia segons l'idioma de Windows.
$ErrorActionPreference = "Stop"

Write-Output "== 1. Tallafocs: activat a tots els perfils, entrada bloquejada per defecte =="
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True `
  -DefaultInboundAction Block -DefaultOutboundAction Allow -LogBlocked True
# Vagrant es connecta per WinRM (5985): ens assegurem que la regla continua activa.
Get-NetFirewallRule -Name "WINRM-HTTP-In-TCP*" -ErrorAction SilentlyContinue | Enable-NetFirewallRule

Write-Output "== 2. SMB: sense SMBv1 i amb signatura obligatòria =="
Set-SmbServerConfiguration -EnableSMB1Protocol $false -RequireSecuritySignature $true -Force
if (Get-Command Set-SmbClientConfiguration -ErrorAction SilentlyContinue) {
  Set-SmbClientConfiguration -RequireSecuritySignature $true -Force
}

Write-Output "== 3. Microsoft Defender =="
Set-MpPreference -DisableRealtimeMonitoring $false -PUAProtection Enabled -MAPSReporting Advanced
try { Update-MpSignature -ErrorAction Stop } catch { Write-Output "No s'han pogut actualitzar les signatures (sense Internet?)" }

Write-Output "== 4. Política de bloqueig de comptes =="
net accounts /lockoutthreshold:5 /lockoutduration:15 /lockoutwindow:15 | Out-Null

Write-Output "== 5. Auditoria (auditpol per GUID) =="
$subcategories = @{
  "{0CCE9215-69AE-11D9-BED3-505054503030}" = "Inici de sessió"
  "{0CCE9217-69AE-11D9-BED3-505054503030}" = "Bloqueig de compte"
  "{0CCE923F-69AE-11D9-BED3-505054503030}" = "Validació de credencials"
  "{0CCE9235-69AE-11D9-BED3-505054503030}" = "Gestió de comptes d'usuari"
  "{0CCE9237-69AE-11D9-BED3-505054503030}" = "Gestió de grups de seguretat"
  "{0CCE922B-69AE-11D9-BED3-505054503030}" = "Creació de processos"
}
foreach ($guid in $subcategories.Keys) {
  auditpol /set /subcategory:"$guid" /success:enable /failure:enable | Out-Null
  Write-Output ("  {0}: èxit i error" -f $subcategories[$guid])
}
# Desa la línia d'ordres als esdeveniments 4688 (creació de processos).
$audit = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit"
New-Item -Path $audit -Force | Out-Null
Set-ItemProperty -Path $audit -Name ProcessCreationIncludeCmdLine_Enabled -Value 1 -Type DWord
# Registre de seguretat més gran (200 MB).
wevtutil sl Security /ms:209715200

Write-Output "== 6. Registre de blocs de script de PowerShell =="
$ps = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging"
New-Item -Path $ps -Force | Out-Null
Set-ItemProperty -Path $ps -Name EnableScriptBlockLogging -Value 1 -Type DWord

Write-Output "== 7. Desactivar LLMNR (enverinament de noms) =="
$dns = "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient"
New-Item -Path $dns -Force | Out-Null
Set-ItemProperty -Path $dns -Name EnableMulticast -Value 0 -Type DWord

Write-Output "== 8. Escriptori remot: només amb autenticació a nivell de xarxa (NLA) =="
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" `
  -Name UserAuthentication -Value 1 -Type DWord

Write-Output "Bastionatge aplicat. Ara: vagrant provision --provision-with comprova"
