import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';
import 'package:provider/provider.dart';
import '../provider/review_provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';
import 'package:intl/intl.dart';

class ReviewWritePage extends StatefulWidget {
  const ReviewWritePage({super.key});

  @override
  State<ReviewWritePage> createState() => _ReviewWritePageState();
}

class _ReviewWritePageState extends State<ReviewWritePage> {
  int _rating = 5;
  final TextEditingController _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _selectedImages = [];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    return DateFormat('MM.dd HH:mm').format(dt);
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        // 이미 5장이 넘지 않도록 제한하며 추가
        final remaining = 5 - _selectedImages.length;
        _selectedImages.addAll(images.take(remaining));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final orderId = args['orderId'] as int;
    final storeName = args['storeName'] as String;
    final createdAt = args['createdAt'] as DateTime;
    final rewardAmount = args['rewardAmount'] as int;

    return AppPageShell(
      title: '리뷰 작성',
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Consumer<ReviewProvider>(
          builder: (context, reviewProvider, child) {
            return CommonButton(
              label: reviewProvider.state.isLoading ? '처리 중...' : '리뷰 작성 완료',
              onPressed: reviewProvider.state.isLoading 
                ? null 
                : () async {
                    if (_contentController.text.trim().isEmpty) {
                      return;
                    }

                    // 이미지 업로드 로직
                    List<String> uploadedUrls = [];
                    for (var xFile in _selectedImages) {
                      final url = await reviewProvider.uploadFile(xFile); // xFile.path 대신 xFile 전달
                      if (url != null) {
                        uploadedUrls.add(url);
                      }
                    }

                    final success = await reviewProvider.submitReview(
                      orderId: orderId,
                      content: _contentController.text.trim(),
                      rating: _rating,
                      imageUrls: uploadedUrls,
                    );
                    if (success) {
                      if (mounted) {
                        // 주문 내역 새로고침 (리뷰 작성 버튼 숨기기 위함)
                        context.read<OrderProvider>().fetchMyOrders();
                        Navigator.pushReplacementNamed(context, AppRoutes.reviewProof);
                      }
                    }
                  },
            );
          },
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('리뷰 미션 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('주문: $storeName · ${_formatDateTime(createdAt)}'),
                const SizedBox(height: 6),
                if (args['reviewContractAgreed'] == true)
                  Text('작성 완료 시 +${rewardAmount}원 적립 예정')
                else
                  const Text('리뷰 이벤트 미참여 (리워드 적립 대상 제외)', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '별점',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _rating = index + 1;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    index < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.amber,
                    size: 38,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('사진 첨부', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 96,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // 사진 추가 버튼
                      InkWell(
                        onTap: _pickImages,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 96,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_outlined, size: 28, color: Colors.black54),
                                SizedBox(height: 4),
                                Text('사진 추가', style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // 선택된 이미지들
                      ...List.generate(_selectedImages.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: kIsWeb
                                    ? Image.network(
                                        _selectedImages[index].path,
                                        width: 96,
                                        height: 96,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.file(
                                        File(_selectedImages[index].path),
                                        width: 96,
                                        height: 96,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '최대 5장까지 가능합니다 (${_selectedImages.length}/5)',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CommonTextField(
            label: '리뷰 내용',
            hintText: '맛, 양, 배달상태를 자유롭게 남겨주세요',
            maxLines: 6,
            controller: _contentController,
          ),
        ],
      ),
    );
  }
}
