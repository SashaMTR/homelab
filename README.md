# Labo perso — systèmes, réseaux et cybersécurité

Documentation de mon laboratoire personnel : un poste Linux principal, un serveur
auto-hébergé et un accès distant permanent. Objectif : apprendre en production,
comme en entreprise — mais sur mon matériel.

> Ce dépôt décrit l'architecture et les choix techniques. Aucune adresse IP,
> aucun nom de domaine et aucun secret n'y figure.

## Architecture

```mermaid
flowchart LR
  L["Poste principal\nArch / CachyOS"] -->|SSH, VNC| S["Serveur auto-hébergé"]
  P["Téléphone / tablette"] -->|VPN chiffré| S
  P -->|RustDesk| L
  S --> N["Nextcloud\n(sauvegardes)"]
  S --> T["Services systemd\n(timers, watchdogs)"]
  L --> G["GitHub Actions\n(packaging AUR)"]
```

## Poste principal

- Arch Linux / CachyOS, mises à jour complètes uniquement (`pacman -Syu`), jamais partielles.
- Snapshots avant mise à jour ; retour arrière testé.
- Packaging Arch : PKGBUILD maison, publication AUR, builds reproductibles.
- CI GitHub Actions : build, release et publication automatique des paquets.

## Serveur auto-hébergé

- Services exposés uniquement derrière un VPN (pas d'ouverture directe).
- Nextcloud pour les sauvegardes et le partage de fichiers.
- Démarrage au boot sans session interactive (linger systemd).
- Accès distant de secours via VNC, chiffré et restreint au VPN.

## Durcissement

- SSH par clés uniquement, root désactivé, utilisateurs et groupes minimaux.
- Pare-feu : deny par défaut, seuls les flux nécessaires.
- Audit régulier avec Lynis ; rapport conservé et écarts corrigés.
- Surveillance SMART des disques et alertes sur les erreurs.

## Automatisation

- Timers systemd pour les tâches récurrentes (sauvegardes, mises à jour, nettoyage).
- Watchdogs systemd pour redémarrer les services critiques.
- Scripts Bash versionnés, testés et documentés.
- Plugins et automatisations autour d'OpenCode (mémoire de session, rotation).

## Supervision et diagnostic

- Journaux systemd centralisés (`journalctl`), recherche par unité et priorité.
- Diagnostic réseau : DNS, routage, MTU, pertes, latence.
- Diagnostic Windows Server (WSUS) sur un lab séparé.

## Ce que j'en retire

- Concevoir une architecture qui survit à un redémarrage et à une coupure.
- Sécuriser un accès distant sans exposer de service en clair.
- Automatiser ce qui est répétitif et mesurer le gain réel.
- Documenter pour pouvoir dépanner six mois plus tard.

## Pistes

- Supervision centralisée (Prometheus + Grafana) et tableau de bord réseau.
- Sauvegardes chiffrées hors site avec restauration testée.
- Bastion SSH avec journalisation des sessions.
