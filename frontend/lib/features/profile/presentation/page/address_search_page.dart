import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/features/auth/data/model/user_update_request.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';

class AddressSearchPage extends StatefulWidget {
  const AddressSearchPage({super.key});

  @override
  State<AddressSearchPage> createState() => _AddressSearchPageState();
}

class _AddressSearchPageState extends State<AddressSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _searchResults = [];
  bool _hasSearched = false;

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _hasSearched = true;
      _searchResults = [
        '서울 강남구 $query 12-3',
        '서울 서초구 $query 45-6',
        '경기 성남시 분당구 $query 78-9',
        '$query 아파트 101동',
      ];
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '주소 검색',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.brand),
              ),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _performSearch(),
                decoration: InputDecoration(
                  hintText: '도로명, 지번, 건물명 검색',
                  hintStyle: const TextStyle(color: Colors.black38),
                  prefixIcon: const Icon(Icons.search, color: AppColors.brand),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear, color: Colors.black26),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchResults.clear();
                        _hasSearched = false;
                      });
                    },
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          Expanded(
            child: _hasSearched
                ? ListView.separated(
                    itemCount: _searchResults.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const Icon(Icons.location_on_outlined, color: Colors.black45),
                        title: Text(_searchResults[index], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('도로명 주소 (검색 결과)'),
                        onTap: () async {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          try {
                            await authProvider.updateCustomerProfile(
                              CustomerUpdateRequest(defaultAddress: _searchResults[index]),
                            );
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${_searchResults[index]} (으)로 주소가 설정되었습니다.')),
                              );
                              Navigator.pop(context);
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('주소 설정 실패: $e')),
                              );
                            }
                          }
                        },
                      );
                    },
                  )
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_city_rounded, size: 64, color: Colors.black12),
                        SizedBox(height: 16),
                        Text('찾으시는 주소를 검색해주세요.', style: TextStyle(color: Colors.black45, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('예) 테헤란로 212, 역삼동 718-5', style: TextStyle(color: Colors.black38)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
