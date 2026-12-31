# Héberger Legends of Eternia (multijoueur)

Le jeu = un serveur Node.js (aucune dépendance npm) qui sert aussi la page web. Il faut donc un hébergeur capable de faire tourner **Node ≥ 18 en continu avec WebSocket**. Un hébergement de pages statiques seul (type simple « pages web ») ne suffit pas.

## Variables d'environnement
| Variable | Rôle | Défaut |
|---|---|---|
| `PORT` | port d'écoute | 3000 |
| `DATA_DIR` | dossier des sauvegardes (comptes, personnages, amis, lune) | `./data` |
| `WORLD_SEED` | graine du monde (ne pas changer après le lancement) | 1337 |
| `MOON_TZ` | fuseau de la Lune rouge | Europe/Paris |
| `TRUST_PROXY` | mettre 1 derrière nginx (limites par adresse IP réelle) | absent |
| `ETERNIA_DEV` | commandes de triche : **ne jamais activer en ligne** | absent |

## Option A — VPS (le plus fiable)
1. Installez Node 22, copiez le dossier du jeu dans `/opt/eternia`.
2. Copiez `deploy/eternia.service` dans `/etc/systemd/system/`, puis `systemctl enable --now eternia`.
3. Mettez nginx devant (`deploy/nginx.conf`) et un certificat HTTPS (Let's Encrypt). Le client passe en `wss://` tout seul.

## Option B — Docker (non testé ici)
`docker build -t eternia .` puis `docker run -p 3000:3000 -v eternia-data:/data eternia`.

## Option C — Plateformes « Node » gratuites ou à bas prix
Lancez `node server/index.js`. **Attention** : beaucoup d'offres gratuites mettent le serveur en veille et **effacent le disque** à chaque redémarrage : vous perdriez les comptes. Exigez un disque persistant et pointez `DATA_DIR` dessus. Vérifiez les offres actuelles.

## Bon à savoir
- Sauvegardez `data/` (une copie quotidienne sur 7 jours est déjà faite dans `data/backups`). Ne l'écrasez jamais lors d'une mise à jour.
- Un seul processus : prévu pour quelques dizaines de joueurs, pas des milliers.
- Lien Discord : renseignez `communityUrl` dans `client/config.js`.
- Test local : `node server/index.js` puis http://localhost:3000

## Test rapide gratuit sur Render (comptes non conservés)
1. Créez un dépôt GitHub (privé) et envoyez-y le contenu du dossier du jeu (depuis un ordinateur : « Add file → Upload files », glissez les dossiers). Ne mettez pas `data/`.
2. Sur render.com : New → Blueprint (ou Web Service) → choisissez le dépôt. Le fichier `render.yaml` règle tout (Node, offre gratuite, `node server/index.js`).
3. Après le déploiement, Render donne une adresse `https://….onrender.com` : c'est le lien du jeu, utilisable sur téléphone.
Limites de l'offre gratuite : le serveur s'endort après ~15 min sans visite (le premier chargement prend alors environ une minute) et le disque est effacé à chaque redémarrage : comptes et personnages sont perdus. Pour garder les sauvegardes, il faut un disque persistant (offre payante) ou un VPS.
