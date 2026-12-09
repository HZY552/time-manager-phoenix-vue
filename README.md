# Time Manager — gestion du temps de travail (Elixir/Phoenix, Vue.js, Cordova)

Application de suivi du temps de travail, réalisée en équipe de quatre à Epitech (MSc Pro, T-POO-700, octobre 2024).

## Composants

| Dossier | Rôle | Technologies |
|---|---|---|
| `time_manager/` | API REST | Elixir, Phoenix, Ecto |
| `time_manager_front/` | Interface web | Vue.js, TypeScript |
| `time_manager_mobile/` | Application mobile | Apache Cordova |
| `docker-compose.yml` | Lancement de l'ensemble | Docker Compose |

## Fonctionnalités

- Gestion des utilisateurs (création, modification, suppression) avec rôles.
- Connexion et sessions (`/login`, `/check_user`).
- Pointage : enregistrement des arrivées et départs (`/clocks/:user_id`).
- Plages de travail (`/workingtimes`) : consultation, création, modification, suppression.
- Graphiques d'activité par utilisateur dans l'interface web.

## Ma contribution (Zeyu HOU)

30 des 85 commits :

- Front Vue.js : pages de gestion des utilisateurs, écran de connexion, graphiques, suppression d'utilisateur, branchement de l'authentification et du pointage.
- API : contrôleurs d'authentification et de session, rôles utilisateur.
- Conteneurisation avec Docker, application mobile Cordova.

## Lancer le projet

```bash
docker compose up --build
```
