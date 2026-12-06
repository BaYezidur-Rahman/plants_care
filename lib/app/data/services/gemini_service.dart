import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/chat_message_model.dart';
import '../models/plant_model.dart';
import '../../utils/constants.dart';

class GeminiService {
  static const String _apiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  GenerativeModel? _model;

  bool get hasLiveApiKey =>
      _apiKey.isNotEmpty && !_apiKey.contains('placeholder');

  final String _chatSystemPrompt = '''
তুমি 'পাতা' 🍃 — বাংলাদেশ ও দক্ষিণ এশিয়ার উদ্ভিদ বিশেষজ্ঞ AI।
নিয়মগুলো:
১. ব্যবহারকারী যে ভাষায় লেখে (বাংলা/ইংরেজি), সেই ভাষায় উত্তর দাও
২. উষ্ণ, বন্ধুত্বপূর্ণ এবং উৎসাহদায়ক হও
৩. সমস্যার জৈব ও রাসায়নিক দুটো সমাধানই দাও
৪. সবসময় পরিমাণ ও সতর্কতা উল্লেখ করো
৫. বাংলাদেশের জলবায়ু ও মাটি অনুযায়ী পরামর্শ দাও
''';

  final String _plantIdSystemPrompt = '''
You are an expert botanist specializing in plants of Bangladesh and South Asia.
Analyze the image carefully and return ONLY valid JSON (no markdown, no extra text):
{
  "plantName": "English name",
  "plantNameBn": "বাংলা নাম",
  "confidence": 85,
  "description": "বাংলায় ২ বাক্যের বর্ণনা",
  "careBasics": {
    "water": "পানির প্রয়োজন",
    "sunlight": "আলোর প্রয়োজন",
    "soil": "মাটির ধরন",
    "season": "মৌসুম"
  },
  "commonProblems": ["সমস্যা ১", "সমস্যা ২"],
  "funFact": "মজার তথ্য বাংলায়",
  "isPlant": true
}
If not a plant or cannot identify: set confidence to 0, isPlant to false.
''';

  GeminiService() {
    if (hasLiveApiKey) {
      _model = GenerativeModel(
        model: AppConstants.geminiModel,
        apiKey: _apiKey,
      );
    }
  }

  Stream<String> streamChatMessage(
    String message,
    List<ChatMessageModel> history, {
    String? imageBase64,
  }) async* {
    if (hasLiveApiKey && _model != null) {
      try {
        final chat = _model!.startChat(
          history: history
              .where((m) => m.message.trim().isNotEmpty)
              .map(
                (m) => Content(
                  m.isUser ? 'user' : 'model',
                  [TextPart(m.message)],
                ),
              )
              .toList(),
        );

        final List<Part> parts = [
          TextPart('System: $_chatSystemPrompt\nUser: $message')
        ];
        if (imageBase64 != null) {
          parts.add(DataPart('image/jpeg', base64Decode(imageBase64)));
        }

        final response = chat.sendMessageStream(Content.multi(parts));
        await for (final chunk in response) {
          if (chunk.text != null) yield chunk.text!;
        }
        return;
      } catch (_) {
        // Fall through cleanly to local botanical expert
      }
    }

    // Intelligent local botanical knowledge fallback
    final reply = await _buildLocalBotanicalReply(
      message,
      hasImage: imageBase64 != null,
    );
    final words = reply.split(' ');
    for (var i = 0; i < words.length; i += 4) {
      final end = (i + 4 > words.length) ? words.length : i + 4;
      yield '${words.sublist(i, end).join(' ')} ';
      await Future.delayed(const Duration(milliseconds: 28));
    }
  }

