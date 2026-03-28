import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/premium_alert_dialog.dart';
import '../provider/store_provider.dart';
import '../../data/model/store_model.dart';

class BusinessMenuEditPage extends StatefulWidget {
  final int storeId;
  final MenuInfo? menu;

  const BusinessMenuEditPage({
    super.key,
    required this.storeId,
    this.menu,
  });

  @override
  State<BusinessMenuEditPage> createState() => _BusinessMenuEditPageState();
}

class _BusinessMenuEditPageState extends State<BusinessMenuEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  String? _imageUrl;
  File? _selectedImage;
  String _status = 'SALE';
  bool _isUploading = false;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.menu?.menuName ?? '');
    _priceController = TextEditingController(text: widget.menu?.price.toString() ?? '');
    _imageUrl = widget.menu?.menuImage;
    _status = widget.menu?.menuStatus ?? 'SALE';

    // API 3: 메뉴 단건 조회 (최신 데이터 확보)
    if (widget.menu != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final freshMenu = await context.read<StoreProvider>().fetchMenuDetail(widget.storeId, widget.menu!.menuId);
        if (freshMenu != null && mounted) {
          setState(() {
            _nameController.text = freshMenu.menuName;
            _priceController.text = freshMenu.price.toString();
            _imageUrl = freshMenu.menuImage;
            _status = freshMenu.menuStatus;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _saveMenu() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      String? finalImageUrl = _imageUrl;

      // 새 이미지가 선택된 경우 업로드
      if (_selectedImage != null) {
        setState(() => _isUploading = true);
        finalImageUrl = await context.read<StoreProvider>().uploadMenuImage(_selectedImage!.path);
        setState(() => _isUploading = false);

        if (finalImageUrl == null) {
          if (mounted) {
            showDialog(
              context: context,
            builder: (context) => PremiumAlertDialog(
                title: '업로드 실패',
                message: '이미지 업로드 중 오류가 발생했습니다.',
              ),
            );
          }
          setState(() => _isSaving = false);
          return;
        }
      }

      final name = _nameController.text;
      final price = int.parse(_priceController.text);

      bool success;
      if (widget.menu == null) {
        success = await context.read<StoreProvider>().createMenu(
          widget.storeId,
          name,
          price,
          finalImageUrl,
        );
      } else {
        // API 4: 메뉴 수정
        success = await context.read<StoreProvider>().updateMenu(
          widget.storeId,
          widget.menu!.menuId,
          name,
          price,
          finalImageUrl,
        );
        
        // API 5: 메뉴 상태 변경 (상태가 변경되었을 경우에만 호출하거나 항상 전송)
        if (success) {
          await context.read<StoreProvider>().updateMenuStatus(
            widget.storeId,
            widget.menu!.menuId,
            _status,
          );
        }
      }

      if (success && mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
        showDialog(
          context: context,
          builder: (context) => PremiumAlertDialog(
            title: '저장 실패',
            message: widget.menu == null ? '메뉴 등록에 실패했습니다.' : '메뉴 수정에 실패했습니다.',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => PremiumAlertDialog(
            title: '오류 발생',
            message: e.toString(),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.menu != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? '메뉴 수정' : '신규 메뉴 등록'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 이미지 섹션
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppColors.border, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: _selectedImage != null
                              ? Image.file(_selectedImage!, fit: BoxFit.cover)
                              : (_imageUrl != null && _imageUrl!.isNotEmpty
                                  ? Image.network(_imageUrl!, fit: BoxFit.cover)
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_photo_alternate_outlined, size: 36, color: AppColors.brand.withOpacity(0.4)),
                                        const SizedBox(height: 8),
                                        const Text('사진 추가', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                                      ],
                                    )),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),

                  // 입력 섹션
                  _buildInputLabel('메뉴 이름'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _nameController,
                    hintText: '메뉴 이름을 입력하세요',
                    validator: (value) => (value == null || value.isEmpty) ? '이름을 입력해주세요' : null,
                  ),
                  const SizedBox(height: 32),

                  _buildInputLabel('가격 (₩)'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _priceController,
                    hintText: '가격을 입력하세요',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return '가격을 입력해주세요';
                      if (int.tryParse(value) == null) return '숫자만 입력 가능합니다';
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  if (isEdit) ...[
                    _buildInputLabel('판매 상태'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: _inputDecoration('상태 선택'),
                      items: const [
                        DropdownMenuItem(value: 'SALE', child: Text('판매중')),
                        DropdownMenuItem(value: 'SOLDOUT', child: Text('품절')),
                        DropdownMenuItem(value: 'STOP', child: Text('비활성')),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _status = value);
                      },
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          if (_isSaving || _isUploading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Card(
                  elevation: 8,
                  shape: CircleBorder(),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: (_isSaving || _isUploading) ? null : _saveMenu,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.brand,
            minimumSize: const Size.fromHeight(60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            elevation: 2,
          ),
          child: Text(
            isEdit ? '정보 수정하기' : '신규 메뉴 등록하기',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 15,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontWeight: FontWeight.w600),
      decoration: _inputDecoration(hintText),
      validator: validator,
    );
  }

  InputDecoration _inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.normal),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.brand, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
