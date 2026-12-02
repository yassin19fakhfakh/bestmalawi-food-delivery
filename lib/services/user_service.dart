import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Créer un nouvel utilisateur dans Firestore avec tous les champs
  Future<void> createUserInFirestore({
    required User user,
    required String nom,
    required String prenom,
    required String telephone,
    required String adresse,
  }) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'email': user.email,
        'role': 'client', // Tous les nouveaux utilisateurs sont "client"
        'nom': nom,
        'prenom': prenom,
        'telephone': telephone,
        'adresse': adresse,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('Utilisateur créé dans Firestore: ${user.email} avec informations complètes');
    } catch (e) {
      print('Erreur lors de la création utilisateur Firestore: $e');
      throw e;
    }
  }

  // Récupérer le rôle de l'utilisateur
  Future<String> getUserRole(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        return userDoc.get('role') ?? 'client';
      }
      return 'client';
    } catch (e) {
      print('Erreur récupération rôle: $e');
      return 'client';
    }
  }

  // Récupérer toutes les informations de l'utilisateur
  Future<Map<String, dynamic>> getUserData(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        return userDoc.data() as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      print('Erreur récupération données utilisateur: $e');
      return {};
    }
  }

  // NOUVELLE MÉTHODE : Mettre à jour les informations utilisateur
  Future<void> updateUserData({
    required String uid,
    String? nom,
    String? prenom,
    String? telephone,
    String? adresse,
  }) async {
    try {
      Map<String, dynamic> updateData = {};
      if (nom != null) updateData['nom'] = nom;
      if (prenom != null) updateData['prenom'] = prenom;
      if (telephone != null) updateData['telephone'] = telephone;
      if (adresse != null) updateData['adresse'] = adresse;

      updateData['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('users').doc(uid).update(updateData);
    } catch (e) {
      throw 'Erreur lors de la mise à jour des données utilisateur: $e';
    }
  }

  // Vérifier si l'utilisateur est admin
  Future<bool> isUserAdmin() async {
    User? user = _auth.currentUser;
    if (user != null) {
      String role = await getUserRole(user.uid);
      return role == 'admin';
    }
    return false;
  }

  // Vérifier si l'utilisateur est client
  Future<bool> isUserClient() async {
    User? user = _auth.currentUser;
    if (user != null) {
      String role = await getUserRole(user.uid);
      return role == 'client';
    }
    return false;
  }
}