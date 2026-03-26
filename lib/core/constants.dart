class AppConstants {
  static const List<String> userRoles = ['admin', 'user'];
  static const String appName = 'FaciliTrack';
  static const String appTagline = 'Facility & Inventory Management';
  static const String currency = '₱';

  // Default admin credentials
  static const String defaultAdminUser = 'admin';
  static const String defaultAdminEmail = 'admin@facilitrack.com';
  static const String defaultAdminPass = 'admin123';

  // Product categories
  static const List<String> productCategories = [
    'Electronics',
    'Supplies',
    'Furniture',
    'Stationery',
    'Cleaning',
    'Maintenance',
  ];

  // Maintenance statuses
  static const List<String> maintenanceStatuses = [
    'pending',
    'in_progress',
    'completed',
  ];

  // Report statuses
  static const List<String> reportStatuses = ['pending', 'in_progress', 'done'];

  // Report types
  static const List<String> reportTypes = [
    'orders',
    'products',
    'inventory',
    'maintenance',
  ];

  // User roles
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';
}
