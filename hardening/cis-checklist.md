# Durcissement CIS Benchmark — Jour 4

| Contrôle | Référence CIS | Méthode | Preuve |
|---|---|---|---|
| Longueur min. mot de passe (10 car.) | Stratégies de compte > Mot de passe | GPO-Password-Policy (liée à lab.local) | ![preuve](../screenshots/password-policy-refus.png) |
| Verrouillage de compte (5 tentatives / 15 min) | Stratégies de compte > Verrouillage | GPO-Password-Policy (liée à lab.local) | Voir gpresult |
| Sessions invité non sécurisées désactivées | Modèles admin > Réseau > Lanman | GPO dédiée | Config confirmée |
| SMBv1 désactivé | Fonctionnalité SMB1Protocol | PowerShell (Disable-WindowsOptionalFeature) | ![preuve](../screenshots/smbv1-disabled.png) |
| LLMNR désactivé | Modèles admin > Réseau > Client DNS | GPO-Disable-LLMNR | Voir gpresult |
| Protection LSA (RunAsPPL) | Registre LSA | GPO-LSA-Protection | ![preuve](../screenshots/lsa-runasppl.png) |
| Audit avancé des connexions | Config. avancée stratégie d'audit | GPO-Advanced-Audit | Voir gpresult |
| Restriction NTLM | Stratégies locales > Options de sécurité | GPO-NTLM-Restriction | Voir gpresult |

Toutes les GPO confirmées appliquées via `gpresult /r /scope:computer` :
![gpresult](../screenshots/gpresult-gpo-appliquees.png)
