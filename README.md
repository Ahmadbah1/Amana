# Amana

Application SaaS de caisse / reçus de paiement pour commerçants
(MTN MoMo, Orange Money)

## Nouveautés (v1.1.0)

- **PWA installable** : manifeste + icônes 192/512 + service worker (cache-first pour
  les actifs, network-first pour le HTML — jamais de cache pour l'API Supabase).
- **Filtres avancés des reçus** : statut, mode de paiement, plage de dates (à côté des
  puces Tous/Aujourd'hui/Annulés) + bannière de limite des 150 reçus.
- **OCR en priorité texte** : la saisie du texte du SMS est en tête de liste ; la photo
  (Tesseract, sur l'appareil) est en secours avec une barre de progression visible ;
  la saisie manuelle reste toujours disponible.
- **Statistiques** (onglet 📊, lié à la permission `view_stats`) : ventes / reçus du
  jour et du mois, par mode de paiement, par statut, annulations.
- **Gérant** : peut créer des reçus comme un employé (même bouton +), sans droits
  supplémentaires ; badge « Gérant » dans l'en-tête.
- **Permissions mortes supprimées** : `edit_price`, `manage_stock` (sans logique) —
  retirées du frontend et de `set_permissions` (migration `drop_dead_permissions`).

## Nouveautés (v1.5.0)

- **Politique employé allégée** : le gérant crée/change le mot de passe d'un employé avec une politique allégée —
  **8 caractères minimum + minuscule + majuscule + chiffre**, sans dictionnaire de mots communs (l'employé est limité
  au niveau des actions par la matrice de droits). La politique **stricte** (12+/min/maj/chiffre/sans mot commun)
  s'applique au gérant (signup + changement self-service). Frontend et fonction staff serveur (v7).
- **Création de reçu — validation locale précis article par article** : avant l'envoi, chaque article est vérifié
  localement (étiquette vide → « Paiement », quantité ≥ 1, prix ≥ 1, plafonds alignés sur la RPC). En cas d'erreur :
  toast article par article (« Article 1 : prix requis (≥ 1) ») + ligne surlignée en rouge, aucun appel réseau.
  La RPC `create_receipt` reste la référence finale.
- **Analytique permanente** : l'onglet Analytique est calculé **une fois** puis conservé en local (localStorage,
  clé par utilisateur + boutique). Il n'est plus recalculé à chaque ouverture : il est invalidé et recalculé uniquement
  après une action (création/annulation de reçu, ajout/maj/suppression/ajustement de stock). **Suppression de la
  limite 1500 reçus** : le calcul porte sur l'historique complet (les tableaux des 30 derniers jours et des mois
  précédents utilisent désormais tous les reçus).

## Nouveautés (v1.4.1)

- **Mots de passe communs refusés** : la politique 12 caractères + min/maj/chiffre est complétée par un
  dictionnaire de ~155 mots de passe communs (casse et espaces ignorés) — signup gérant, création employé,
  changement employé, changement self-service — frontend et fonction staff serveur, une seule politique.
  Message d'erreur explicite : « choisissez un mot de passe moins commun ».
- **Journal du changement self-service** : RPC `log_auth_self_service` (SECURITY DEFINER, seuls les actions
  autorisées, caller doit être l'employé lui-même) insère dans `audit_log` une entrée `auth.password`
  (`self_service: true`) après chaque changement self-service (best effort : un échec d'audit n'annule jamais
  le changement). Le journal (Réglages → Activité) affiche « a changé son mot de passe » sans répéter le nom.

## Nouveautés (v1.4.0)

- **Politique mot de passe robuste** : 12 caractères minimum + minuscule + majuscule + chiffre
  (signup gérant, création employé, changement employé, changement self-service — frontend et fonction staff
  serveur côté une seule politique). Champ mot de passe masqué (`type=password`). Indicateur de force
  affiché pendant la saisie (faible / moyen / fort).
- **Mot de passe oublié ?** (signup gérant) : lien `resetPasswordForEmail`. Les comptes employés (email
  synthétique `xxx@staff.amana.app`) ne reçoivent pas d'email — le gérant reste le seul à les réinitialiser.
- **Changement de mot de passe self-service** (tous les comptes) : section « Sécurité » dans Réglages —
  mot de passe actuel (re-authentifié) puis nouveau + confirmation. Fonctionnement par email re-authentifié ;
  note : un changement self-service n'invalide pas nécessairement les autres sessions (la réinitialisation par
  le gérant via staff.password invalide les sessions).

## Nouveautés (v1.3.0)

- **Analytique / Dashboard (réservé au gérant)** : nouvel onglet 📈 Analytique,
  recalculé à chaque ouverture depuis les reçus, membres, produits et mouvements :
  CA du jour/mois, panier moyen, croissance vs mois précédent, taux d'annulation ;
  courbe du CA sur 30 jours (SVG inline), anneau de statuts de paiement, CA par
  mode de paiement, **couverture des droits** (par droit × employé actif), CA par
  employé, valeur du stock + valeur à risque + mouvements du mois par source ;
  graphique et KPIs reconstruits à chaque ouverture.
- **Compétences déclarées des employés** : nouvelle colonne `members.skills` (texte,
  virgule) + RPC gérant-only `update_member_skills` (journalisé dans `audit_log`) ;
  saisie dans Équipe → employé → « Compétences », affichée avec les compétences de
  l'équipe et leur fréquence sur l'onglet Analytique.

## Nouveautés (v1.2.0)

- **Stock / inventaire** (réservé au gérant) : table `products` + `stock_movements`,
  RLS gérant-only, RPC de création/ajustement/suppression ; synchronisation automatique
  avec les reçus (débit à la création, restauration à l'annulation) et journal des
  mouvements ; matching par nom normalisé.
- **UX Stock** : recherche en direct, export CSV (BOM + quoting anti-formule),
  bannière « Stock débité » sur la fiche reçu, toasts clairs (0 article reconnu vs
  ajustement effectué), reset du filtre à chaque changement de boutique.
- **Déploiement** : en-têtes de sécurité dans `vercel.json` (nosniff, frame DENY,
  Referrer-Policy, Permissions-Policy, no-cache pour le HTML) + script
  `check:served` (sha256 servi vs local) pour vérifier toute mise en production.
