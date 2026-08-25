# Home Lab Active Directory + Durcissement

Projet de home lab visant à construire, sécuriser et auditer une infrastructure
Active Directory complète (VMs, AD DS, DNS, DHCP, GPO, durcissement CIS Benchmark,
cartographie BloodHound).

## Objectif

Répondre aux attentes d'un poste d'Administrateur IT Windows (AD, DNS, DHCP, GPO,
durcissement) et aux enjeux réseau/sécurité infrastructure.

## Architecture

Voir [docs/network-diagram.md](docs/network-diagram.md) pour le détail du réseau,
des machines et des choix techniques.

## Structure du dépôt

- `docs/` — documentation, schéma réseau
- `scripts/` — scripts PowerShell (création OUs, utilisateurs, jonction domaine...)
- `hardening/` — checklist CIS Benchmark appliquée
- `bloodhound/` — chemins d'attaque identifiés et remédiations
- `screenshots/` — captures d'écran des étapes clés

## Avancement

- [x] Jour 1 : VMs DC01 et CLIENT01 créées, réseau interne isolé configuré
- [ ] Jour 2 : Promotion en contrôleur de domaine, DNS, DHCP
- [ ] Jour 3 : Peuplement AD, jonction du client, première GPO
- [ ] Jour 4 : Durcissement CIS Benchmark
- [ ] Jour 5 : Cartographie BloodHound, documentation finale
