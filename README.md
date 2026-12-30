# WAiNK — iOS

Application SwiftUI iOS 17+ : scan OCR de plaque par caméra, fiche véhicule, estimation indicative et historique local.

## Ouvrir et lancer
1. Ouvre `WAiNK.xcodeproj` dans Xcode (Mac).
2. Dans **Signing & Capabilities**, sélectionne ton équipe Apple et vérifie l'identifiant `fr.waink.app`.
3. Lance sur un iPhone réel : l'accès caméra est nécessaire pour tester l'OCR.

## Ce qui fonctionne
- Caméra + reconnaissance de texte embarquée (Vision), sans envoi de l'image à un serveur.
- Confirmation/saisie de marque, modèle, année, plaque et kilométrage.
- Historique sauvegardé localement sur l'appareil.
- Estimations de revente et de frais d'immatriculation de démonstration.

## Limites à connaître
Le scan OCR lit du texte sur une plaque ; il ne décode pas à lui seul la marque, le modèle ou l'année. En France, l'accès aux données du SIV et aux informations détaillées d'un véhicule nécessite un accès/fournisseur autorisé et conforme. Les montants actuels sont des estimations de démonstration, **pas** des prix officiels. Remplace la formule dans `VehicleEditorView.swift` et branche un fournisseur autorisé avant toute commercialisation.

## Générer une IPA avec GitHub Actions
Le workflow `.github/workflows/ios-build.yml` compile le projet. Sans certificats, il publie un build `.app` non signé (utile pour le développement, non installable directement). Pour obtenir une IPA installable, configure dans les secrets du dépôt :
- `IOS_P12_BASE64` : certificat Apple Distribution au format P12 encodé en base64
- `IOS_P12_PASSWORD` : mot de passe du P12
- `IOS_PROVISION_PROFILE_BASE64` : profil de provisioning Ad Hoc ou Development encodé en base64
- `IOS_TEAM_ID` : Team ID Apple

Le profil doit correspondre à `fr.waink.app` et inclure les appareils visés (pour Ad Hoc). Déclenche ensuite **Actions → Build WAiNK iOS → Run workflow**. L'IPA signée est publiée comme artefact GitHub Actions. Une IPA doit être signée correctement pour être installée ; le workflow ne contourne pas les mécanismes de signature Apple.

## Structure
- `WAiNK/` : sources SwiftUI, modèles et assets
- `WAiNK.xcodeproj/` : projet Xcode
- `.github/workflows/` : automatisation de build
