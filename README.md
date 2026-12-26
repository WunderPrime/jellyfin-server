# Mon serveur Jellyfin

J'ai transformé une Surface Pro 8 en serveur personnel. C'est ce serveur qui m'a permis d'avoir ma propre plateforme de streaming, que j'ai appelée **BadFlix**, accessible depuis la télé, le téléphone ou l'ordinateur, à la maison comme à distance.

[Jellyfin](https://jellyfin.org) est un logiciel libre : il range une bibliothèque de films et de séries et la diffuse sur tous les appareils. Mon travail a porté sur ce qu'il y a autour : le serveur, le réseau, la sécurité des accès et la maintenance.

## Le serveur

| Élément | Choix |
|---|---|
| Machine | Surface Pro 8 sous Windows, allumée en permanence |
| Applications | Conteneurs Docker, gérés avec Docker Compose |
| Accès à distance | Tailscale, un réseau privé chiffré |
| HTTPS | Caddy, avec certificats automatiques |
| Administration | SSH depuis mon Mac |

Le même serveur héberge aussi Nextcloud, mon stockage de fichiers personnel.

## Comment ça marche

```mermaid
flowchart LR
    Maison["Appareils à la maison"] -->|Réseau local| Jellyfin
    Distance["Mes appareils et mes invités"] -->|Tailscale| Caddy["Caddy (HTTPS)"]
    subgraph Serveur["Surface Pro 8, Docker"]
        Caddy --> Jellyfin
        Caddy --> Accueil["Page d'accueil"]
        Jellyfin --> Medias[("Bibliothèque")]
    end
```

Le serveur n'est pas exposé sur Internet : aucun port n'est ouvert sur la box. Pour y accéder de l'extérieur, il faut être invité sur le réseau Tailscale et avoir un compte.

## Ce que j'ai mis en place

- **Connexion unique** : on entre dans Jellyfin avec son compte Tailscale, sans mot de passe de plus.
- **Page d'accueil et guide** pour que mes invités s'y retrouvent.
- **Mises à jour automatiques** chaque semaine : sauvegarde, mise à jour, contrôle, puis retour à l'ancienne version si quelque chose ne marche plus.
- **Relance automatique** de Docker à l'ouverture de session.

## Problèmes rencontrés

**Docker ne se lançait pas en SSH.** Docker Desktop a besoin d'une session Windows ouverte. Les commandes de démarrage passent donc par une tâche planifiée interactive.

**Les tâches restaient en attente sur batterie.** Par défaut, Windows refuse d'y lancer les tâches planifiées. Il faut l'autoriser explicitement.

**Jellyfin prenait les appareils de la maison pour des appareils distants.** Docker Desktop masque leur vraie adresse. Il a fallu déclarer les réseaux privés dans la configuration réseau de Jellyfin.

**Pas d'accélération graphique.** Le GPU n'est pas accessible depuis Docker Desktop, donc la conversion vidéo repose sur le processeur. Mieux vaut des fichiers que les appareils lisent directement.

## Essayer

Il faut Docker Desktop.

```bash
cp .env.example .env
```

Adapter les valeurs dans `.env`, créer les dossiers `films` et `series` dans `MEDIA_DIR`, puis :

```bash
docker compose up -d
```

Jellyfin répond ensuite sur `http://localhost:8096`. Le port 8096 ne doit pas être ouvert sur la box.

Le dépôt contient la base Jellyfin seule. Tailscale, Caddy et la connexion unique dépendent de mon installation et ne sont pas inclus.

| Fichier | Rôle |
|---|---|
| [`docker-compose.yml`](docker-compose.yml) | Lance Jellyfin |
| [`.env.example`](.env.example) | Réglages à adapter |
| [`scripts/docker-autostart.ps1`](scripts/docker-autostart.ps1) | Relance Docker à l'ouverture de session, avec 5 essais |
| [`scripts/dockerstart.cmd`](scripts/dockerstart.cmd) | Démarre Docker Desktop, appelé par le script précédent |

## Contenu et droits

Ce dépôt ne contient et ne fournit aucun film ni aucune série. Chacun est responsable des droits sur les fichiers de sa bibliothèque.

## Crédits

Le fichier Compose est adapté de [ultimate-jellyfin-stack](https://github.com/Wh1rr/ultimate-jellyfin-stack) (licence MIT).
