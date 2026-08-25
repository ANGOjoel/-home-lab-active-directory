# Journal de dépannage — Jour 2

## Problème 1 : Erreur DNS 11001 lors de l'autorisation du serveur DHCP

**Symptôme** : `Add-DhcpServerInDC -DnsName "DC01.lab.local"` échouait systématiquement
avec l'erreur "Échec de la résolution du nom DNS, avec l'erreur : 11001", alors que le
service DNS tournait normalement.

**Démarche de diagnostic** (élimination des causes possibles une par une) :
1. Service DNS actif ? → `Get-Service DNS` → Running, donc pas la cause
2. Carte réseau interroge le bon serveur DNS ? → `Get-DnsClientServerAddress` a révélé
   qu'elle interrogeait `127.0.0.1` au lieu de `10.10.10.10` → corrigé avec
   `Set-DnsClientServerAddress`, mais le problème a persisté
3. Pare-feu bloque la requête ? → vérifié, rien d'anormal
4. La zone DNS `lab.local` existe-t-elle ? → oui, confirmée avec `Get-DnsServerZone`
5. Que contient réellement la zone ? → `Get-DnsServerResourceRecord -ZoneName "lab.local"`
   a révélé que la machine était enregistrée sous le nom `DCO1`, pas `DC01`

**Cause racine** : faute de frappe lors du renommage initial de la VM (lettre "O" au lieu
du chiffre "0"). Toutes les commandes utilisaient "DC01", un nom qui n'a jamais existé
dans le DNS réel.

**Résolution** : utilisation du nom réel (`DCO1.lab.local`) dans toutes les commandes
suivantes.

## Problème 2 : Gel complet de la VM contrôleur de domaine

**Symptôme** : après un enchaînement de commandes réseau, la VM a cessé de répondre
(souris figée, horloge arrêtée dans l'interface).

**Démarche** : tentative d'arrêt propre via ACPI Shutdown (équivalent bouton d'alimentation)
avant d'envisager un arrêt forcé (Reset), pour limiter le risque de corruption du disque.

**Résolution** : la VM s'est débloquée d'elle-même après quelques minutes, sans intervention
destructive nécessaire.

## Problème 3 : Erreur de syntaxe PowerShell

**Symptôme** : `Add-DhcpServer4Scope` renvoyait "terme non reconnu comme nom d'applet de
commande".

**Cause** : la cmdlet correcte est `Add-DhcpServerv4Scope` (le "v" de version 4 manquant).

**Résolution** : correction de la syntaxe, exécution réussie.

## Problème 4 : Premier test DHCP échoué sur CLIENT02

**Symptôme** : `ipconfig /renew` renvoyait "Impossible de contacter votre serveur DHCP"
lors du premier essai.

**Démarche** : vérification que le service DHCP tournait bien sur DCO1
(`Get-Service DHCPServer` → Running) et que le serveur était bien autorisé dans l'AD
(`Get-DhcpServerInDC` → confirmé).

**Cause probable** : la VM DCO1 n'avait probablement pas fini de stabiliser son réseau
après le gel (problème 2) au moment du premier essai — problème de timing, pas de
configuration.

**Résolution** : nouvel essai après quelques minutes → succès, CLIENT02 a reçu l'adresse
`10.10.10.100` avec DCO1 (`10.10.10.10`) comme serveur DHCP.
