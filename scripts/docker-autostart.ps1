# Lance Docker Desktop a l'ouverture de session, avec 5 essais
$log='C:\jellyfin\docker-autostart.log'
"$(Get-Date) debut" | Set-Content $log
for($i=1;$i -le 5;$i++){
  if(Get-Process com.docker.backend -EA SilentlyContinue){ "$(Get-Date) Docker tourne" | Add-Content $log; exit 0 }
  "$(Get-Date) essai $i" | Add-Content $log
  Start-Process cmd.exe -ArgumentList '/c C:\jellyfin\dockerstart.cmd' -WindowStyle Hidden
  Start-Sleep 45
}
if(Get-Process com.docker.backend -EA SilentlyContinue){ "$(Get-Date) Docker tourne" | Add-Content $log; exit 0 }
"$(Get-Date) ECHEC" | Add-Content $log; exit 1
