class ApiConstants {
  const ApiConstants._();

  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://43.133.143.215:3010',
  );

  static const login = '/auth/login';
  static const profileOwner = '/users/profile/owner';
  static const profileStaff = '/users/profile/staff';
  static const verify = '/auth/verify';
  static const logout = '/auth/logout';

  static const productPagination = '/product/pagination';
  static String productById(String id) => '/product/$id';
  static const product = '/product';
}
