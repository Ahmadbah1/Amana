# 🔍 DIAGNOSTIC COMPLET — AMANA SAAS

> Ce document vous guide pas à pas pour trouver exactement ce qui bloque.
> Remplissez chaque section avec le résultat obtenu.

---

## 1. VÉRIFICATION DU DÉPLOIEMENT (Vercel)

| Question | Comment vérifier | Résultat |
|----------|-----------------|----------|
| 1.1 | Allez sur `https://nana-ahmad.vercel.app/` | Le site charge-t-il ? ☐ Oui ☐ Non |
| 1.2 | Ouvrez la console (F12 → onglet Console) | Des erreurs rouges apparaissent-elles ? ☐ Oui ☐ Non |
| 1.3 | Si oui, copiez le premier message d'erreur : | ___________________________ |

> Si vous voyez `create_receipt` ou `set_permissions` ou `function not found` → le problème est côté **Supabase** (voir section 2).  
> Si vous voyez `ReferenceError` ou `SyntaxError` → le problème est côté **frontend** (voir section 3).

---

## 2. VÉRIFICATION SUPABASE (côté base de données)

Allez sur [https://app.supabase.com](https://app.supabase.com), sélectionnez votre projet, puis allez dans l'**éditeur SQL**.

### 2.1 Tables existantes

Exécutez cette requête :

```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```

Tables attendues : `members`, `member_shops`, `receipts`, `receipt_items`, `shops`, `organizations`, `expenses`, `purchases`, `stock_movements`, `products`, `audit_log`, `webauthn_credentials`.

| Table | Existe ? | Résultat |
|-------|----------|----------|
| members | ☐ Oui ☐ Non | |
| member_shops | ☐ Oui ☐ Non | |
| receipts | ☐ Oui ☐ Non | |
| shops | ☐ Oui ☐ Non | |
| organizations | ☐ Oui ☐ Non | |

### 2.2 Fonctions RPC (très important)

Exécutez cette requête :

```sql
SELECT proname FROM pg_proc 
WHERE pronamespace = 'public'::regnamespace 
ORDER BY proname;
```

Fonctions critiques attendues :

| Fonction | Existe ? | Résultat |
|----------|----------|----------|
| create_receipt | ☐ Oui ☐ Non | |
| set_permissions | ☐ Oui ☐ Non | |
| update_member_skills | ☐ Oui ☐ Non | |
| adjust_stock | ☐ Oui ☐ Non | |
| create_product | ☐ Oui ☐ Non | |
| update_product | ☐ Oui ☐ Non | |
| delete_product | ☐ Oui ☐ Non | |
| cancel_receipt | ☐ Oui ☐ Non | |
| log_auth_self_service | ☐ Oui ☐ Non | |

> Si une fonction manque, exécutez `schema.sql` dans l'éditeur SQL de Supabase.

### 2.3 Table `members` — test direct

```sql
SELECT * FROM members LIMIT 5;
```

| Résultat | ☐ Données affichées ☐ Erreur : _________________ |

### 2.4 Table `member_shops` — test direct

```sql
SELECT * FROM member_shops LIMIT 5;
```

| Résultat | ☐ Données affichées ☐ Erreur : _________________ |

---

## 3. TEST DES FONCTIONNALITÉS (sur le site)

### 3.1 Connexion gérant

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Aller sur `https://nana-ahmad.vercel.app/` | Écran de connexion | |
| 2 | Créer un compte gérant (email, mdp 12+ car) | Redirection vers l'app | |
| 3 | Badge "Gérant" visible en haut | Affiché | |

### 3.2 Création employé

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Onglet Équipe → "+ Employé" | Formulaire s'affiche | |
| 2 | Nom, identifiant, mot de passe (4+ car), rôle "Caissier" | Compte créé | |
| 3 | L'employé apparaît dans la liste | Visible | |
| 4 | Se déconnecter, se connecter avec l'employé | Connexion réussie | |

### 3.3 Création reçu simple

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Bouton "+" → "Simple (rapide)" | Formulaire s'affiche | |
| 2 | Client, article, quantité, prix, mode paiement | Valeurs acceptées | |
| 3 | "Créer le reçu" | Reçu apparaît dans la liste | |

### 3.4 Création reçu avancé

| Étape | Action | Résultat attendu | ✅ / ❌ |
|-------|--------|------------------|---------|
| 1 | Bouton "+" → "Avancé (SMS/photo)" | Interface avancée | |
| 2 | Remplir les champs | Pas d'erreur "Article invalide" | |
| 3 | "Créer le reçu" | Reçu créé | |

---

## 4. RÉCAPITULATIF DU DIAGNOSTIC

| Domaine | Statut | Détail |
|---------|--------|--------|
| Frontend déployé | ☐ OK ☐ ERREUR | |
| Base de données (tables) | ☐ OK ☐ ERREUR | |
| Fonctions RPC | ☐ OK ☐ ERREUR | |
| Création gérant | ☐ OK ☐ ERREUR | |
| Création employé | ☐ OK ☐ ERREUR | |
| Création reçu simple | ☐ OK ☐ ERREUR | |
| Création reçu avancé | ☐ OK ☐ ERREUR | |

---

## 5. SI UN ÉCHEC EST DÉTECTÉ

Copiez-collez ici :
1. **Le message d'erreur exact** (tout le texte rouge de la console ou de Supabase)
2. **L'étape où ça bloque** (ex: "création employé à l'étape 3")
3. **L'URL de la page** où l'erreur apparaît

Puis revenez me voir avec ces 3 informations, je vous dirai exactement quoi corriger.

---

**Fichier généré :** `/home/user/amana/DIAGNOSTIC.md`  
**Tests automatisés :** 102/102 verts  
**Version corrigée :** 6 bugs corrigés (addEmp, simpleReceipt, newReceipt, tvaSheet/balanceAgeeSheet/exportComptaCsv, webauthnAuthenticate, addEmp sans rôle)
