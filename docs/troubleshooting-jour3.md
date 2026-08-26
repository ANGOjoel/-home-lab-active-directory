# Journal de dépannage — Jour 3

## Problème 1 : Erreur de syntaxe lors de la création des OUs

**Symptôme** : `New-ADOrganizationalUnit -Name "Users" -Path "DC=lab,DC=local"` échouait
avec "tentative d'ajout d'un objet avec un nom déjà utilisé".

**Cause** : un conteneur par défaut nommé `Users` existe déjà automatiquement dans tout
domaine Active Directory (créé lors de la promotion en contrôleur de domaine). Ce n'est
pas une OU, mais le nom entre en conflit.

**Résolution** : création d'une OU nommée `Employees` à la place, pour éviter le conflit.

## Problème 2 : Blocage de la console PowerShell (`>>`) lors du copier-coller de commandes multi-lignes

**Symptôme** : les commandes utilisant l'accent grave (`` ` ``) pour continuer sur
plusieurs lignes provoquaient un blocage de la console (`>>` en boucle), empêchant
l'exécution.

**Cause probable** : le copier-coller dans le terminal VirtualBox altère parfois les
caractères spéciaux (accents graves, guillemets), ce qui empêche PowerShell de reconnaître
correctement la fin de la commande.

**Résolution** : réécriture des commandes sur une seule ligne logique (sans accent grave),
tapées manuellement au clavier plutôt que collées, pour garantir l'intégrité des caractères.

## Problème 3 : Échec de jonction au domaine — nom de domaine mal orthographié

**Symptôme** : `Add-Computer -DomainName "lablocal" -Restart` échouait avec "le domaine
spécifié n'existe pas ou n'a pas pu être contacté".

**Cause** : faute de frappe — absence du point dans "lab.local", tapé "lablocal".

**Résolution** : correction de la syntaxe avec le point (`lab.local`).

## Problème 4 : Échec de jonction au domaine — identifiants incorrects

**Symptôme** : après correction du nom de domaine, nouvelle erreur : "le nom d'utilisateur
ou le mot de passe est incorrect".

**Démarche de diagnostic** : vérification préalable de la connectivité réseau avec `ping`
vers DCO1 (succès, 0% de perte) — donc le problème n'était pas réseau mais bien lié aux
identifiants fournis dans la fenêtre de connexion.

**Résolution** : nouvelle tentative en saisissant précisément `LAB\Administrateur` comme
nom d'utilisateur (format DOMAINE\utilisateur), avec le mot de passe exact du compte
administrateur du domaine.

## Problème 5 : GPO créée mais non appliquée sur le poste client

**Symptôme** : après création et configuration de la GPO `GPO-Password-Policy`, liée à
l'OU `Employees`, la commande `gpresult /r /scope:computer` sur le poste client
n'affichait que la `Default Domain Policy`, sans notre GPO personnalisée.

**Démarche de diagnostic** : vérification de l'emplacement réel de l'ordinateur dans
l'annuaire (`Get-ADComputer -Filter * | Select-Object Name, DistinguishedName`) — le poste
se trouvait dans le conteneur par défaut `Computers`, pas dans l'OU `Employees` à laquelle
la GPO était liée.

**Cause racine** : le renommage de la machine (prévu en `CLIENT02`) n'avait jamais été
appliqué au niveau Windows — le nom réel resté celui généré automatiquement à
l'installation (`DESKTOP-ADJR4JD`). Ce nom a donc été utilisé lors de la jonction au
domaine, et la machine a atterri dans le conteneur par défaut plutôt que dans une OU
personnalisée (comportement standard de Windows lors d'une jonction de domaine).

**Résolution** :
1. Création d'une nouvelle OU dédiée aux postes clients (`Workstations`)
2. Déplacement de l'objet ordinateur vers cette OU (`Move-ADObject`)
3. Liaison de la GPO existante à cette nouvelle OU
4. Vérification avec `gpupdate /force` puis `gpresult /r /scope:computer` : la GPO
   apparaît désormais bien dans la liste des objets appliqués

**Note** : la machine a conservé son nom réel `DESKTOP-ADJR4JD` (identifiée comme
`CLIENT02` uniquement au niveau du nom de la VM VirtualBox), par choix pragmatique pour
ne pas retarder l'avancement du lab — à documenter clairement dans le README.
