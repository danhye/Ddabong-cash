class ApiConstants {
  ApiConstants._();

  // Auth endpoints
  static const customerLogin = '/api/customers/auth/login';
  static const customerSignup = '/api/customers/auth/signup';
  static const businessLogin = '/api/businesses/auth/login';
  static const String businessSignup = '/api/businesses/auth/signup';

  static const String customerMe = '/api/customers/me';
  static const String businessMe = '/api/businesses/me';
  static const String customerLogout = '/api/customers/auth/logout';
  static const String businessLogout = '/api/businesses/auth/logout';

  // Consumer app only
  static const customerAccountAuth = '/api/customers/me/account/auth';
  static const customerAccount = '/api/customers/me/account';
  // static const consumerExchangeAccount = '/api/consumers/me/exchange-account'; // Removed incorrect naming
  static String orderReviewContract(int orderId) =>
      '/api/orders/$orderId/review-contract';
  static const myReviewContracts = '/api/review-contracts/me';
  static String reviewContractComplete(int reviewContractId) =>
      '/api/review-contracts/$reviewContractId/complete';
  static String reviewContractBlockchain(int reviewContractId) =>
      '/api/review-contracts/$reviewContractId/blockchain';

  static const stores = '/api/stores';
  static String storeMenus(int storeId) => '/api/stores/$storeId/menus';
  static const orders = '/api/orders';
  static const myOrders = '/api/orders/me';
  static const myWallet = '/api/wallets/me';
  static const myRewardTransactions = '/api/rewards/me/transactions';
  static const myExchanges = '/api/exchanges/me';
}
