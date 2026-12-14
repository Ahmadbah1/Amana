# Connexion des employés par lien email (sans mot de passe)

## État vérifié

- Le projet Supabase `amana-prod` a la confirmation email activée.
- Aucun SMTP personnalisé n'est actuellement configuré. Le SMTP de test Supabase ne permet pas l'envoi aux adresses des employés.
- Le fournisseur téléphone/SMS est désactivé ; cette version utilise donc l'email personnel réel de chaque employé.
- Aucun membre `employee` n'existait dans la base lors de la vérification du 21 novembre 2026.
- La table `public.expenses` a été créée en production ; sa migration idempotente est dans `supabase/migrations/20261121_create_expenses.sql`.

## Configuration nécessaire avant le test

1. Choisir un service SMTP et vérifier le domaine d'envoi (SPF/DKIM selon le service).
2. Dans Supabase Dashboard → **Authentication → SMTP Settings**, activer le SMTP personnalisé et saisir les informations fournies par ce service. Ne jamais placer les identifiants SMTP dans `index.html` ou dans Vercel.
3. Garder la confirmation email activée. Dans **Authentication → URL Configuration**, vérifier que la *Site URL* correspond au domaine Vercel de l'application.
4. Dans **Authentication → Email Templates → Magic Link**, garder un lien qui utilise `{{ .ConfirmationURL }}`. L'application ouvre ce lien sur le même appareil pour terminer la session. Ne pas remplacer le lien par un OTP à saisir dans l'application sans modifier aussi le formulaire.
5. Le réglage Auth actuel limite l'envoi à **2 emails par heure**. Après activation du SMTP, vérifiez **Authentication → Rate Limits** et ajustez-le à un niveau raisonnable pour vos employés.
6. Vérifier les limites et la configuration chez le fournisseur SMTP avant de retester.

## Déploiements manuels coordonnés

1. Déployer d'abord la fonction Supabase `staff` depuis ce dossier :

   ```sh
   supabase functions deploy staff --project-ref rggqvjrzjswxrtgsnzfo
   ```

   Elle n'accepte les créations que pour un gérant authentifié, crée le compte email sans mot de passe et ajoute le membre à son entreprise. La clé `service_role` reste côté serveur.

2. Déployer ensuite `amana-dossier-complet.zip` sur Vercel selon la procédure manuelle habituelle. Le formulaire employé et la fonction `staff` doivent provenir de la même version.

## Parcours à tester

1. Le gérant ouvre **Équipe → + Employé**, saisit le nom et une adresse email personnelle réellement accessible, puis choisit éventuellement un rôle.
2. L'employé ouvre Amana → **Employé**, saisit cette même adresse et demande le lien.
3. Il ouvre le message et clique le lien sur le même téléphone/navigateur.
4. Vérifier qu'il arrive dans l'espace employé et ne voit que les droits accordés par le gérant.

Le mot de passe employé est supprimé de ce parcours. Le compte gérant conserve sa connexion email/mot de passe existante.
