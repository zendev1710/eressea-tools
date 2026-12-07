# Eressea Tools

Outils C++ historiques pour manipuler les rapports de tours Eressea, vérifier des ordres et afficher des informations sur les régions. La solution Visual Studio comprend onze projets (bibliothèques et exécutables).

## Outils

| Projet / exécutable | Rôle                                                                                                                                                                                                                                                      |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `CheckOrders`       | Vérifie la syntaxe des ordres Eressea et leur cohérence avec les données du rapport de tour.                                                                                                                                                              |
| `CREval`            | Exécute les mêmes contrôles et la même séquence d’ordres que `CheckOrders`, applique les ordres validés puis écrit le rapport du tour suivant (numéro de tour incrémenté). Sans fichier d’ordres, utilise les ordres confirmés du rapport d’entrée.       |
| `CRDiff`            | Compare des caractéristiques et ressources de régions entre deux rapports `.cr`, affiche les écarts et peut recopier les valeurs de référence dans le rapport traité.                                                                                     |
| `CRFaction`         | Modifie des factions d’un rapport : anonymisation et suppression facultative des factions sans unité.                                                                                                                                                     |
| `CRFind`            | Parcourt les lignes de voyage du rapport pour signaler les unités ou navires mentionnés comme voyageurs invisibles, mais absents du rapport.                                                                                                              |
| `CRID`              | Convertit les identifiants Eressea fournis en argument de base 36 vers leur représentation décimale.                                                                                                                                                      |
| `CRSaveOrders`      | Extrait les ordres confirmés d’un rapport `.cr` et les écrit dans des fichiers texte, pour les factions configurées ou spécifiées. Peut produire un fichier par faction et limiter l’extraction aux régions sélectionnées. `-h` ou `-?` affiche son aide. |
| `CRSave` (`CRSel`)  | Filtre un rapport `.cr` sur une sélection de régions (coordonnées ou fichier `.sel`), peut déplacer l’origine des coordonnées et supprimer des batailles.                                                                                                 |
| `EresseaStats`      | Application MFC qui présente les régions d’un rapport dans un tableau, avec filtres, tri et affichage facultatif des différences.                                                                                                                         |
| `CRHelpers`         | Bibliothèque commune de lecture, modification et écriture des rapports Eressea, utilisée par les outils.                                                                                                                                                  |
| `CRTools`           | Bibliothèque de parsing et de structures de données des rapports, partagée par les autres projets.                                                                                                                                                        |

Le dossier `RegionStats` contient une ancienne source MFC, mais ce projet n’est pas inclus dans `Eressea.slnx`.

## Prérequis

- Windows et Visual Studio avec la charge de travail **Développement Desktop en C++**.
- Les outils de compilation MSVC **v145**, le SDK Windows et les composants MFC nécessaires aux projets.
- Les projets ciblent **Win32 (x86)** et proposent les configurations **Debug** et **Release**.

## Compilation

Ouvrir `Eressea.slnx` dans Visual Studio, choisir la configuration et la plateforme `Win32`, puis lancer **Générer la solution**. Depuis un terminal développeur Visual Studio, par exemple :

```powershell
msbuild .\Eressea.slnx /m /t:Build /p:Configuration=Debug /p:Platform=Win32
```

Remplacer `Debug` par `Release` pour compiler la configuration optimisée.

## Données d’exécution

Les outils qui analysent ou modifient un rapport nécessitent un rapport de tour `.cr` et, selon l’outil, le fichier de hiérarchie `.crh` (souvent nommé `eressea.crh`).  
Ces données de jeu ne sont pas fournies dans le dépôt. `CRSaveOrders` peut aussi utiliser la configuration `magellan.ini` pour trouver les factions et mots de passe autorisés.

Les rapports `.cr`, les fichiers d’ordres générés et les données locales de Visual Studio sont exclus du suivi Git.  
Ne publiez pas de rapports ou de mots de passe de jeu.

Les scripts par défaut sont maintenant dans `Scripts/` :

- Les fichiers locaux privés `ngm.cr`, `eressea.crh`, `world14.sel` et, si nécessaire, `magellan.ini` doivent être fournis localement ; ils ne sont pas inclus dans le dépôt.
- Les rapports `.cr`, leurs sauvegardes, les fichiers `.crh`, `.sel`, `.ini` et le rapport généré `Next/result.txt` sont ignorés par Git.
- `ECHECKPATH` doit pointer vers le répertoire externe contenant les données de langue de CheckOrders, avec son sous-répertoire de locale.
- Compilez la solution en configuration **Release / Win32** avant de lancer les scripts.

Les scripts migrés sont :

- `Orders_next.bat` et `Orders_next_detailed.bat` : contrôlent les ordres intégrés dans `ngm.cr` avec CheckOrders et enregistrent un CR projeté (numéro de tour incrémenté) dans `Next2/ngm.cr`, ainsi qu’un rapport dans `Next/result.txt`. Les deux scripts partagent ces sorties ; exécutez-les séparément. Il s’agit d’un contrôle avec projection partielle, pas d’une résolution complète et officielle du tour par le moteur Eressea.
- `sel_world14_on_next.bat` : filtre le `ngm.cr` local selon `world14.sel`, recentre sur `kerubin` et écrit le résultat dans `Next/ngm_world14.cr` sans modifier le fichier d’entrée.

Seuls les scripts batch ont été migrés depuis le dossier de travail d’origine.  
Aucun rapport, fichier Magellan ni mot de passe n’a été ajouté au dépôt.

## Évaluation d’ordres avec CREval

`CREval` reprend le moteur de `CheckOrders` : il lit le rapport, vérifie et applique les ordres dans la même séquence, puis enregistre le rapport résultant avec le numéro de tour suivant. Les options sont celles de `CheckOrders` ; le mode évaluation force l’écriture du CR de sortie.

```powershell
.\CREval\Release\CREval.exe `
  -f .\ngm.cr `
  -H .\eressea.crh `
  -P $env:ECHECKPATH `
  -l -C -w6
```

- `-f` : rapport `.cr` d’entrée.
- `-H` : fichier de hiérarchie `.crh`.
- `-P` : répertoire des données de langue de CheckOrders (ou variable `ECHECKPATH`).
- `-R` : rapport `.cr` de sortie (facultatif).
- `-O` : rapport de contrôle texte (facultatif).
- Les arguments positionnels après les options sont des fichiers d’ordres. S’ils sont omis, `CREval` utilise les ordres confirmés intégrés au rapport d’entrée.

### Sorties par défaut

Si `-R` n’est pas fourni, le CR projeté est écrit dans :

```text
output\<nom-du-fichier-d-entrée>-evaluated.cr
```

Si `-O` n’est pas fourni, le rapport de contrôle est écrit dans :

```text
output\<nom-du-fichier-d-entrée>-evaluated-orders-result.txt
```

Le dossier `output` est créé automatiquement dans le répertoire courant au moment du lancement (erreur si sa création est impossible). Si `-R` ou `-O` est fourni sans dossier, le fichier est placé dans `output\` ; si un dossier est fourni, il est utilisé tel quel.

## Licence

Le dépôt ne définit pas de licence globale.  
Des avis de licence distincts figurent dans certains fichiers; vérifiez-les avant toute réutilisation ou redistribution.
