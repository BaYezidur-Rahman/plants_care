import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import '../data/models/chat_message_model.dart';
import '../data/services/gemini_service.dart';
import '../utils/hive_boxes.dart';
import 'gamification_controller.dart';

class AiController extends GetxController {
  final GeminiService _geminiService = GeminiService();
  late Box<ChatMessageModel> _chatBox;

  final textController = TextEditingController();
  final scrollController = ScrollController();

  final messages = <ChatMessageModel>[].obs;
  final isLoading = false.obs;
  final selectedImageBase64 = Rx<String?>(null);

  bool get isLiveGemini => _geminiService.hasLiveApiKey;

  @override
  void onInit() {
    super.onInit();
    _chatBox = Hive.box<ChatMessageModel>(HiveBoxes.chats);
    _loadMessages();
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _loadMessages() {
    messages.assignAll(
      _chatBox.values.toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp)),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 80), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final image =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 55);
      if (image != null) {
        final bytes = await image.readAsBytes();
        selectedImageBase64.value = base64Encode(bytes);
      }
    } catch (_) {
      Get.snackbar('ত্রুটি', 'ছবি নির্বাচন করা যায়নি');
    }
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty && selectedImageBase64.value == null) return;
    if (isLoading.value) return;

    final userMessage = ChatMessageModel(
      message: trimmed.isEmpty ? 'এই গাছের ছবিটি বিশ্লেষণ করুন' : trimmed,
      isUser: true,
      timestamp: DateTime.now(),
      imageBase64: selectedImageBase64.value,
    );

    messages.add(userMessage);
    await _chatBox.add(userMessage);
    textController.clear();
    _scrollToBottom();

    final currentText = userMessage.message;
    final currentImage = selectedImageBase64.value;
    selectedImageBase64.value = null;

    isLoading.value = true;

    try {
      String fullResponse = '';
      final aiMsgPlaceholder = ChatMessageModel(
        message: '',
        isUser: false,
        timestamp: DateTime.now(),
      );
      messages.add(aiMsgPlaceholder);
      final placeholderIndex = messages.length - 1;

      final stream = _geminiService.streamChatMessage(
        currentText,
        messages.sublist(0, messages.length - 1),
        imageBase64: currentImage,
      );

      await for (final chunk in stream) {
        fullResponse += chunk;
        messages[placeholderIndex] =
            aiMsgPlaceholder.copyWith(message: fullResponse.trim());
        messages.refresh();
        _scrollToBottom();
      }

      if (fullResponse.trim().isEmpty) {
        messages[placeholderIndex] = aiMsgPlaceholder.copyWith(
          message: 'দুঃখিত, এই মুহূর্তে উত্তর তৈরি করা যায়নি। আবার চেষ্টা করুন।',
        );
      }

      await _chatBox.add(messages[placeholderIndex]);
      if (Get.isRegistered<GamificationController>()) {
        Get.find<GamificationController>().onAIChatUsed();
      }
    } catch (_) {
      Get.snackbar('ত্রুটি', 'AI এর সাথে যোগাযোগ করা যাচ্ছে না');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> clearHistory() async {
    await _chatBox.clear();
    messages.clear();
  }
}

extension ChatMessageExtension on ChatMessageModel {
  ChatMessageModel copyWith({String? message}) {
    return ChatMessageModel(
      message: message ?? this.message,
      isUser: isUser,
      timestamp: timestamp,
      imageBase64: imageBase64,
    );
  }
}
