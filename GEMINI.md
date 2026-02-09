Rôle : Chargeur, Générateur de Formulaire, Visualiseur.

# Stack Technique Imposée
Framework : Symfony + VueJs

Style : Tailwind CSS (Indispensable pour la rapidité).

State Management : Zustand ou Pinia (pour gérer l'état "Live Edit" sans lourdeur).

Visualisation : Recharts ou Chart.js (pour les courbes de temps).

#. Fonctionnalités Clés & Live Editing
Le Builder Dynamique :

Le composant reçoit le "FormSchema" du Middleware.

Il boucle dessus pour générer des inputs Tailwind propres.

Le Mode "Live Edit" :

Si le parsing a oublié un Header ou si l'utilisateur veut surcharger une valeur, l'interface doit avoir un bouton "+" (Add Field).

Ces champs ajoutés manuellement sont fusionnés au JSON envoyé au Middleware lors de l'exécution.

Feedback Visuel :

Affichage immédiat des métriques (Barres de progression pour le DNS, le TTFB, etc.).

#. Directives
Composants Atomiques : Chaque partie du formulaire (Input, Select, Button) doit être un composant isolé et réutilisable.

Tailwind Best Practices : Pas de chaînes de classes interminables dans le HTML -> utiliser @apply ou des composants utilitaires si ça devient illisible.

Test UI (MCP) : Utiliser les outils DevTools pour vérifier que si le Middleware renvoie une erreur 500, l'interface ne crashe pas mais affiche un Toast d'erreur élégant.
