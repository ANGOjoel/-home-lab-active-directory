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

- [x] Jour 1 : VMs DCO1 et CLIENT02 créées, réseau interne isolé configuré
- [x] Jour 2 : Promotion en contrôleur de domaine, DNS, DHCP
- [x] Jour 3 : Peuplement AD, jonction du client, première GPO
- [x] Jour 4 : Durcissement CIS Benchmark
- [x] Jour 5 : Cartographie BloodHound, documentation finale

---

## Jour 2 — Contrôleur de domaine, DNS, DHCP

### Réalisé
- Installation du rôle AD DS sur DCO1
- Promotion de DCO1 en contrôleur de domaine, création de la forêt `lab.local` (NetBIOS : `LAB`)
- DNS installé et fonctionnel (installé automatiquement avec AD DS)
- Installation du rôle DHCP sur DCO1
- Création du scope DHCP `Lab-Scope` (plage 10.10.10.100-200)
- Autorisation du serveur DHCP dans l'annuaire AD (`Add-DhcpServerInDC`)
- Test réussi : CLIENT02 reçoit automatiquement une adresse IP (10.10.10.100) via DHCP

### Problèmes rencontrés et résolus
Détail complet du diagnostic (coquille de nommage DCO1/DC01, gel VM, erreur de syntaxe
PowerShell) : [docs/troubleshooting-jour2.md](docs/troubleshooting-jour2.md)

---

## Jour 3 — Peupler l'annuaire, joindre le client, GPO

### Réalisé
- Création de 3 OUs : `IT`, `Employees`, `Servers` (+ `Workstations` ajoutée en cours de route)
- Création de 10 comptes utilisateurs de test (`user1` à `user10`) dans `Employees`
- Création de 2 groupes de sécurité (`G-IT-Amins`, `G-Users-Standard`) avec membres
- Jonction du poste client au domaine `lab.local`
  (nom réel Windows : `DESKTOP-ADJR4JD`, identifié comme CLIENT02 au niveau VirtualBox)
- Création et liaison d'une première GPO (`GPO-Password-Policy`) : longueur minimale
  du mot de passe fixée à 10 caractères
- Vérification de l'application effective de la GPO via `gpresult /r`

### Problèmes rencontrés et résolus
Détail complet : [docs/troubleshooting-jour3.md](docs/troubleshooting-jour3.md)

---

## Jour 4 — Durcissement CIS Benchmark

### Réalisé
8 contrôles CIS appliqués et vérifiés, majoritairement via GPO liées au domaine `lab.local` :
- Politique de mot de passe (longueur minimale 10 caractères)
- Politique de verrouillage de compte (5 tentatives / 15 min)
- Désactivation des ouvertures de session invité non sécurisées
- Désactivation de SMBv1 (PowerShell, `Disable-WindowsOptionalFeature`)
- Désactivation de LLMNR (`GPO-Disable-LLMNR`)
- Protection LSA activée (`RunAsPPL=1`, `GPO-LSA-Protection`)
- Audit avancé des ouvertures de session, réussite et échec (`GPO-Advanced-Audit`)
- Restriction du trafic NTLM sortant (`GPO-NTLM-Restriction`)

Application vérifiée sur CLIENT02 via `gpresult /r /scope:computer` : les 8 GPO
apparaissent dans "Objets Stratégie de groupe appliqués", aucune refusée.

Détail complet, méthode et preuves par contrôle : [hardening/cis-checklist.md](hardening/cis-checklist.md)

### Problèmes rencontrés et résolus
La politique de mot de passe et le verrouillage de compte, initialement liés
uniquement à l'OU `Employees`, ne s'appliquaient pas aux comptes de domaine —
ces deux stratégies ne fonctionnent que liées à la racine du domaine `lab.local`.
Correction : liaison de `GPO-Password-Policy` à `lab.local` en plus de l'OU.

---

## Jour 5 — Cartographie BloodHound et documentation finale

### Réalisé
- Déploiement de BloodHound CE via Docker (Postgres, Neo4j, interface web)
- Collecte des données AD via SharpHound (`-c All`) depuis CLIENT02
- Analyse du graphe : aucun chemin direct exploitable entre un utilisateur
  standard et Domain Admins, aucun compte kerberoastable existant
- Simulation d'une mauvaise configuration réaliste : création du compte
  `svc-backup` (SPN + membre direct du groupe Admins du domaine)
- Chemin d'attaque confirmé dans BloodHound : compte kerberoastable
  directement membre de Domain Admins → élévation de privilèges possible

Détail complet, graphe et remédiation : [bloodhound/attack-paths.md](bloodhound/attack-paths.md)

### Problèmes rencontrés et résolus
- Transfert de SharpHound.exe vers CLIENT02 bloqué par l'absence de
  connexion Internet sur le réseau interne isolé, puis par Windows
  Defender (SmartScreen + détection HackTool) : contournement via
  dossier partagé VirtualBox (après installation des Guest Additions)
  et exclusion temporaire de Defender
- Noms de groupes AD en français (ex. "Admins du domaine" au lieu de
  "Domain Admins") à prendre en compte dans les recherches BloodHound
