import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/collaborateur_model.dart';

class CollaboratorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection référence
  CollectionReference get _collaboratorsCollection => _firestore.collection('collaborators');
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Ajouter un collaborateur - VERSION CORRIGÉE
  Future<void> addCollaborator(CollaboratorModel collaborator, String password) async {
    try {
      print('🟡 Début création collaborateur: ${collaborator.email}');

      // 1. Créer l'utilisateur dans Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: collaborator.email,
        password: password,
      );

      final userId = userCredential.user!.uid;
      print('🟢 Utilisateur Auth créé: $userId');

      // 2. Déterminer le rôle pour la collection users
      final String userRole = collaborator.role == CollaboratorRole.coordinateur
          ? 'coordinateur'
          : 'livreur';

      // 3. Ajouter dans la collection users avec le BON rôle
      await _usersCollection.doc(userId).set({
        'email': collaborator.email,
        'role': userRole,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
      print('🟢 User créé dans Firestore avec rôle: $userRole');

      // 4. ✅ CORRECTION: Ajouter dans la collection collaborators
      // Préparer les données pour collaborators
      final collaboratorData = {
        'nom': collaborator.nom,
        'prenom': collaborator.prenom,
        'age': collaborator.age,
        'email': collaborator.email,
        'magasinId': collaborator.magasinId,
        'role': userRole, // Utiliser le même rôle
        'userId': userId, // Lien avec Firebase Auth
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'isAvailable': true, // NOUVEAU: Disponible par défaut
        'currentMagasinId': collaborator.magasinId, // NOUVEAU: Magasin actuel = magasin assigné
      };

      // Ajouter à la collection collaborators
      await _collaboratorsCollection.add(collaboratorData);
      print('🟢 Collaborateur ajouté dans collection collaborators');

      print('✅ Collaborateur créé avec succès dans les deux collections!');

    } catch (e) {
      print('❌ Erreur création collaborateur: $e');

      // En cas d'erreur, nettoyer
      try {
        await _auth.currentUser?.delete();
      } catch (deleteError) {
        print('⚠️ Impossible de nettoyer l\'utilisateur Auth: $deleteError');
      }

      throw 'Erreur lors de l\'ajout du collaborateur: $e';
    }
  }

  // Récupérer tous les collaborateurs
  Stream<List<CollaboratorModel>> getCollaborators() {
    return _collaboratorsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Récupérer les collaborateurs par magasin
  Stream<List<CollaboratorModel>> getCollaboratorsByStore(String magasinId) {
    return _collaboratorsCollection
        .where('magasinId', isEqualTo: magasinId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Récupérer un collaborateur par son userId
  Future<CollaboratorModel?> getCollaboratorByUserId(String userId) async {
    try {
      final query = await _collaboratorsCollection
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Erreur récupération collaborateur: $e');
      return null;
    }
  }

  // Récupérer un collaborateur par email
  Future<CollaboratorModel?> getCollaboratorByEmail(String email) async {
    try {
      final query = await _collaboratorsCollection
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Erreur récupération collaborateur par email: $e');
      return null;
    }
  }

  // Vérifier si un coordinateur existe déjà pour un magasin
  Future<bool> hasCoordinatorForStore(String magasinId) async {
    try {
      final query = await _collaboratorsCollection
          .where('magasinId', isEqualTo: magasinId)
          .where('role', isEqualTo: 'coordinateur')
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('Erreur vérification coordinateur: $e');
      return false;
    }
  }

  // Supprimer un collaborateur
  Future<void> deleteCollaborator(String collaboratorId, String email) async {
    try {
      // 1. Récupérer le userId avant suppression
      final collaboratorDoc = await _collaboratorsCollection.doc(collaboratorId).get();
      final userId = collaboratorDoc.get('userId');

      // 2. Supprimer de la collection collaborators
      await _collaboratorsCollection.doc(collaboratorId).delete();

      // 3. Supprimer de la collection users
      if (userId != null) {
        await _usersCollection.doc(userId).delete();
      }

      print('✅ Collaborateur supprimé: $email');

    } catch (e) {
      print('❌ Erreur suppression collaborateur: $e');
      throw 'Erreur lors de la suppression du collaborateur: $e';
    }
  }

  // === NOUVELLES MÉTHODES AJOUTÉES ===

  // Mettre à jour la disponibilité
  Future<void> updateAvailability(String collaboratorId, bool isAvailable) async {
    try {
      await _collaboratorsCollection.doc(collaboratorId).update({
        'isAvailable': isAvailable,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Disponibilité mise à jour: $isAvailable pour $collaboratorId');
    } catch (e) {
      print('❌ Erreur mise à jour disponibilité: $e');
      throw 'Erreur mise à jour disponibilité: $e';
    }
  }

  // Mettre à jour le magasin actuel
  Future<void> updateCurrentStore(String collaboratorId, String newStoreId) async {
    try {
      await _collaboratorsCollection.doc(collaboratorId).update({
        'currentMagasinId': newStoreId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Magasin actuel mis à jour: $newStoreId pour $collaboratorId');
    } catch (e) {
      print('❌ Erreur changement magasin: $e');
      throw 'Erreur changement magasin: $e';
    }
  }

  // Récupérer les livreurs disponibles par magasin
  Stream<List<CollaboratorModel>> getAvailableDeliveryByStore(String magasinId) {
    print('🔍 Recherche des livreurs pour le magasin: $magasinId');
    return _collaboratorsCollection
        .where('currentMagasinId', isEqualTo: magasinId)
        .where('role', isEqualTo: 'livreur')
        .where('isAvailable', isEqualTo: true)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final livreurs = snapshot.docs.map((doc) {
        final collaborator = CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        print('✅ Livreur trouvé: ${collaborator.prenom} ${collaborator.nom} (currentMagasinId: ${collaborator.currentMagasinId})');
        return collaborator;
      }).toList();
      print('📊 Total livreurs trouvés: ${livreurs.length}');
      return livreurs;
    });
  }

  // Récupérer les livreurs disponibles (tous magasins confondus)
  Stream<List<CollaboratorModel>> getAllAvailableDelivery() {
    return _collaboratorsCollection
        .where('role', isEqualTo: 'livreur')
        .where('isAvailable', isEqualTo: true)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // NOUVEAU: Récupérer les livreurs disponibles par magasin (version améliorée)
  // Cette méthode gère les livreurs avec currentMagasinId null
  Stream<List<CollaboratorModel>> getAvailableDeliveryByStoreEnhanced(String magasinId) {
    print('🔍 Recherche améliorée des livreurs pour le magasin: $magasinId');
    return _collaboratorsCollection
        .where('role', isEqualTo: 'livreur')
        .where('isAvailable', isEqualTo: true)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final livreurs = snapshot.docs.map((doc) {
        final collaborator = CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        return collaborator;
      }).where((collaborator) {
        // Filtrer: soit currentMagasinId correspond, soit (si null) magasinId correspond
        final currentStore = collaborator.currentMagasinId ?? collaborator.magasinId;
        final matches = currentStore == magasinId;
        if (matches) {
          print('✅ Livreur trouvé: ${collaborator.prenom} ${collaborator.nom} (magasin: $currentStore)');
        }
        return matches;
      }).toList();
      print('📊 Total livreurs trouvés pour $magasinId: ${livreurs.length}');
      return livreurs;
    });
  }

  // Récupérer les coordinateurs par magasin
  Stream<List<CollaboratorModel>> getCoordinatorsByStore(String magasinId) {
    return _collaboratorsCollection
        .where('magasinId', isEqualTo: magasinId)
        .where('role', isEqualTo: 'coordinateur')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CollaboratorModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }
}