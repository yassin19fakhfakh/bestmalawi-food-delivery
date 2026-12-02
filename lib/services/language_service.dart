import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LanguageService extends GetxService {
  final GetStorage _storage = GetStorage();
  final RxString _currentLanguage = 'fr'.obs;

  final Map<String, Map<String, String>> languages = {
    'fr': {
      'app_title': 'BestMalawi',
      'welcome': 'Bienvenue Client',
      'shop': 'Boutique',
      'cart': 'Panier',
      'favorites': 'Favoris',
      'history': 'Historique',
      'scan_qr': 'Scanner QR',
      'change_language': 'Changer la langue',
      'change_language_qr': 'Scannez un QR code pour changer la langue',
      'discover_products': 'Découvrez nos produits',
      'your_favorites': 'Vos produits préférés',
      'your_selected_items': 'Vos articles sélectionnés',
      'your_past_orders': 'Vos commandes passées',
      'total': 'Total',
      'checkout': 'Commander',
      'empty_cart': 'Votre panier est vide',
      'add_products_to_see': 'Ajoutez des produits pour les voir ici',
      'discover_products_btn': 'Découvrir les produits',
      'clear_cart': 'Vider le panier',
      'confirm_clear_cart': 'Êtes-vous sûr de vouloir vider tout votre panier ?',
      'cancel': 'Annuler',
      'clear': 'Vider',
      'proceed_checkout': 'Passer la commande',
      'items': 'articles',
      'item': 'article',
      'search_product': 'Rechercher un produit...',
      'categories': 'Catégories:',
      'all_categories': 'Toutes',
      'products_found': 'produit(s) trouvé(s)',
      'no_products': 'Aucun produit disponible',
      'no_products_category': 'Aucun produit dans la catégorie',
      'come_back_later': 'Revenez plus tard pour découvrir nos produits',
      'description': 'Description:',
      'add_to_cart': 'Ajouter au panier',
      'cart_added': 'ajouté au panier',
      'success': 'Succès',
      'error': 'Erreur',
      'loading': 'Chargement...',
      'processing': 'Traitement en cours...',
      'feature_soon': 'Fonctionnalité bientôt disponible',
      'finalize_order': 'Finaliser la commande',
      'order_summary': 'Récapitulatif de la commande',
      'delivery_info': 'Informations de livraison',
      'last_name': 'Nom *',
      'first_name': 'Prénom *',
      'phone': 'Téléphone *',
      'delivery_address': 'Adresse de livraison *',
      'notes_optional': 'Notes (optionnel)',
      'special_instructions': 'Instructions spéciales, remarques...',
      'confirm_order': 'Confirmer la commande',
      'order_confirmed': 'Commande confirmée',
      'order_success': 'Votre commande a été passée avec succès.',
      'order_number': 'Numéro de commande:',
      'back_to_home': 'Retour à l\'accueil',
      'scan_from_camera': 'Scanner avec la caméra',
      'scan_from_gallery': 'Choisir depuis la galerie',
      'language_changed_to': 'Langue changée vers',
      'unknown_language': 'Langue non supportée',
    },
    'en': {
      'app_title': 'BestMalawi',
      'welcome': 'Welcome Client',
      'shop': 'Shop',
      'cart': 'Cart',
      'favorites': 'Favorites',
      'history': 'History',
      'scan_qr': 'Scan QR',
      'change_language': 'Change language',
      'change_language_qr': 'Scan a QR code to change language',
      'discover_products': 'Discover our products',
      'your_favorites': 'Your favorite products',
      'your_selected_items': 'Your selected items',
      'your_past_orders': 'Your past orders',
      'total': 'Total',
      'checkout': 'Checkout',
      'empty_cart': 'Your cart is empty',
      'add_products_to_see': 'Add products to see them here',
      'discover_products_btn': 'Discover products',
      'clear_cart': 'Clear cart',
      'confirm_clear_cart': 'Are you sure you want to clear your entire cart?',
      'cancel': 'Cancel',
      'clear': 'Clear',
      'proceed_checkout': 'Proceed to checkout',
      'items': 'items',
      'item': 'item',
      'search_product': 'Search for a product...',
      'categories': 'Categories:',
      'all_categories': 'All',
      'products_found': 'product(s) found',
      'no_products': 'No products available',
      'no_products_category': 'No products in category',
      'come_back_later': 'Come back later to discover our products',
      'description': 'Description:',
      'add_to_cart': 'Add to cart',
      'cart_added': 'added to cart',
      'success': 'Success',
      'error': 'Error',
      'loading': 'Loading...',
      'processing': 'Processing...',
      'feature_soon': 'Feature coming soon',
      'finalize_order': 'Finalize order',
      'order_summary': 'Order summary',
      'delivery_info': 'Delivery information',
      'last_name': 'Last Name *',
      'first_name': 'First Name *',
      'phone': 'Phone *',
      'delivery_address': 'Delivery Address *',
      'notes_optional': 'Notes (optional)',
      'special_instructions': 'Special instructions, remarks...',
      'confirm_order': 'Confirm order',
      'order_confirmed': 'Order confirmed',
      'order_success': 'Your order has been successfully placed.',
      'order_number': 'Order number:',
      'back_to_home': 'Back to home',
      'scan_from_camera': 'Scan with camera',
      'scan_from_gallery': 'Choose from gallery',
      'language_changed_to': 'Language changed to',
      'unknown_language': 'Unsupported language',
    }
  };

  String get currentLanguage => _currentLanguage.value;

  @override
  void onInit() {
    super.onInit();
    _currentLanguage.value = _storage.read('language') ?? 'fr';
  }

  void changeLanguage(String languageCode) {
    if (languages.containsKey(languageCode)) {
      _currentLanguage.value = languageCode;
      _storage.write('language', languageCode);
    }
  }

  String translate(String key) {
    return languages[_currentLanguage.value]?[key] ?? key;
  }

  void changeLanguageFromQR(String qrData) {
    final languageMap = {
      'french': 'fr',
      'english': 'en',
      'spanish': 'es',
      'arabic': 'ar',
      'fr': 'fr',
      'en': 'en',
      'es': 'es',
      'ar': 'ar',
    };

    final languageCode = languageMap[qrData.toLowerCase()];
    if (languageCode != null) {
      changeLanguage(languageCode);
      Get.snackbar(
        translate('success'),
        '${translate('language_changed_to')} ${languageCode.toUpperCase()}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        translate('error'),
        '${translate('unknown_language')}: $qrData',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}