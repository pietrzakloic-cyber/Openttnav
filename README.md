# Openttnav : OpenTTD dans le navigateur

Ce dépôt fabrique une version web d'[OpenTTD](https://www.openttd.org/), le jeu libre inspiré de Transport Tycoon Deluxe.
On ne réécrit pas le jeu : on prend **le vrai code source d'OpenTTD** et on le compile en **WebAssembly** avec [Emscripten](https://emscripten.org/), pour qu'il tourne dans n'importe quel navigateur moderne, sans rien installer.

## Ce qu'il y a dedans

| Élément | Source | Licence |
| --- | --- | --- |
| Moteur du jeu | [OpenTTD 15.3](https://github.com/OpenTTD/OpenTTD/tree/15.3), téléchargé à la compilation | GPL v2 |
| Graphismes | OpenGFX 7.1 | GPL v2 |
| Sons | OpenSFX 1.0.3 | CC BY-SA 3.0 |
| Musique | OpenMSX 0.4.2 (incluse, mais pas encore jouée : le navigateur n'a pas de lecteur MIDI) | GPL v2 |

Aucun fichier du jeu original Transport Tycoon n'est utilisé ni distribué.

Les parties sauvegardées sont gardées dans le navigateur (IndexedDB) : elles survivent à la fermeture de l'onglet, mais disparaissent si on efface les données du site.

## Essayer le jeu

**En ligne (GitHub Pages).** Une fois activé, le jeu est publié automatiquement à chaque modification de la branche `main` :
`https://pietrzakloic-cyber.github.io/Openttnav/`

Pour l'activer, une seule fois : dans GitHub, **Settings → Pages → Build and deployment → Source**, choisir **GitHub Actions**.

**Sans GitHub Pages.** Chaque compilation (onglet **Actions** du dépôt) produit un fichier `openttd-web` à télécharger. Décompressez-le puis, dans ce dossier :

```sh
python3 -m http.server
```

et ouvrez http://localhost:8000 . (Ouvrir le fichier `index.html` directement par double-clic ne marche pas : les navigateurs exigent un petit serveur web.)

## Compiler soi-même

Il faut Linux (ou WSL), `git`, `cmake`, un compilateur C++20 et le [SDK Emscripten](https://emscripten.org/docs/getting_started/downloads.html) version 3.1.57.

```sh
scripts/build.sh
python3 -m http.server -d dist
```

Le script :
1. télécharge OpenTTD à la version fixée (`OPENTTD_VERSION`, 15.3 par défaut) ;
2. remplace `os/emscripten/pre.js` par [`web/pre.js`](web/pre.js) (le son est activé et le jeu démarre en français), et ajoute le fichier de langue française ;
3. télécharge OpenGFX, OpenSFX et OpenMSX ([`scripts/fetch-assets.sh`](scripts/fetch-assets.sh)) ;
4. compile les outils natifs, puis le jeu en WebAssembly ;
5. assemble le site dans `dist/` avec la page d'accueil [`web/index.html`](web/index.html).

## Feuille de route

1. **Prototype jouable** (cette étape) : le vrai OpenTTD compilé pour le web, graphismes et sons libres, sauvegardes dans le navigateur, publication automatique.
2. **Confort** : page d'accueil soignée, écran de chargement, réglages par défaut adaptés au web (taille de l'interface).
3. **Musique** : jouer les fichiers MIDI d'OpenMSX via un synthétiseur JavaScript.
4. **Sauvegardes** : export et import de fichiers de sauvegarde depuis l'ordinateur.
5. **Multijoueur** : un serveur OpenTTD avec un relais WebSocket, pour jouer à plusieurs depuis le navigateur.
6. **Tactile** : rendre le jeu utilisable sur tablette.

## Licence

OpenTTD et ce dépôt sont distribués sous la [GNU GPL v2](LICENSE.md). Si vous publiez une version modifiée du jeu, vous devez aussi publier son code source : c'est ce que fait ce dépôt, et la page du jeu renvoie vers lui.

Ce projet n'est pas affilié à l'équipe OpenTTD.