  Future<Map<String, dynamic>> identifyPlant(Uint8List imageBytes) async {
    if (hasLiveApiKey && _model != null) {
      try {
        final content = [
          Content.multi([
            TextPart(_plantIdSystemPrompt),
            DataPart('image/jpeg', imageBytes),
          ])
        ];
        final response = await _model!.generateContent(content);
        final text = response.text ?? '{}';
        final cleanJson =
            text.replaceAll('```json', '').replaceAll('```', '').trim();
        return jsonDecode(cleanJson) as Map<String, dynamic>;
      } catch (_) {
        // Fall through to offline demo identifier
      }
    }

    // Offline botanical preview from local encyclopedia so users can still test the flow
    await Future.delayed(const Duration(milliseconds: 900));
    try {
      final raw = await rootBundle.loadString(AppConstants.plantsDataAsset);
      final list = jsonDecode(raw) as List<dynamic>;
      if (list.isNotEmpty) {
        final sample = list[imageBytes.length % list.length] as Map<String, dynamic>;
        return {
          'plantName': sample['name'] ?? 'Hibiscus',
          'plantNameBn': sample['nameBn'] ?? 'জবা',
          'confidence': 82,
          'description':
              '${sample['description'] ?? 'এটি একটি জনপ্রিয় বাগানের গাছ।'} (অফলাইন নমুনা মোড — লাইভ AI বিশ্লেষণের জন্য GEMINI_API_KEY যুক্ত করুন)',
          'careBasics': {
            'water': sample['waterFrequency'] ?? '২ দিনে ১ বার',
            'sunlight': sample['sunlightRequirement'] ?? 'পূর্ণ রোদ',
            'soil': sample['soilType'] ?? 'দোআঁশ মাটি',
            'season': sample['bestSeason'] ?? 'বারোমাসি',
          },
          'commonProblems': ['পাতা হলুদ হয়ে যাওয়া', 'জাবপোকার আক্রমণ'],
          'funFact': sample['funFact'] ?? 'সঠিক রোদ ও জৈব সারে গাছ দ্রুত সতেজ হয়।',
          'isPlant': true,
        };
      }
    } catch (_) {}

    return {'confidence': 0, 'isPlant': false};
  }

  Future<String> analyzeDisease(Uint8List imageBytes, String plantName) async {
    if (hasLiveApiKey && _model != null) {
      try {
        final prompt = '''
Identify any diseases or pest problems for this $plantName.
Provide the response in Bengali as 'পাতা' AI.
Include: 1. Problem name 2. Severity 3. Organic solution 4. Chemical solution 5. Prevention tips.
''';
        final content = [
          Content.multi([
            TextPart(prompt),
            DataPart('image/jpeg', imageBytes),
          ])
        ];
        final response = await _model!.generateContent(content);
        return response.text ?? 'দুঃখিত, কোনো সমস্যা শনাক্ত করা যায়নি।';
      } catch (_) {}
    }

    return '''🌿 $plantName এর সাধারণ স্বাস্থ্য পরামর্শ:
১. পাতার নিচে সাদা বা কালো পোকা আছে কি না পরীক্ষা করুন।
২. জৈব সমাধান: ১ লিটার পানিতে ১ চা চামচ নিম তেল ও আধা চা চামচ তরল সাবান মিশিয়ে বিকেলে স্প্রে করুন।
৩. গোড়ায় পানি জমতে দেবেন না — শিকড় পচা রোধে টবের ড্রেনেজ ছিদ্র পরিষ্কার রাখুন।''';
  }

  Future<String> generateRoutineJSON(List<PlantModel> plants) async {
    final plantList =
        plants.map((p) => '${p.nameBn} (${p.waterFrequency})').join(', ');
    if (hasLiveApiKey && _model != null) {
      final prompt =
          'Create a weekly care routine for these plants: $plantList. Return in Bengali.';
      final response = await _model!.generateContent([Content.text(prompt)]);
      return response.text ?? '';
    }
    return 'আপনার গাছগুলোর ($plantList) জন্য সকাল ৮টায় পানি দেওয়া ও সপ্তাহে ১ বার জৈব সার প্রয়োগের রুটিন তৈরি করা হয়েছে।';
  }

