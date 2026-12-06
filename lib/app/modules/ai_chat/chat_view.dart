import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../../controllers/ai_controller.dart';
import '../../data/models/chat_message_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/botanical_background.dart';
import '../../widgets/glass_container.dart';

class AiChatScreen extends GetView<AiController> {
  const AiChatScreen({super.key});

  static const List<String> _quickPrompts = [
    'পাতা হলুদ হয়ে যাচ্ছে কেন?',
    'জৈব কীটনাশক কীভাবে বানাবো?',
    'টমেটো গাছের যত্ন কীভাবে নেবো?',
    'ঘরোয়া জৈব সার তৈরি করার নিয়ম',
  ];

  @override
  Widget build(BuildContext context) {
    return BotanicalGlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('পাতা 🍃 AI'),
              const SizedBox(width: 8),
              GlassPill(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                tintColor: controller.isLiveGemini
                    ? AppColors.success
                    : AppColors.leafJade,
                child: Text(
                  controller.isLiveGemini ? 'লাইভ' : 'স্মার্ট গাইড',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: controller.isLiveGemini
                        ? AppColors.success
                        : AppColors.leafJade,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'চ্যাট মুছুন',
              icon: const Icon(IconsaxPlusLinear.trash),
              onPressed: () {
                if (controller.messages.isEmpty) return;
                Get.defaultDialog(
                  title: 'চ্যাট মুছুন',
                  middleText: 'সব কথোপকথন মুছে ফেলতে চান?',
                  textConfirm: 'মুছুন',
                  textCancel: 'বাতিল',
                  confirmTextColor: Colors.white,
                  buttonColor: AppColors.error,
                  onConfirm: () {
                    controller.clearHistory();
                    Get.back();
                  },
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Obx(() {
                if (controller.messages.isEmpty) {
                  return _buildEmptyChat(context);
                }
                return ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) =>
                      _buildChatBubble(context, controller.messages[index]),
                );
              }),
            ),
            _buildInputArea(context),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyChat(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(26),
          borderRadius: 30,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.leafGlowGradient,
                ),
                child: const Center(
                  child: Text('🍃', style: TextStyle(fontSize: 42)),
                ),
              ),
              const SizedBox(height: 16),
              Text('আমি "পাতা" — উদ্ভিদ বিশেষজ্ঞ AI',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleLarge(context)),
              const SizedBox(height: 6),
              Text(
                'গাছের রোগবালাই, জৈব সার, পানি দেওয়ার নিয়ম বা যেকোনো গাছ নিয়ে প্রশ্ন করুন',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(context),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _quickPrompts.map((prompt) {
                  return GlassPill(
                    onTap: () => controller.sendMessage(prompt),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 13, vertical: 8),
                    child: Text(
                      prompt,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryFor(context),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
      ),
    );
  }

  Widget _buildChatBubble(BuildContext context, ChatMessageModel msg) {
    final isUser = msg.isUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (msg.imageBase64 != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.memory(
                  base64Decode(msg.imageBase64!),
                  width: 190,
                  height: 190,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.82),
            decoration: BoxDecoration(
              gradient: isUser
                  ? AppColors.primaryGradient
                  : LinearGradient(
                      colors: [
                        AppColors.glassFillTop(isDark),
                        AppColors.glassFillBottom(isDark),
                      ],
                    ),
              border: Border.all(
                color: isUser
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppColors.glassBorder(isDark),
              ),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(22),
                topRight: const Radius.circular(22),
                bottomLeft: Radius.circular(isUser ? 22 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 22),
              ),
            ),
            child: msg.message.isEmpty
                ? const SizedBox(
                    width: 24,
                    height: 16,
                    child: Center(
                      child: LinearProgressIndicator(minHeight: 3),
                    ),
                  )
                : SelectableText(
                    msg.message,
                    style: AppTextStyles.bodyLarge(context).copyWith(
                      color: isUser
                          ? Colors.white
                          : AppColors.textPrimaryFor(context),
                      height: 1.55,
                    ),
                  ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 240.ms).slideY(begin: 0.04);
  }

  Widget _buildInputArea(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            14,
            10,
            14,
            MediaQuery.of(context).padding.bottom + 14,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0E2418).withValues(alpha: 0.82)
                : Colors.white.withValues(alpha: 0.82),
            border: Border(
              top: BorderSide(color: AppColors.glassBorder(isDark)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => controller.selectedImageBase64.value != null
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.memory(
                                  base64Decode(
                                      controller.selectedImageBase64.value!),
                                  height: 76,
                                  width: 76,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () =>
                                      controller.selectedImageBase64.value = null,
                                  child: const CircleAvatar(
                                    radius: 10,
                                    backgroundColor: AppColors.error,
                                    child: Icon(Icons.close,
                                        size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Row(
                children: [
                  GlassPill(
                    onTap: controller.pickImage,
                    padding: const EdgeInsets.all(11),
                    child: Icon(
                      IconsaxPlusLinear.gallery_add,
                      size: 20,
                      color: AppColors.primaryFor(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: controller.textController,
                      maxLines: 3,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (val) => controller.sendMessage(val),
                      decoration: const InputDecoration(
                        hintText: 'গাছ নিয়ে যেকোনো প্রশ্ন লিখুন...',
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Obx(
                    () => controller.isLoading.value
                        ? const SizedBox(
                            width: 44,
                            height: 44,
                            child: Padding(
                              padding: EdgeInsets.all(10),
                              child: CircularProgressIndicator(strokeWidth: 2.2),
                            ),
                          )
                        : GestureDetector(
                            onTap: () => controller
                                .sendMessage(controller.textController.text),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                              ),
                              child: const Icon(
                                IconsaxPlusBold.send_1,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
