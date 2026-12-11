# Prepara una màquina Windows Server 2025 / Windows 11 instal·lada a mà per empaquetar-la com a box.
# S'executa DINS la màquina, en una consola de PowerShell com a administrador:
#   Set-ExecutionPolicy -Scope Process Bypass; .\prepara-box-windows.ps1
# Després, a l'amfitrió:
#   vagrant package --base "NomDeLaVM" --output windows-server-2025.box
# AVÍS: WinRM sense xifrar i la contrasenya "vagrant" són acceptables NOMÉS dins d'un laboratori aïllat.
$ErrorActionPreference = "Stop"

Write-Output "== 1. Usuari vagrant administrador =="
$pass = ConvertTo-SecureString "vagrant" -AsPlainText -Force
if (-not (Get-LocalUser -Name vagrant -ErrorAction SilentlyContinue)) {
  New-LocalUser -Name vagrant -Password $pass -PasswordNeverExpires -AccountNeverExpires | Out-Null
}
# Grup d'administradors pel SID (S-1-5-32-544): el nom canvia segons l'idioma.
$admins = (Get-LocalGroup -SID "S-1-5-32-544").Name
if (-not (Get-LocalGroupMember -Group $admins -Member vagrant -ErrorAction SilentlyContinue)) {
  Add-LocalGroupMember -Group $admins -Member vagrant
}

Write-Output "== 2. Xarxa privada (WinRM no funciona en perfil públic) =="
Get-NetConnectionProfile | Set-NetConnectionProfile -NetworkCategory Private

Write-Output "== 3. WinRM per a Vagrant =="
Enable-PSRemoting -Force -SkipNetworkProfileCheck
winrm set winrm/config/service/auth '@{Basic="true"}' | Out-Null
winrm set winrm/config/service '@{AllowUnencrypted="true"}' | Out-Null
winrm set winrm/config/winrs '@{MaxMemoryPerShellMB="2048"}' | Out-Null
Set-Service -Name WinRM -StartupType Automatic
# Els comptes locals administradors necessiten aquest valor per fer servir WinRM amb privilegis.
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" `
  -Name LocalAccountTokenFilterPolicy -Value 1 -Type DWord

Write-Output "== 4. Escriptori remot (útil per depurar; NLA activat) =="
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections -Value 0
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name UserAuthentication -Value 1
Enable-NetFirewallRule -Group "@FirewallAPI.dll,-28752"

Write-Output "== 5. Neteja =="
Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
Dism.exe /Online /Cleanup-Image /StartComponentCleanup /ResetBase | Out-Null

Write-Output "Llest. Instal·la les Guest Additions de VirtualBox si no ho has fet i apaga la màquina."
Write-Output "Per a més d'una màquina del mateix domini, generalitza abans amb Sysprep."
