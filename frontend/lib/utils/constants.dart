class AppConstants {
  // ─── Change these to match your setup ───────────────────────────────────────
  // For emulator: use 10.0.2.2 instead of localhost
  // For physical device: use your computer's local IP (e.g. 192.168.1.100)
  static const String baseUrl = 'http://10.0.2.2:5000/api';
  static const String aiServiceUrl = 'http://10.0.2.2:8000';
  // ────────────────────────────────────────────────────────────────────────────

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Category display names
  static const Map<String, String> categoryNames = {
    'electronics': 'Electronics',
    'appliances': 'Appliances',
    'furniture': 'Furniture',
    'vehicles': 'Vehicles',
    'clothing': 'Clothing',
    'jewelry': 'Jewelry',
    'watches': 'Watches',
    'collectibles': 'Collectibles',
    'sports': 'Sports & Fitness',
    'tools': 'Tools',
    'documents': 'Documents',
    'others': 'Others',
  };

  // Category icons
  static const Map<String, String> categoryIcons = {
    'electronics': '📱',
    'appliances': '🍳',
    'furniture': '🛋️',
    'vehicles': '🚗',
    'clothing': '👕',
    'jewelry': '💎',
    'watches': '⌚',
    'collectibles': '🎭',
    'sports': '⚽',
    'tools': '🔧',
    'documents': '📄',
    'others': '📦',
  };

  // Condition labels
  static const Map<String, String> conditionLabels = {
    'new': 'New',
    'excellent': 'Excellent',
    'good': 'Good',
    'fair': 'Fair',
    'poor': 'Poor',
  };

  // Status labels
  static const Map<String, String> statusLabels = {
    'active': 'Active',
    'lost': 'Lost',
    'stolen': 'Stolen',
    'damaged': 'Damaged',
    'sold': 'Sold',
    'disposed': 'Disposed',
  };
}