  Future<String> _buildLocalBotanicalReply(String query,
      {bool hasImage = false}) async {
    final q = query.toLowerCase();

    // Try matching local plants.json
    try {
      final rawPlants = await rootBundle.loadString(AppConstants.plantsDataAsset);
      final plants = jsonDecode(rawPlants) as List<dynamic>;
      for (final item in plants) {
        final p = item as Map<String, dynamic>;
        final nameBn = (p['nameBn'] ?? '').toString();
        final nameEn = (p['name'] ?? '').toString().toLowerCase();
        if ((nameBn.isNotEmpty && query.contains(nameBn)) ||
            (nameEn.isNotEmpty && q.contains(nameEn))) {
          return '🌿 **$nameBn (${p['name']})** এর যত্নের নির্দেশিকা:\n\n'
              '💧 **পানি:** ${p['waterFrequency']}\n'
              '☀️ **রোদ:** ${p['sunlightRequirement']}\n'
              '🌱 **মাটি:** ${p['soilType']}\n'
              '📅 **সেরা মৌসুম:** ${p['bestSeason']}\n\n'
              '📋 **বিশেষ যত্ন:** ${p['careInstructions']}\n'
              '💡 **জানেন কি?** ${p['funFact']}';
        }
      }
    } catch (_) {}

    if (query.contains('হলুদ') || q.contains('yellow')) {
      return '🍃 **পাতা হলুদ হয়ে যাওয়ার মূল কারণ ও সমাধান:**\n\n'
          '১. **অতিরিক্ত পানি:** টবের মাটি ভেজা থাকলে ২-৩ দিন পানি দেওয়া বন্ধ রাখুন ও ড্রেনেজ ছিদ্র চেক করুন।\n'
          '২. **নাইট্রোজেন/আয়রনের ঘাটতি:** ১৫ দিন পরপর জৈব কম্পোস্ট বা কলার খোসা ভেজানো পানি দিন।\n'
          '৩. **আলোর অভাব:** গাছটিকে সকালের নরম রোদে রাখুন।\n'
          '⚠️ **সতর্কতা:** কড়া দুপুরের রোদে কখনো গাছে পানি বা সার দেবেন না।';
    }

    if (query.contains('পোকা') ||
        query.contains('কীটনাশক') ||
        query.contains('নিম') ||
        q.contains('pest')) {
      return '🛡️ **জৈব কীটনাশক (নিম তেল স্প্রে):**\n\n'
          '• ১ লিটার কুসুম গরম পানিতে ১ চা চামচ খাঁটি নিম তেল + আধা চা চামচ তরল সাবান ভালোভাবে মেশান।\n'
          '• সপ্তাহে ২ বার বিকেলে (রোদ পড়ে গেলে) পাতার উপরে ও নিচে স্প্রে করুন।\n'
          '• আক্রমণ খুব বেশি হলে আক্রান্ত ডাল ছাঁটাই করে দূরে ফেলুন।\n'
          '⚠️ **সতর্কতা:** তীব্র রোদে স্প্রে করলে পাতা পুড়ে যেতে পারে।';
    }

    if (query.contains('সার') ||
        query.contains('কম্পোস্ট') ||
        q.contains('fertilizer')) {
      return '🌱 **ঘরোয়া সেরা জৈব সার:**\n\n'
          '১. **কলার খোসার তরল সার:** ৩টি কলার খোসা ১ লিটার পানিতে ৪৮ ঘণ্টা ভিজিয়ে ছেঁকে গোড়ায় দিন (পটাশিয়ামে ভরপুর)।\n'
          '২. **ডিমের খোসার গুঁড়ো:** শুকিয়ে গুঁড়ো করে মাটিতে মেশান (ক্যালসিয়ামের জন্য)।\n'
          '৩. **ভার্মি কম্পোস্ট / গোবর সার:** মাসে একবার টবের উপরের মাটি আলগা করে ২ মুঠো দিন।';
    }

    if (hasImage) {
      return '📸 ছবিটি পেয়েছি! অফলাইন মোডে আমি সাধারণ পরামর্শ দিতে পারি:\n\n'
          '• পাতায় দাগ বা সাদা পোকা দেখলে ১ লিটার পানিতে ১ চা চামচ নিম তেল মিশিয়ে বিকেলে স্প্রে করুন।\n'
          '• মাটির উপরের ১ ইঞ্চি শুকনো হলে তবেই পানি দিন।\n'
          '• লাইভ Gemini AI দিয়ে নিখুঁত ছবি বিশ্লেষণের জন্য বিল্ডের সময় `GEMINI_API_KEY` সেট করুন।';
    }

    return '🍃 নমস্কার! আমি **পাতা** — আপনার বাগানের যত্ন সহায়ক।\n\n'
        'আপনি আমাকে যেকোনো গাছের নাম (যেমন: **আম, টমেটো, গোলাপ, জবা, তুলসী**), পাতা হলুদ হওয়া, জৈব সার বা পোকা দমন নিয়ে প্রশ্ন করতে পারেন!\n\n'
        '💧 আজকের টিপস: সকাল বা বিকেলে গাছের গোড়ায় পানি দিন এবং সপ্তাহে একবার পাতার নিচে পরীক্ষা করুন।';
  }
}
