import 'package:flutter/material.dart';

import '../features/auth/presentation/page/login_page.dart';
import '../features/auth/presentation/page/signup_page.dart';
import '../features/home/presentation/page/main_shell_page.dart';
import '../features/home/presentation/page/business_shell_page.dart';
import '../features/order/presentation/page/order_create_page.dart';
import '../features/order/presentation/page/order_detail_page.dart';
import '../features/order/presentation/page/order_history_page.dart';
import '../features/reward/presentation/page/reward_history_page.dart';
import '../features/review/presentation/page/review_list_page.dart';
import '../features/review/presentation/page/review_mission_page.dart';
import '../features/review/presentation/page/review_proof_page.dart';
import '../features/review/presentation/page/review_write_page.dart';
import '../features/store/presentation/page/store_detail_page.dart';
import '../features/store/presentation/page/store_list_page.dart';
import '../features/wallet/presentation/page/exchange_account_page.dart';
import '../features/wallet/presentation/page/exchange_request_page.dart';
import '../features/profile/presentation/page/profile_edit_page.dart';
import '../features/profile/presentation/page/address_manage_page.dart';
import '../features/profile/presentation/page/address_search_page.dart';
import '../features/profile/presentation/page/terms_page.dart';
import '../shared/widgets/app_page_shell.dart';

class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const signup = '/signup';
  static const main = '/main';
  static const businessMain = '/business/main';
  static const storeList = '/stores';
  static const storeDetail = '/stores/detail';
  static const orderCreate = '/orders/create';
  static const orders = '/orders';
  static const orderDetail = '/orders/detail';
  static const reviewMissions = '/review-missions';
  static const reviewWrite = '/reviews/write';
  static const reviewList = '/reviews';
  static const reviewProof = '/reviews/proof';
  static const rewardHistory = '/rewards/history';
  static const exchangeAccount = '/wallet/exchange-account';
  static const exchangeRequest = '/wallet/exchange-request';
  static const profileEdit = '/profile/edit';
  static const addressManage = '/profile/address';
  static const addressSearch = '/profile/address/search';
  static const terms = '/profile/terms';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _material(const LoginPage());
      case AppRoutes.signup:
        return _material(const SignupPage());
      case AppRoutes.main:
        return _material(const MainShellPage());
      case AppRoutes.businessMain:
        return _material(const BusinessShellPage());
      case AppRoutes.storeList:
        return _material(const StoreListPage());
      case AppRoutes.storeDetail:
        return _material(const StoreDetailPage());
      case AppRoutes.orderCreate:
        return _material(const OrderCreatePage());
      case AppRoutes.orders:
        return _material(
          const AppPageShell(title: '주문내역', child: OrderHistoryPage()),
        );
      case AppRoutes.orderDetail:
        return _material(const OrderDetailPage());
      case AppRoutes.reviewMissions:
        return _material(
          const AppPageShell(title: '리뷰 미션', child: ReviewMissionPage()),
        );
      case AppRoutes.reviewWrite:
        return _material(const ReviewWritePage());
      case AppRoutes.reviewList:
        return _material(const ReviewListPage());
      case AppRoutes.reviewProof:
        return _material(const ReviewProofPage());
      case AppRoutes.rewardHistory:
        return _material(const RewardHistoryPage());
      case AppRoutes.exchangeAccount:
        return _material(const ExchangeAccountPage());
      case AppRoutes.exchangeRequest:
        return _material(const ExchangeRequestPage());
      case AppRoutes.profileEdit:
        return _material(const ProfileEditPage());
      case AppRoutes.addressManage:
        return _material(const AddressManagePage());
      case AppRoutes.addressSearch:
        return _material(const AddressSearchPage());
      case AppRoutes.terms:
        return _material(const TermsPage());
      default:
        return _material(const LoginPage());
    }
  }

  static MaterialPageRoute<dynamic> _material(Widget child) {
    return MaterialPageRoute(builder: (_) => child);
  }
}
