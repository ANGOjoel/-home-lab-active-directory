# Création de comptes utilisateurs de test
# Home Lab Active Directory - Jour 3

1..10 | ForEach-Object {
    New-ADUser -Name "user$_" -SamAccountName "user$_" `
        -Path "OU=Users,DC=lab,DC=local" `
        -AccountPassword (ConvertTo-SecureString "Passw0rd!23" -AsPlainText -Force) `
        -Enabled $true
}

Write-Host "10 utilisateurs de test créés (user1 à user10)"

