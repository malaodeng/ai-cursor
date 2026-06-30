import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/settings.dart';

/// 调用阿里云百炼（DashScope）OpenAI 兼容接口生成招生文案。
class AiService {
  static const _endpoint =
      'https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions';

  static Future<String> generate(String prompt) async {
    final key = await Settings.getApiKey();
    if (key.isEmpty) {
      throw const AiException('还没填写 API Key，请到“设置”页填写阿里云百炼的 Key。');
    }
    final model = await Settings.getModel();

    final resp = await http
        .post(
          Uri.parse(_endpoint),
          headers: {
            'Authorization': 'Bearer $key',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': model,
            'messages': [
              {
                'role': 'system',
                'content':
                    '你是教培机构的招生文案专家，擅长写吸引家长的、真实不夸大、符合广告法的招生内容。'
                        '不得使用“最好、第一、保证、包过”等违规绝对化用语。'
              },
              {'role': 'user', 'content': prompt},
            ],
            'temperature': 0.8,
          }),
        )
        .timeout(const Duration(seconds: 60));

    if (resp.statusCode != 200) {
      final body = utf8.decode(resp.bodyBytes);
      throw AiException(_friendlyError(resp.statusCode, body));
    }
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    final content =
        data['choices']?[0]?['message']?['content'] as String?;
    if (content == null || content.trim().isEmpty) {
      throw const AiException('生成结果为空，请重试或更换文案类型。');
    }
    return content.trim();
  }

  static String _friendlyError(int code, String body) {
    if (code == 401) return 'API Key 无效，请到设置页检查是否填错或已过期。';
    if (code == 429) return '调用太频繁或额度用完，请稍后再试。';
    return '生成失败（$code）。$body';
  }
}

class AiException implements Exception {
  final String message;
  const AiException(this.message);
  @override
  String toString() => message;
}
