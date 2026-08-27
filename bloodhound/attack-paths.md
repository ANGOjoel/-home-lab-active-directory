# Chemins d'attaque identifiés — BloodHound

## Chemin 1 : Compte de service kerberoastable membre direct de Domain Admins

**Compte concerné :** `svc-backup@lab.local`

**Description du chemin :**
Le compte `svc-backup` possède un Service Principal Name (SPN)
(`MSSQLSvc/backup01.lab.local:1433`), ce qui le rend vulnérable à une
attaque Kerberoasting : n'importe quel utilisateur authentifié du domaine
peut demander un ticket Kerberos pour ce compte et tenter de casser son
mot de passe hors ligne, sans déclencher d'alerte immédiate.

Or, ce même compte est **membre direct du groupe "Admins du domaine"**.
Un attaquant qui casserait ce mot de passe obtiendrait donc directement
les droits d'administrateur du domaine.

![chemin d'attaque](../screenshots/bloodhound-graph.png)

**Impact :** Élévation de privilèges directe (utilisateur standard → Domain Admin)
via un compte de service mal configuré. Scénario réaliste et fréquent en
entreprise (comptes de service oubliés dans des groupes trop privilégiés).

**Remédiation recommandée :**
1. Retirer immédiatement `svc-backup` du groupe "Admins du domaine".
2. Appliquer le principe du moindre privilège : créer un groupe dédié
   avec uniquement les droits nécessaires au service de sauvegarde.
3. Utiliser un mot de passe long et aléatoire (25+ caractères) pour les
   comptes de service, ou passer à un compte de service géré (gMSA).
4. Auditer régulièrement les comptes avec SPN via BloodHound ou
   PowerShell (`Get-ADUser -Filter {ServicePrincipalName -ne "$null"}`).

**Vérification post-remédiation :**
Après retrait du groupe, relancer une collecte SharpHound et confirmer
dans BloodHound qu'aucun chemin direct n'existe plus entre `svc-backup`
et `Admins du domaine`.
