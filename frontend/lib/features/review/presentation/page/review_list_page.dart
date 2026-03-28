import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import '../provider/review_provider.dart';
import '../widget/review_card.dart';
import '../widget/review_menu_info.dart';

class ReviewListPage extends StatefulWidget {
  const ReviewListPage({super.key});

  @override
  State<ReviewListPage> createState() => _ReviewListPageState();
}

class _ReviewListPageState extends State<ReviewListPage> {
  int? orderId;
  int? storeId;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchData();
      });
    }
  }

  void _fetchData() {
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args is int) {
      storeId = args;
      context.read<ReviewProvider>().fetchStoreReviews(storeId!);
    } else if (args is Map) {
      final rawStoreId = args['storeId'];
      final rawOrderId = args['orderId'];
      if (rawStoreId != null) {
        storeId = int.tryParse(rawStoreId.toString());
      }
      if (rawOrderId != null) {
        orderId = int.tryParse(rawOrderId.toString());
      }
      if (storeId != null) {
        context.read<ReviewProvider>().fetchStoreReviews(storeId!);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // No need for immediate fetch here as didChangeDependencies will trigger it
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewProvider>(
      builder: (context, reviewProvider, child) {
        final state = reviewProvider.state;
        final reviews = state.storeReviews;

        return AppPageShell(
          title: '리뷰 전체보기',
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.errorMessage != null
                  ? Center(child: Text(state.errorMessage!, style: const TextStyle(color: Colors.red)))
                  : reviews.isEmpty
                      ? const Center(child: Text('첫 리뷰를 작성해 보세요!'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: reviews.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final review = reviews[index];
                            return ReviewCard(
                              nickname: review.customerNickname ?? '사용자 ${review.reviewId}',
                              date: '${review.createdAt.year}.${review.createdAt.month}.${review.createdAt.day}',
                              content: review.reviewContent,
                              rewardLabel: '⭐ ${(review.rating ?? 0.0).toStringAsFixed(1)}',
                              orderedMenu: ReviewMenuInfo(
                                orderId: review.orderId,
                                fullList: true,
                              ),
                              images: review.images,
                              reviewId: review.reviewId,
                              orderId: state.orderId, // use user's orderId for like API
                              isLiked: review.isLiked,
                              initialLikeCount: state.remainLikeQuota ?? 0, // Show quota, not counts
                              onTap: null,
                            );
                          },
                        ),
        );
      },
    );
  }
}
