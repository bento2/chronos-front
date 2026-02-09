# 🎨 Contexte Projet Frontend : Chronos-UI

Ce document détaille les interactions avec l'API Chronos (`chronos-api`) pour le développement de l'interface utilisateur.

## 🔗 Configuration API

- **Base URL** : `http://localhost/api` (via Docker Nginx)
- **Authentification** : `Bearer Token` (JWT) requis pour tous les endpoints protégés.
- **Format** : JSON standard.

---

## 🔐 1. Authentification (Identity)

Le système utilise JWT. Le token doit être stocké (ex: LocalStorage/Cookie) et envoyé dans le header `Authorization: Bearer <token>`.

### **Login**
- **Endpoint** : `POST /login_check`
- **Payload** :
  ```json
  {
    "username": "email@example.com",
    "password": "password"
  }
  ```
- **Réponse Succès (200)** :
  ```json
  {
    "token": "eyJhbGciOiJSUzI1NiIs..."
  }
  ```
- **Erreur (401)** : Crédentiels invalides.

---

## 📂 2. Gestion des Collections (Collection)

### **Lister les collections**
Permet d'afficher la liste des collections importées pour la sélection.
- **Endpoint** : `GET /collections`
- **Réponse (200)** :
  ```json
  {
    "data": [
      { "id": "uuid...", "name": "Postman Echo", ... }
    ]
  }
  ```

### **Importer une collection**
Upload de fichiers JSON Postman.
- **Endpoint** : `POST /collections/import`
- **Format** : JSON brut contenant la structure Postman.
- **Réponse (201)** :
  ```json
  {
    "id": "uuid-nouvelle-collection",
    "status": "imported"
  }
  ```

### **Obtenir le schéma de formulaire (FormSchema)**
C'est le cœur de l'UI dynamique. Pour une requête donnée, l'API renvoie la liste des variables à afficher.
- **Endpoint** : `GET /collections/{collectionId}/form-schema/{requestId}`
- **Interface TypeScript** :
  ```typescript
  interface FormSchema {
    requestId: string;
    fields: FormField[];
  }

  interface FormField {
    name: string;         // Clé de la variable (ex: "baseUrl")
    label: string;        // Libellé UI (ex: "Base Url")
    type: 'string' | 'boolean' | 'number' | 'json' | 'password';
    defaultValue: string;
    isRequired: boolean;
  }
  ```

---

## 🚀 3. Exécution (Execution)

### **Lancer une requête (Runner)**
Exécute la requête avec les variables saisies par l'utilisateur.
- **Endpoint** : `POST /execution/run`
- **Payload** :
  ```json
  {
    "collectionId": "uuid-collection",
    "requestId": "id-request-postman",
    "variables": {
      "baseUrl": "https://api.monsite.com",
      "token": "12345"
    }
  }
  ```
- **Réponse (200) - ExecutionResult** :
  ```typescript
  interface ExecutionResult {
    statusCode: number;
    content: string;      // Body de la réponse
    headers: Record<string, string[]>;
    // Métriques réseau (en ms)
    dns: number;
    tcp: number;
    tls: number;
    ttfb: number;
    total: number;
    isTimeout: boolean;
  }
  ```
- **Erreur (503)** : Circuit Breaker activé (File d'attente saturée).

### **Historique des métriques**
Affiche les performances passées pour une même signature de requête.
- **Endpoint** : `GET /execution/history/{signature}`
- **Réponse (200)** :
  ```typescript
  interface MetricHistoryEntry {
    statusCode: number;
    total: number;
    dns: number;
    tcp: number;
    tls: number;
    ttfb: number;
    executedAt: string; // ISO 8601
  }
  ```

---

## 🩺 4. Monitoring Système (Monitoring)

Pour le tableau de bord administrateur.
- **Endpoint** : `GET /monitoring/health`
- **Rôles** : `ROLE_ADMIN` requis.
- **Réponse (200)** :
  ```json
  {
    "status": "OK",
    "pending_messages": 42,
    "timestamp": "2026-02-08T12:00:00+00:00"
  }
  ```
- **Erreur (500)** : "Broker Unreachable" (Problème Redis/DB).

---

## 🎨 Design System & UX Guidelines (Suggestions)

1.  **Formulaires Dynamiques** : Utiliser le `type` du `FormSchema` pour rendre le bon input (`<input type="password">`, `Checkbox`, `CodeEditor` pour JSON).
2.  **Feedback Immédiat** : Le Runner est synchrone pour l'UI (< 50ms overhead), affichez les métriques dès réception.
3.  **Gestion des erreurs** :
    - **401** : Redirection Login.
    - **503** : Afficher une alerte "Système surchargé, réessayez plus tard" (Circuit Breaker).
    - **404** : Collection ou Requête introuvable (Sync state).
