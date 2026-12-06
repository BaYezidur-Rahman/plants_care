import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../../controllers/compost_controller.dart';
import '../../../data/models/compost_model.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/bangla_numbers.dart';
import '../../../widgets/botanical_background.dart';
import '../../../widgets/glass_container.dart';

class CompostView extends GetView<CompostController> {
  final bool embedded;
  const CompostView({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final content = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeaderCard(context)),
        Obx(() {
          if (controller.batches.isEmpty) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const Text('♻️', style: TextStyle(fontSize: 42)),
                      const SizedBox(height: 10),
                      Text('এখনো কোনো কম্পোস্ট ব্যাচ নেই',
                          style: AppTextStyles.titleMedium(context)),
                      const SizedBox(height: 4),
                      Text(
                        'রান্নাঘরের সবজির খোসা দিয়ে নতুন জৈব সার ব্যাচ শুরু করুন',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium(context),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _buildCompostCard(context, controller.batches[index]),
                childCount: controller.batches.length,
              ),
            ),
          );
        }),
        SliverToBoxAdapter(child: _buildGuide(context)),
        SliverToBoxAdapter(child: SizedBox(height: embedded ? 150 : 96)),
      ],
    );

    if (embedded) {
      return content;
    }

    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('কম্পোস্ট ট্র্যাকার ♻️')),
        body: content,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddBatchSheet(context),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(IconsaxPlusBold.add),
          label: const Text('নতুন ব্যাচ',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: GlassCard(
        tintColor: AppColors.soil,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.soil.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Text('♻️', style: TextStyle(fontSize: 30)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('জৈব সার তৈরি করুন',
                      style: AppTextStyles.titleLarge(context)),
                  Text(
                    'বাড়ির জৈব বর্জ্য থেকেই তৈরি করুন পুষ্টিকর কালো সোনা',
                    style: AppTextStyles.bodyMedium(context)
                        .copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            GlassPill(
              selected: true,
              onTap: () => _showAddBatchSheet(context),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: const Text(
                '+ ব্যাচ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(),
    );
  }

  Widget _buildCompostCard(BuildContext context, CompostModel batch) {
    final progress = controller.getProgress(batch);
    final daysLeft = controller.getDaysRemaining(batch);

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 14),
      tintColor: batch.isReady ? AppColors.success : AppColors.soil,
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 58,
                height: 58,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 5.5,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    batch.isReady ? AppColors.success : AppColors.soil,
                  ),
                ),
              ),
              Text(
                '${BanglaNumbers.toBangla((progress * 100).round().toString())}%',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: AppColors.textPrimaryFor(context),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(batch.name, style: AppTextStyles.titleMedium(context)),
                const SizedBox(height: 2),
                Text(
                  batch.isReady
                      ? 'ব্যবহারের জন্য প্রস্তুত! 🎉'
                      : '${BanglaNumbers.toBangla(daysLeft.toString())} দিন বাকি',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: batch.isReady
                        ? AppColors.success
                        : AppColors.textSecondaryFor(context),
                  ),
                ),
              ],
            ),
          ),
          if (!batch.isReady)
            IconButton(
              tooltip: 'প্রস্তুত চিহ্নিত করুন',
              icon: const Icon(IconsaxPlusLinear.tick_circle,
                  color: AppColors.success),
              onPressed: () => controller.markBatchReady(batch),
            ),
          IconButton(
            tooltip: 'মুছে ফেলুন',
            icon:
                const Icon(IconsaxPlusLinear.trash, color: AppColors.error, size: 20),
            onPressed: () => controller.deleteBatch(batch.id),
          ),
        ],
      ),
    );
  }

  Widget _buildGuide(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('কম্পোস্ট গাইড 📖', style: AppTextStyles.titleLarge(context)),
          const SizedBox(height: 12),
          _guideTile(
            context,
            'কি কি দিবেন? ✅',
            'শাকসবজির খোসা, ফলের অবশিষ্টাংশ, শুকনো পাতা, ব্যবহৃত চা-পাতা ও ডিমের খোসা।',
            AppColors.success,
          ),
          _guideTile(
            context,
            'কি দিবেন না? ❌',
            'মাছ-মাংস, তেলযুক্ত রান্না খাবার, প্লাস্টিক, কাঁচ, দুধ বা ডেইরি পণ্য।',
            AppColors.error,
          ),
          _guideTile(
            context,
            'টিপস 💡',
            'প্রতি ৫-৭ দিন পর পর নেড়ে দিন এবং মাটির মতো হালকা আর্দ্রতা বজায় রাখুন।',
            AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _guideTile(
      BuildContext context, String title, String desc, Color color) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      tintColor: color,
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 4),
          Text(desc, style: AppTextStyles.bodyMedium(context)),
        ],
      ),
    );
  }

  void _showAddBatchSheet(BuildContext context) {
    Get.bottomSheet(
      GlassBottomSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('নতুন কম্পোস্ট ব্যাচ ♻️',
                style: AppTextStyles.titleLarge(context)),
            const SizedBox(height: 14),
            _typeOption(context, 'রান্নাঘরের বর্জ্য (৩০ দিন)', 30),
            _typeOption(context, 'শুকনো পাতা ও বাগান (৪৫ দিন)', 45),
            _typeOption(context, 'মিক্সড ভার্মি কম্পোস্ট (৬০ দিন)', 60),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  Widget _typeOption(BuildContext context, String label, int days) {
    return ListTile(
      leading: Icon(IconsaxPlusBold.refresh_circle,
          color: AppColors.primaryFor(context)),
      title: Text(label, style: AppTextStyles.bodyLarge(context)),
      onTap: () {
        controller.addBatch(label, days);
        Get.back();
        Get.snackbar('নতুন ব্যাচ শুরু হয়েছে 🌱', label);
      },
    );
  }
}
