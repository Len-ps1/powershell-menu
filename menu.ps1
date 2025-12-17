write-Host @"
                  ____ 
    ______  _____/_   |
    \____ \/  ___/|   |
    |  |_> >___ \ |   |
 /\ |   __/____  >|___|
 \/ |__|       \/      

Hello from PowerShell in VS Code. What would you like to do?
1. Get a battery report
2. Get a disk usage report
3. Find a file by name
4. Create a file on the desktop
5. Log out of the session

"@

$choice = Read-Host "Entrez le numéro de votre choix (1-5)"

switch ($choice) {
    1 { #send an official battery report in \Downloads\
        $path = "$env:USERPROFILE\Downloads\battery-report.html"
        powercfg /batteryreport /output $path
        Start-Process $path
    }
    2 {
        $disk = Get-PSDrive C #disk usage report
        [PSCustomObject]@{
            "Disque"       = "C:"
            "Total (Go)"   = [math]::Round(($disk.Used + $disk.Free)/1GB,2)
            "Utilisé (Go)" = [math]::Round($disk.Used/1GB,2)
            "Libre (Go)"   = [math]::Round($disk.Free/1GB,2)
            "Utilisé (%)"  = [math]::Round(($disk.Used/($disk.Used + $disk.Free))*100,1)
        }| Out-File "$env:USERPROFILE\Desktop\rapport_disque.txt"
              Write-Host "Rapport sur la mémoire créé sur le bureau : rapport_disque.txt"
              #create a .txt whith these information
    }
    3 {
        Set-Location ~
        $filename = Read-Host "Entrez le nom du fichier à rechercher"
        $results = Get-ChildItem -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "*$filename*" }
        if ($results) {
            $results | Select-Object FullName, Length
        } else {
            Write-Host "Aucun fichier trouvé contenant '$filename'."
        } #find a files by name
    }
    4 {
        $filename = Read-Host "Entrez le nom du fichier à créer"
        $path = "$env:USERPROFILE\Desktop\$filename.txt" 
        New-Item -Path $path -ItemType File -Force | Out-Null
        Write-Host "Fichier créé sur le bureau : $path"
    }
    5 {
        Write-Host "Fermeture de la session..."
        shutdown /l #Warning : don't forget to save your files before logoff
    }
    Default {
        Write-Host "Choix invalide. Veuillez entrer un nombre de 1 à 5."
    }
}
#Some actions in this script may execute very quickly. For example, when 
#running a function, the result might appear and disappear so fast that you 
#can barely see it. Future improvements could include adding pauses or
#prompts so users can see the output before the script continues.
