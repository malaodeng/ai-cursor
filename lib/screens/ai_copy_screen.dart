import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/ai_service.dart';
import '../data/settings.dart';

class AiCopyScreen extends StatefulWidget {
  const AiCopyScreen({super.key});

  @override
  State<AiCopyScreen> createState() => _AiCopyScreenState();
}

class _AiCopyScreenState extends State<AiCopyScreen> {
  final _topic = TextEditingController();
  String _scene = '朋友圈招生';
  bool _loading = false;
  String _result = '';

  static const _scenes = {
    '朋友圈招生': '写一条吸引家长的朋友圈招生文案，控制在120字内，带适当emoji和1个行动号召。主题：',
    '招生海报文案': '写一段招生海报用的文案，包含主标题(8字内)、副标题、3个课程亮点、报名引导。主题：',
    '家长群话术': '写一段发在家长群的招生话术，亲切不硬广，引导家长了解或报名体验课。主题：',
    '短视频脚本': '写一个30秒招生短视频口播脚本，开头3秒抓人，结尾引导扫码报名。主题：',
    '电话回访话术': '写一段给意向家长打电话的回访话术，礼貌专业，引导到店体验。主题：',
  };

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final orgName = await Settings.getOrgName();
    final topic = _topic.text.trim();
    if (topic.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请先填写主题，如：暑期少儿美术体验课')));
      return;
    }
    setState(() {
      _loading = true;
      _result = '';
    });
    try {
      final prefix = orgName.isEmpty ? '' : '机构名称：$orgName。';
      final prompt = '$prefix${_scenes[_scene]}$topic';
      final out = await AiService.generate(prompt);
      if (!mounted) return;
      setState(() => _result = out);
    } catch (e) {
      if (!mounted) return;
      setState(() => _result = '');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI 招生文案')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('选择文案类型',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _scenes.keys
                .map((s) => ChoiceChip(
                      label: Text(s),
                      selected: _scene == s,
                      onSelected: (_) => setState(() => _scene = s),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text('主题 / 课程',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _topic,
            decoration:
                const InputDecoration(hintText: '如：暑期少儿美术体验课，限20个名额'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _loading ? null : _generate,
            icon: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.auto_awesome),
            label: Text(_loading ? '生成中...' : '一键生成文案'),
          ),
          const SizedBox(height: 20),
          if (_result.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SelectableText(_result,
                        style: const TextStyle(height: 1.6, fontSize: 15)),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: _result));
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('已复制')));
                          },
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('复制'),
                        ),
                        TextButton.icon(
                          onPressed: _loading ? null : _generate,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('换一个'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
