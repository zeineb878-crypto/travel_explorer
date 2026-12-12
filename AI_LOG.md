# AI_LOG

Outil utilisé : Claude (assistant IA).

## Entrée 1 : Test de l'API REST Countries dans le navigateur
- **Ce que j'ai demandé** : comment tester l'URL de l'API avec ma clé.
- **Ce que l'IA a produit** : une URL avec le paramètre `&apikey=`, comme dans le sujet.
- **Ce qui était faux** : le serveur répondait `auth_key_missing`. La documentation officielle indique que le paramètre s'appelle `api-key` (avec un tiret).
- **Ce que j'ai changé** : j'ai utilisé `&api-key=`. Dans le code Dart, la clé passe dans le header `Authorization: Bearer`, donc ça ne change rien à l'app.

## Entrée 2 : Modèle Country
- **Ce que j'ai demandé** : écrire la classe Country avec fromJson.
- **Ce que l'IA a produit** : un modèle qui utilisait `code` comme identifiant.
- **Ce qui était manquant** : dans mon vrai JSON, Abkhazia a `"alpha_2": ""` et un drapeau vide. Un code vide ne peut pas servir d'identifiant pour les favoris.
- **Ce que j'ai changé** : j'ai ajouté un getter `id` qui retourne le nom quand le code est vide.

## Entrée 3 : Types des coordonnées
- **Ce que j'ai demandé** : lire lat/lng depuis le JSON.
- **Ce qui risquait de planter** : le JSON donne parfois un entier (`43`) et parfois un décimal (`43.0033`). Un `as double` plante sur un entier.
- **Ce que j'ai changé** : `as num?` suivi de `.toDouble()`, et un test unitaire qui vérifie ce cas.
## Entrée 4 : Drapeaux qui ne s'affichaient pas
- **Ce que j'ai demandé** : ...
- **Ce que l'IA a proposé** : ...
- **Ce qui était faux** : ...
- **Ce que j'ai fait / changé** : ...

## Entrée 5 : Météo sur l'écran de détail
- **Ce que j'ai demandé** : ...
- **Ce que l'IA a produit** : ...
- **Ce qui manquait** : ...
- **Ce que j'ai changé** : ...