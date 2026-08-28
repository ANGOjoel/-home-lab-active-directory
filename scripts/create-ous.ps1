# Création de la structure d'Unités d'Organisation (OUs)
# Home Lab Active Directory - Jour 3

New-ADOrganizationalUnit -Name "IT" -Path "DC=lab,DC=local"
New-ADOrganizationalUnit -Name "Users" -Path "DC=lab,DC=local"
New-ADOrganizationalUnit -Name "Servers" -Path "DC=lab,DC=local"

Write-Host "OUs créées avec succès : IT, Users, Servers"
