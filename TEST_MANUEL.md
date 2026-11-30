# 🧪 TEST MANUEL — AMANA SAAS

> Ce document vous guide pas à pas pour tester Amana sur **PC, Android et iPhone**.
> Remplissez le fichier `RAPPORT_TEST.md` à la fin.

---

## 📋 Prérequis

- Accès à l'URL de production : `https://amana-ahmad.vercel.app/`
- Un téléphone Android (Chrome)
- Un iPhone (Safari)
- Un ordinateur (Chrome, Firefox ou Safari)
- Connexion internet stable

---

## 🖥️ PARTIE 1 — SUR ORDINATEUR (PC)

### 1.1 Accès et affichage

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Ouvrir `https://amana-ahmad.vercel.app/` sur Chrome/Firefox | Page de chargement (splash) puis écran de connexion | |
| 2 | Vérifier qu'aucun code JS brut n'apparaît à l'écran | Interface propre, pas de texte `function`, `const`, `async` visible | |
| 3 | Redimensionner la fenêtre (petite largeur) | Le menu des onglets reste accessible, pas de casse d'affichage | |

### 1.2 Création de compte gérant

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 4 | Cliquer sur "Créer un compte gérant" | Formulaire d'inscription s'affiche | |
| 5 | Saisir email, nom, mot de passe (12+ car, majuscule, chiffre) | Bouton "S'inscrire" devient actif | |
| 6 | Valider | Redirection vers l'application, boutique créée | |
| 7 | Vérifier le badge "Gérant" en haut à droite | Affiché | |

### 1.3 Création de 2 comptes employés

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 8 | Aller dans l'onglet "Équipe" | Liste des employés (vous seul) | |
| 9 | Cliquer sur "Ajouter un employé" | Formulaire s'affiche | |
| 10 | Créer employé 1 : nom, email, téléphone, mot de passe (4+ car), rôle "Caissier" | Compte créé, apparaît dans la liste | |
| 11 | Créer employé 2 : nom, email, téléphone, mot de passe (4+ car), rôle "Comptable" | Compte créé, apparaît dans la liste | |
| 12 | Vérifier que les 2 employés apparaissent avec leur rôle | Liste à 3 personnes (vous + 2 employés) | |

### 1.4 Création de 2 reçus

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 13 | Cliquer sur le bouton "+" (FAB) en bas à droite | Popup "Simple (rapide)" / "Avancé (SMS/photo)" | |
| 14 | Choisir "Simple (rapide)" | Formulaire de reçu s'affiche | |
| 15 | Saisir client, article, montant, mode de paiement (Espèces / MTN MoMo / Orange Money) | Reçu créé, apparaît dans la liste | |
| 16 | Répéter pour un 2ème reçu avec un autre mode de paiement | 2 reçus dans l'historique | |
| 17 | Vérifier l'onglet "Caisse" | Total des encaissements affiché | |

### 1.5 Toutes les fonctionnalités (PC)

| Fonctionnalité | Action | Résultat attendu | ✅ / ❌ |
|----------------|--------|------------------|---------|
| Dettes | Onglet "Dettes" | Dettes clients affichées | |
| Dépenses | Onglet "Dépenses" | Formulaire de dépense | |
| Clients | Onglet "Clients" | Liste avec bouton 📱 WhatsApp | |
| Comptabilité | Onglet "Comptabilité" | Grand livre affiché | |
| TVA | Bouton "Déclaration TVA" | Calcul TVA 19,25 % | |
| Stock | Onglet "Stock" | Liste des articles | |
| Stats | Onglet "Stats" | Graphiques affichés | |
| Réglages | Onglet "Réglages" | Configuration boutique | |

---

## 📱 PARTIE 2 — SUR ANDROID (Chrome)

### 2.1 Installation PWA

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Ouvrir `https://amana-ahmad.vercel.app/` sur Chrome Android | Site s'affiche | |
| 2 | Menu Chrome (3 points) → "Ajouter à l'écran d'accueil" | Icône Amana sur l'écran d'accueil | |
| 3 | Ouvrir depuis l'écran d'accueil | App se lance sans barre d'adresse (standalone) | |

### 2.2 Test hors-ligne

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 4 | Activer le mode avion (couper internet) | L'app se lance quand même (cached) | |
| 5 | Désactiver le mode avion | Synchronisation reprend | |

### 2.3 Utilisation mobile

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 6 | Se connecter avec le compte gérant créé sur PC | Connexion réussie | |
| 7 | Créer un reçu via le FAB | Reçu créé | |
| 8 | Aller dans "Clients", cliquer sur 📱 à côté d'un client | WhatsApp s'ouvre avec le numéro et le message | |
| 9 | Vérifier le menu des onglets en bas | Tous les onglets visibles, scroll horizontal si nécessaire | |
| 10 | Vérifier qu'aucun texte de code ne s'affiche | Interface propre | |

---

## 🍎 PARTIE 3 — SUR IPHONE (Safari)

### 3.1 Installation PWA

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Ouvrir `https://amana-ahmad.vercel.app/` sur Safari | Site s'affiche | |
| 2 | Bouton de partage (carré avec flèche) → "Sur l'écran d'accueil" | Icône Amana sur l'écran d'accueil | |
| 3 | Ouvrir depuis l'écran d'accueil | App se lance | |

### 3.2 Utilisation mobile

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 4 | Se connecter avec le compte gérant | Connexion réussie | |
| 5 | Créer un employé (test depuis mobile) | Formulaire fonctionne | |
| 6 | Créer un reçu | Reçu créé | |
| 7 | Vérifier le menu des onglets | Tous visibles, pas de chevauchement | |
| 8 | Vérifier qu'aucun code JS ne s'affiche | Interface propre | |

---

## 📊 PARTIE 4 — COMPTES CRÉÉS (à remplir)

| Compte | Email | Mot de passe | Rôle | Créé le | ✅ / ❌ |
|--------|-------|--------------|------|---------|---------|
| Gérant | | | Gérant | | |
| Employé 1 | | | | | |
| Employé 2 | | | | | |

### Reçus créés

| Reçu | Client | Montant | Mode paiement | Date | ✅ / ❌ |
|------|--------|---------|---------------|------|---------|
| 1 | | | | | |
| 2 | | | | | |

---

## 🐛 BUGS TROUVÉS

| # | Appareil | Description | Gravité | Capture |
|---|----------|-------------|---------|---------|
| 1 | | | | |
| 2 | | | | |
| 3 | | | | |

---

## ✅ VALIDATION FINALE

- [ ] PC : Connexion gérant OK
- [ ] PC : Création 2 employés OK
- [ ] PC : Création 2 reçus OK
- [ ] Android : Installation PWA OK
- [ ] Android : WhatsApp client OK
- [ ] iPhone : Installation PWA OK
- [ ] Tous : Aucun code visible à l'écran
- [ ] Tous : Menu onglets adapté mobile

**Testeur :** ____________________  
**Date :** ____________________  
**Version testée :** ____________________
