import 'dart:ui';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/garden_controller.dart';
import '../../../data/models/plant_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/glass_container.dart';

class AddPlantBottomSheet extends StatefulWidget {
  final PlantModel? existingPlant;
  const AddPlantBottomSheet({super.key, this.existingPlant});

  @override
  State<AddPlantBottomSheet> createState() => _AddPlantBottomSheetState();
}

class _AddPlantBottomSheetState extends State<AddPlantBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.find<GardenController>();
  final _confettiController =
      ConfettiController(duration: const Duration(seconds: 2));

  late final TextEditingController _nameController;
  late final TextEditingController _nicknameController;
  late final TextEditingController _notesController;

  late String _selectedCategory;
  late String _selectedLocation;
  late String _selectedWaterFreq;
  late String _selectedSunlight;
  late DateTime _selectedDate;
  String? _photoPath;
  bool _isSaving = false;

  bool get _isEditing => widget.existingPlant != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPlant;
    _nameController = TextEditingController(text: p?.nameBn ?? '');
    _nicknameController = TextEditingController(text: p?.nicknameBn ?? '');
    _notesController = TextEditingController(text: p?.notes ?? '');
    _selectedCategory = p?.category ?? 'ফুলের গাছ';
    _selectedLocation = p?.location ?? 'বারান্দা';
    _selectedWaterFreq = p?.waterFrequency ?? '২দিনে';
    _selectedSunlight = p?.sunlightNeed ?? 'আংশিক ছায়া';
    _selectedDate = p?.datePlanted ?? DateTime.now();
    _photoPath = p?.photoPath;
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _nameController.dispose();
    _nicknameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: source, imageQuality: 70);
      if (image != null && mounted) {
        setState(() => _photoPath = image.path);
      }
    } catch (_) {
      Get.snackbar('ত্রুটি', 'ছবি নির্বাচন করা যায়নি');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final nick =
        _nicknameController.text.trim().isEmpty ? name : _nicknameController.text.trim();
    final notes = _notesController.text.trim();

    if (_isEditing) {
      final updated = widget.existingPlant!.copyWith(
        name: name,
        nameBn: name,
        nickname: nick,
        nicknameBn: nick,
        category: _selectedCategory,
        location: _selectedLocation,
        datePlanted: _selectedDate,
        waterFrequency: _selectedWaterFreq,
        sunlightNeed: _selectedSunlight,
        photoPath: _photoPath,
        notes: notes.isEmpty ? null : notes,
      );
      await controller.updatePlant(updated);
      if (mounted) {
        Navigator.of(context).pop(updated);
        Get.snackbar('আপডেট সম্পন্ন 🌿', '"${updated.nameBn}" এর তথ্য সংরক্ষিত হয়েছে');
      }
    } else {
      final newPlant = PlantModel(
        name: name,
        nameBn: name,
        nickname: nick,
        nicknameBn: nick,
        category: _selectedCategory,
        location: _selectedLocation,
        datePlanted: _selectedDate,
        waterFrequency: _selectedWaterFreq,
        sunlightNeed: _selectedSunlight,
        photoPath: _photoPath,
        notes: notes.isEmpty ? null : notes,
        healthScore: 95,
        isFavorite: false,
      );

      await controller.addPlant(newPlant);
      _confettiController.play();
      await Future.delayed(const Duration(milliseconds: 700));

      if (mounted) {
        Navigator.of(context).pop(newPlant);
        Get.snackbar(
          'সফল! 🌱',
          'আপনার নতুন বন্ধু "${newPlant.nameBn}" বাগানে যুক্ত হয়েছে',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        DraggableScrollableSheet(
          initialChildSize: 0.86,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(32)),
                    gradient: LinearGradient(
                      colors: isDark
                          ? [
                              const Color(0xFF132D1F).withValues(alpha: 0.96),
                              const Color(0xFF0A1B12).withValues(alpha: 0.98),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.95),
                              const Color(0xFFEBF9F0).withValues(alpha: 0.97),
                            ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    border: Border(
                      top: BorderSide(color: AppColors.glassBorder(isDark)),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: EdgeInsets.fromLTRB(
                        24,
                        16,
                        24,
                        MediaQuery.of(context).viewInsets.bottom + 32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 44,
                              height: 4.5,
                              decoration: BoxDecoration(
                                color: AppColors.textHintFor(context)
                                    .withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _isEditing
                                ? 'গাছের তথ্য সংশোধন 🌿'
                                : 'নতুন গাছ যোগ করুন 🌱',
                            style: AppTextStyles.displayMedium(context)
                                .copyWith(fontSize: 21),
                          ),
                          const SizedBox(height: 20),

                          // Photo Picker
                          Center(
                            child: GestureDetector(
                              onTap: _showImageSourceActionSheet,
                              child: SizedBox(
                                width: 112,
                                height: 112,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: PlantPhotoBox(
                                        photoPath: _photoPath,
                                        category: _selectedCategory,
                                        emojiSize: 48,
                                        borderRadius: BorderRadius.circular(56),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: AppColors.primaryGradient,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 2),
                                        ),
                                        child: const Icon(
                                          IconsaxPlusBold.camera,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          TextFormField(
                            controller: _nameController,
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? 'গাছের নাম দিন'
                                    : null,
                            decoration: const InputDecoration(
                              labelText: 'গাছের নাম (যেমন: বেলী ফুল)',
                              prefixIcon: Icon(IconsaxPlusLinear.tree),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _nicknameController,
                            decoration: const InputDecoration(
                              labelText: 'ডাকনাম (ঐচ্ছিক)',
                              prefixIcon: Icon(IconsaxPlusLinear.edit),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'বিশেষ নোট (ঐচ্ছিক)',
                              prefixIcon: Icon(IconsaxPlusLinear.note_text),
                            ),
                          ),
                          const SizedBox(height: 22),

                          _sectionLabel(context, 'ক্যাটাগরি'),
                          _buildPillOptions(
                            context,
                            ['ফলের গাছ', 'সবজি', 'ফুলের গাছ', 'ভেষজ', 'অন্যান্য'],
                            _selectedCategory,
                            (val) => setState(() => _selectedCategory = val),
                          ),
                          const SizedBox(height: 18),

                          _sectionLabel(context, 'অবস্থান'),
                          _buildPillOptions(
                            context,
                            ['ইনডোর', 'বারান্দা', 'ছাদ', 'বাগান'],
                            _selectedLocation,
                            (val) => setState(() => _selectedLocation = val),
                          ),
                          const SizedBox(height: 18),

                          _sectionLabel(context, 'রোপণের তারিখ'),
                          _buildDatePicker(context),
                          const SizedBox(height: 18),

                          _sectionLabel(context, 'পানি দেওয়ার সময়সূচি'),
                          _buildPillOptions(
                            context,
                            ['প্রতিদিন', '২দিনে', 'সপ্তাহে', 'প্রয়োজনে'],
                            _selectedWaterFreq,
                            (val) => setState(() => _selectedWaterFreq = val),
                          ),
                          const SizedBox(height: 18),

                          _sectionLabel(context, 'সূর্যালোক'),
                          _buildPillOptions(
                            context,
                            ['পূর্ণ রোদ', 'আংশিক ছায়া', 'ছায়া'],
                            _selectedSunlight,
                            (val) => setState(() => _selectedSunlight = val),
                          ),
                          const SizedBox(height: 28),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _save,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    )
                                  : Text(
                                      _isEditing
                                          ? 'পরিবর্তন সংরক্ষণ করুন'
                                          : 'বাগানে সংরক্ষণ করুন 🌿',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [
            AppColors.leafEmerald,
            AppColors.leafSprout,
            AppColors.leafSunlit,
            AppColors.water,
          ],
        ),
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(label, style: AppTextStyles.titleMedium(context)),
    );
  }

  Widget _buildPillOptions(
    BuildContext context,
    List<String> options,
    String currentValue,
    ValueChanged<String> onSelected,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final selected = currentValue == opt;
        return GlassPill(
          selected: selected,
          onTap: () => onSelected(opt),
          child: Text(
            opt,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color:
                  selected ? Colors.white : AppColors.textPrimaryFor(context),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return GlassCard(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (date != null) setState(() => _selectedDate = date);
      },
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 18,
      child: Row(
        children: [
          Icon(IconsaxPlusLinear.calendar, color: AppColors.primaryFor(context)),
          const SizedBox(width: 12),
          Text(
            DateHelpers.banglaDate(_selectedDate),
            style: AppTextStyles.bodyLarge(context),
          ),
        ],
      ),
    );
  }

  void _showImageSourceActionSheet() {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(IconsaxPlusLinear.camera,
                  color: AppColors.primaryFor(context)),
              title: const Text('ক্যামেরা দিয়ে ছবি তুলুন'),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(IconsaxPlusLinear.gallery,
                  color: AppColors.primaryFor(context)),
              title: const Text('গ্যালারি থেকে নিন'),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}
