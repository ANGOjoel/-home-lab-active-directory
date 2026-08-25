# Schéma réseau — Home Lab Active Directory

## Vue d'ensemble

Réseau interne VirtualBox isolé (aucune sortie Internet, aucun accès depuis le réseau physique de l'hôte).

- **Nom du réseau interne VirtualBox** : `lab-ad-net`
- **Plage IP** : `10.10.10.0/24`
- **Masque de sous-réseau** : `255.255.255.0`
- **Passerelle** : aucune (réseau isolé, pas de sortie Internet)

## Machines

| Nom      | Rôle                                   | IP            | OS                                    | Specs                        |
|----------|-----------------------------------------|---------------|----------------------------------------|-------------------------------|
| DC01     | Contrôleur de domaine, DNS, DHCP (à partir du Jour 2) | 10.10.10.10 (statique) | Windows Server 2022 Standard (Desktop Experience) | 2 vCPU, 4 Go RAM, 60 Go disque |
| CLIENT01 | Poste client de test, rejoindra le domaine `lab.local` au Jour 3 | Attribuée par DHCP (plage 10.10.10.100–200, à partir du Jour 2) | Windows 11 Pro | 2 vCPU, 4 Go RAM, 60 Go disque |

## Domaine

- **Nom de domaine** : `lab.local`
- **Nom NetBIOS** : `LAB`

## Schéma (texte)      lab-ad-net (10.10.10.0/24)
                Réseau interne VirtualBox — isolé, sans accès Internet
    ┌──────────────────────────┬──────────────────────────┐
    │                          │

┌────┴─────┐ ┌─────┴────┐
│ DC01 │ │ CLIENT01 │
│10.10.10.10│ │ DHCP │
│ AD DS │◄─────────────┤ (Jour 3:│
│ DNS/DHCP │ join domain │ join) │
└───────────┘ └──────────┘
## Justification des choix

- **Réseau interne (et non NAT ou Bridge)** : un contrôleur de domaine expose des services sensibles (LDAP, Kerberos, DNS). Un réseau interne VirtualBox garantit qu'aucun trafic ne sort vers Internet ni vers le réseau physique de l'hôte, tout en permettant à DC01 et CLIENT01 de communiquer directement entre eux.
- **IP statique sur DC01** : indispensable pour un contrôleur de domaine — DNS et l'annuaire AD dépendent d'une adresse stable.
- **CLIENT01 en DHCP** : permet de valider concrètement, dès le Jour 2, que le futur rôle DHCP installé sur DC01 fonctionne correctement.
