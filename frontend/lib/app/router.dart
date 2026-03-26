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
        return _material(const LoginPage(), settings);
      case AppRoutes.signup:
        return _material(const SignupPage(), settings);
      case AppRoutes.main:
        return _material(const MainShellPage(), settings);
      case AppRoutes.businessMain:
        return _material(const BusinessShellPage(), settings);
      case AppRoutes.storeList:
        return _material(const StoreListPage(), settings);
      case AppRoutes.storeDetail:
        return _material(const StoreDetailPage(), settings);
      case AppRoutes.orderCreate:
        return _material(const OrderCreatePage(), settings);
      case AppRoutes.orders:
        return _material(
          const AppPageShell(title: '주문내역', child: OrderHistoryPage()),
          settings,
        );
      case AppRoutes.orderDetail:
        return _material(const OrderDetailPage(), settings);
      case AppRoutes.reviewMissions:
        return _material(
          const AppPageShell(title: '리뷰 미션', child: ReviewMissionPage()),
          settings,
        );
      case AppRoutes.reviewWrite:
        return _material(const ReviewWritePage(), settings);
      case AppRoutes.reviewList:
        return _material(const ReviewListPage(), settings);
      case AppRoutes.reviewProof:
        return _material(const ReviewProofPage(), settings);
      case AppRoutes.rewardHistory:
        return _material(const RewardHistoryPage(), settings);
      case AppRoutes.exchangeAccount:
        return _material(const ExchangeAccountPage(), settings);
      case AppRoutes.exchangeRequest:
        return _material(const ExchangeRequestPage(), settings);
      case AppRoutes.profileEdit:
        return _material(const ProfileEditPage(), settings);
      case AppRoutes.addressManage:
        return _material(const AddressManagePage(), settings);
      case AppRoutes.addressSearch:
        return _material(const AddressSearchPage(), settings);
      case AppRoutes.terms:
        return _material(const TermsPage(), settings);
      default:
        return _material(const LoginPage(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _material(Widget child, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => child, settings: settings);
  }
}
