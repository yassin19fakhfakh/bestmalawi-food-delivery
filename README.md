# BestMalawi | Commande et livraison de repas

![Flutter](https://img.shields.io/badge/Flutter-075985?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-155E75?style=flat-square&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-9A3412?style=flat-square&logo=firebase&logoColor=white)
![GetX](https://img.shields.io/badge/GetX-5B21B6?style=flat-square)

BestMalawi est une application Flutter de commande et de livraison de repas pour un réseau de magasins. Les clients commandent depuis un menu commun et les administrateurs attribuent les commandes à un magasin. Les coordinateurs et les livreurs suivent ensuite la préparation, le retrait et la livraison dans la même fiche de commande.

## Fonctionnalités principales

- **Menu et validation de commande.** Rechercher des produits par nom ou par catégorie, consulter les photos et ajuster les quantités dans un panier associé au compte. Le formulaire de commande préremplit les coordonnées à partir du profil et permet d’ajouter une note de livraison. Une référence s’affiche après l’envoi.
- **Gestion du catalogue et des magasins.** Créer, modifier et supprimer des produits, des catégories et des fiches de magasins. Gérer les profils des coordinateurs et des livreurs et les rattacher à un magasin.
- **Attribution des commandes.** Filtrer les commandes par statut, les attribuer à un magasin et choisir un livreur disponible. Les coordinateurs voient les commandes de leur magasin, tandis que les livreurs peuvent modifier leur disponibilité et indiquer le magasin où ils travaillent.
- **Changement de langue par QR code.** Scanner un QR code avec la caméra ou depuis une image de la galerie pour passer du français à l’anglais sur l’écran d’accueil client, ou inversement. La langue choisie est enregistrée sur l’appareil.

## Rôles des utilisateurs

| Rôle | Responsabilités |
| --- | --- |
| Client (`client`) | Consulter le menu, gérer le panier et passer commande en renseignant les informations de livraison. |
| Administrateur (`admin`) | Gérer le catalogue, les magasins et les profils du personnel. Consulter les commandes, les attribuer à un magasin et présélectionner un livreur si besoin. |
| Coordinateur de magasin (`coordinateur`) | Consulter les commandes de son magasin, mettre à jour leur état de préparation et choisir un livreur disponible. |
| Livreur (`livreur`) | Consulter les commandes qui lui sont attribuées, gérer sa disponibilité et son magasin actuel, puis mettre à jour les statuts de retrait et de livraison. |

## Technologies utilisées

| Technologie | Rôle dans le projet |
| --- | --- |
| Flutter et Dart | Interface Material, écrans par rôle, modèles de données et logique métier |
| Firebase Authentication | Connexion par adresse e-mail et mot de passe, et gestion des sessions |
| Cloud Firestore | Stockage des profils, du catalogue, des magasins, des collaborateurs, des paniers, des commandes et de leur historique |
| GetX et GetStorage | Navigation, injection de services, mise à jour de l’interface lors du changement de langue et stockage local des préférences |
| Google ML Kit, Camera, Image Picker et Permission Handler | Lecture des QR codes, prise de photo et gestion des autorisations, sélection d’images dans la galerie |

## Architecture

Au démarrage, l’application initialise Firebase et GetStorage, observe les changements d’état de connexion et lit le profil Firestore de l’utilisateur connecté pour ouvrir le tableau de bord correspondant à son rôle. Les écrans passent par des services Dart pour accéder aux données. Des modèles typés convertissent les documents Firestore en objets utilisés par l’application.

```mermaid
flowchart TD
    App["Application Flutter"] --> Auth["Firebase Authentication"]
    App --> Roles["Lecture du profil et ouverture du tableau de bord"]
    Roles --> Screens["Écrans client et personnel"]
    Roles --> Database["Cloud Firestore"]
    Screens --> Services["Services de catalogue, panier, commandes et collaborateurs"]
    Services --> Database
```

Firestore conserve les profils dans `users` et les paniers dans `users/{uid}/cart`. Les collections `products`, `categories`, `stores` et `collaborators` contiennent les données du catalogue, des magasins et du personnel. Chaque document de la collection `orders` contient les articles, les informations de livraison, les affectations et le statut de la commande. Les entrées de l’historique sont stockées dans `orders/{orderId}/history`.

## Parcours d’une commande

```mermaid
flowchart LR
    Checkout["Commande du client"] --> Dispatch["Attribution au magasin"]
    Dispatch --> Prepare["Préparation et choix du livreur"]
    Prepare --> Deliver["Retrait et livraison"]
```

La validation du panier crée une commande en attente, ajoute sa première entrée dans l’historique et vide le panier. L’attribution à un magasin confirme la commande. Le coordinateur la fait passer aux statuts « En préparation », puis « En attente de livreur ». Une fois la commande attribuée, le livreur indique successivement le retrait en cours, le retrait effectué, la livraison en cours et la livraison terminée.

## Points techniques

- **Changements de statut selon le rôle.** Le service vérifie que le nouveau statut est autorisé pour le rôle de l’utilisateur et le statut actuel. Il enregistre ensuite le changement avec son horodatage et le statut précédent.
- **Mises à jour en temps réel.** Les flux Firestore actualisent le catalogue, le panier et les listes de commandes. Le coordinateur voit les commandes de son magasin. Le livreur voit les commandes actives qui lui sont attribuées.
- **Conservation des détails de la commande.** Lors de la validation, les noms des produits, les prix unitaires et les quantités sont copiés dans la commande pour préserver son contenu si le catalogue évolue.
- **Cohérence du catalogue.** Les modifications de produits actualisent les compteurs des catégories concernées. La suppression d’une catégorie et de ses produits est effectuée dans un même lot d’écritures Firestore.
- **Gestion des images.** Les écrans d’administration encodent en Base64 les photos sélectionnées et les enregistrent dans les documents Firestore des produits et des magasins.

## Structure du projet

| Chemin | Contenu |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | Démarrage de l’application et navigation selon le rôle |
| [`lib/screens/`](lib/screens/) | Connexion, inscription et tableaux de bord des quatre rôles |
| [`lib/models/`](lib/models/) | Modèles de panier, catégorie, collaborateur, commande, produit et magasin |
| [`lib/services/`](lib/services/) | Accès à Firebase, gestion des commandes, lecture des QR codes et préférences de langue |
| [`assets/images/`](assets/images/) | Logo et photos des produits |
| [`android/`](android/) | Configuration de compilation et fichiers de l’application Android |
| [`ios/`](ios/) et [`web/`](web/) | Fichiers de plateforme iOS et web |

## Installation et lancement

Les étapes suivantes concernent Android. Le fichier `pubspec.lock` requiert Flutter 3.35 ou plus récent et Dart 3.9 ou plus récent dans la série 3.x. Installez la plateforme Android SDK 36, puis connectez un appareil Android ou démarrez un émulateur. [Configuration Android pour Flutter](https://docs.flutter.dev/platform-integration/android/setup)

1. Dans un projet Firebase que vous administrez, activez la connexion par e-mail et mot de passe, puis créez une base Cloud Firestore. Configurez les règles de sécurité et les index nécessaires aux requêtes de l’application. [Configuration de la connexion](https://firebase.google.com/docs/auth/flutter/password-auth) · [Règles Firestore](https://firebase.google.com/docs/firestore/security/get-started) · [Index Firestore](https://firebase.google.com/docs/firestore/query-data/indexing)
2. Depuis la racine du projet, exécutez `flutterfire configure` et sélectionnez Android. Les fichiers `lib/firebase_options.dart` et `android/app/google-services.json` doivent correspondre au même projet Firebase. [Configuration de FlutterFire](https://firebase.google.com/docs/flutter/setup)
3. Installez les dépendances et lancez l’application depuis la racine du projet.

   ```bash
   flutter pub get
   flutter run
   ```

L’inscription crée un compte client. Pour accéder au tableau de bord d’administration dans un nouveau projet Firebase, créez un utilisateur dans Firebase Authentication et ajoutez-lui un profil `users/{uid}` avec le champ `role` réglé sur `admin`. Dès qu’un magasin est créé, le tableau de bord d’administration permet d’inscrire des coordinateurs et des livreurs.

**Compilation.** Plusieurs écrans utilisent des imports Dart dont les chemins sont introuvables. Par exemple, l’import `../../../models/order_model.dart` dans l’écran d’administration des commandes pointe en dehors de `lib/`. La compilation nécessite des chemins d’import valides.
