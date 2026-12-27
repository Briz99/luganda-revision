# Révision du luganda

Application Android (Flutter) pour apprendre les bases du luganda avant un séjour à Kampala : fiches, quiz et répétition espacée.

## Contenu non validé

Les textes sont écrits sans locuteur natif. Chaque fiche affiche « À valider avec un locuteur » tant que son entrée JSON ne contient pas `"validated": true`. Il n'y a pas d'audio.

## Organisation

| Dossier | Contenu |
| --- | --- |
| `lib/app/` | Application, onglets et providers Riverpod |
| `lib/features/` | Écrans : accueil, séance, entraînement libre, cours, progression, réglages |
| `lib/data/` | Contenu embarqué, stockage local, rappel quotidien, fichiers de sauvegarde |
| `lib/core/` | Logique pure : fiches, cours et recherche, séances, progression, répétition espacée (SM-2) |
| `assets/content/` | Fiches et quiz, un fichier JSON par leçon |
| `assets/course/` | Texte du cours, un fichier Markdown par leçon |
| `tool/render/` | Captures des écrans, écrites dans `build/visuals/` |

## Ajouter une leçon

1. Créer `assets/content/lecon_N.json` sur le modèle des autres. Ne jamais renommer un `id` : il porte l'historique de révision.
2. Créer `assets/course/lecon_N.md`.
3. Ajouter le titre dans `lib/core/content/lessons.dart`.

## Vérifications

```bash
dart format --set-exit-if-changed lib test tool
dart analyze --fatal-infos
flutter test
flutter test tool/render
```

## Installer l'appli

À chaque merge dans `main`, GitHub Actions compile l'APK et le publie dans les Releases. Ce lien donne toujours la dernière version : <https://github.com/Briz99/luganda-revision/releases/latest/download/app-release.apk>

Chaque PR garde aussi des captures des écrans : onglet Actions, dernier passage, artefact `captures`.

## Clé de signature

Tous les APK publiés sont signés avec la même clé, pour que chaque version s'installe par-dessus la précédente en gardant la progression. Elle vit dans trois secrets du dépôt : `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` et `ANDROID_KEY_ALIAS`.

Garde le fichier de clé et son mot de passe en lieu sûr, et ne les committe jamais. Sans ces secrets, les APK des PR sont signés avec une clé de test, et la publication échoue volontairement.
