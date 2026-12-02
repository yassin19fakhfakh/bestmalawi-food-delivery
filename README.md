# BestMalawi | Food Ordering & Delivery

![Flutter](https://img.shields.io/badge/Flutter-075985?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-155E75?style=flat-square&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-9A3412?style=flat-square&logo=firebase&logoColor=white)
![GetX](https://img.shields.io/badge/GetX-5B21B6?style=flat-square)

BestMalawi is a Flutter app for food ordering and delivery across multiple stores. Customers order from a shared menu, administrators route incoming orders to a branch, and store coordinators and couriers use the same order record to manage preparation, pickup, and delivery.

## Key Features

- **Menu and checkout.** Search products by name or category, view product photos, and adjust quantities in a cart saved to your account. Checkout pre-fills contact details from your profile, accepts a delivery note, and displays an order reference after submission.
- **Catalog and store management.** Create, edit, and delete products, categories, and store records. Manage coordinator and courier profiles and link staff to their assigned stores.
- **Order dispatch.** Filter incoming orders by status, assign them to a store, and select an available courier. Coordinators see orders for their branch, and couriers can update their availability and current store.
- **QR language switching.** Scan a QR code with the camera or from a gallery image to switch the customer home screen between French and English. The selected language is saved locally.

## User Roles

| Role | Responsibilities |
| --- | --- |
| Customer (`client`) | Browse the menu, manage the cart, and submit an order with delivery details. |
| Administrator (`admin`) | Maintain the catalog, stores, and staff records. Review orders, assign a store, and optionally preassign a courier. |
| Store coordinator (`coordinateur`) | Review orders for the assigned store, update preparation status, and assign an available courier. |
| Courier (`livreur`) | View assigned orders, manage availability and current store, and update pickup and delivery status. |

## Technology Stack

| Technology | Role in the project |
| --- | --- |
| Flutter and Dart | Material UI, role-specific screens, data models, and business logic |
| Firebase Authentication | Email and password sign-in and session management |
| Cloud Firestore | User profiles, catalog, stores, staff, carts, orders, and order history |
| GetX and GetStorage | Navigation, service injection, reactive language updates, and local preference storage |
| Google ML Kit, Camera, Image Picker, and Permission Handler | QR decoding, camera capture and permissions, and gallery image selection |

## System Architecture

On startup, the app initializes Firebase and GetStorage, listens for authentication changes, and reads the signed-in user's Firestore profile to open the matching dashboard. Screens call Dart services for data access, and typed models map Firestore documents to application data.

```mermaid
flowchart TD
    App["Flutter app"] --> Auth["Firebase Authentication"]
    App --> Roles["Profile lookup and role routing"]
    Roles --> Screens["Customer and staff screens"]
    Roles --> Database["Cloud Firestore"]
    Screens --> Services["Catalog, cart, order, and staff services"]
    Services --> Database
```

Firestore stores profiles in `users` and carts under `users/{uid}/cart`. The `products`, `categories`, `stores`, and `collaborators` collections hold catalog and operations data. Each order lives in `orders` with its line items, delivery details, assignments, and status. History entries live under `orders/{orderId}/history`.

## Application Workflow

```mermaid
flowchart LR
    Checkout["Customer places order"] --> Dispatch["Admin assigns store"]
    Dispatch --> Prepare["Coordinator updates prep and assigns courier"]
    Prepare --> Deliver["Courier picks up and delivers"]
```

Checkout creates a pending order, records its first history entry, and clears the cart. Store assignment confirms the order. The coordinator marks it as preparing and then waiting for a courier. After assignment, the courier records pickup in progress, picked up, out for delivery, and delivered.

## Technical Highlights

- **Role-aware order transitions.** The status update service checks the current status and acting role against the order model, then records the change with a timestamp and the previous status.
- **Live data updates.** Firestore snapshot streams feed the catalog, cart, and order lists. The coordinator view filters by store, and the courier view filters by assignment and active delivery status.
- **Order line item snapshots.** Checkout copies product names, unit prices, and quantities into the order so later catalog edits do not change what the order records.
- **Catalog consistency.** Product edits refresh the affected category counts. Deleting a category batches its document and associated products into a single Firestore commit.
- **Image handling.** The admin screens encode selected product and store photos as Base64 data and save them in their Firestore documents.

## Project Structure

| Path | Contents |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | App initialization and role-based entry points |
| [`lib/screens/`](lib/screens/) | Sign-in, registration, and dashboards for all four roles |
| [`lib/models/`](lib/models/) | Cart, category, collaborator, order, product, and store models |
| [`lib/services/`](lib/services/) | Firebase data access, order operations, QR scanning, and language preferences |
| [`assets/images/`](assets/images/) | Brand and product imagery |
| [`android/`](android/) | Android build configuration and app shell |
| [`ios/`](ios/) and [`web/`](web/) | iOS and web platform files |

## Getting Started

The steps below target Android. The lockfile requires Flutter 3.35 or later with Dart 3.9 or later in the 3.x series. Install Android SDK Platform 36 and connect an Android device or start an emulator. [Flutter Android setup](https://docs.flutter.dev/platform-integration/android/setup)

1. In a Firebase project you control, enable Email/Password sign-in and create a Cloud Firestore database. Configure Firestore Security Rules for the app's access patterns and add any indexes its queries require. [Email/Password setup](https://firebase.google.com/docs/auth/flutter/password-auth) · [Firestore rules](https://firebase.google.com/docs/firestore/security/get-started) · [Firestore indexes](https://firebase.google.com/docs/firestore/query-data/indexing)
2. From the project root, run `flutterfire configure` and select Android. Use Firebase configuration for the same project in `lib/firebase_options.dart` and `android/app/google-services.json`. [FlutterFire setup](https://firebase.google.com/docs/flutter/setup)
3. Install dependencies and start the app from the project root.

   ```bash
   flutter pub get
   flutter run
   ```

Registration creates a customer account. To open the admin dashboard in a fresh Firebase project, provision a Firebase Auth user and create its `users/{uid}` profile with `role: admin`. The admin dashboard can register coordinators and couriers once a store exists.

**Build note.** Several screens have unresolved Dart imports. For example, `../../../models/order_model.dart` in the admin orders screen points outside `lib/`. These imports must resolve before the app can build.
