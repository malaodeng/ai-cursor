import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/activity.dart';

class ActivityEditScreen extends StatefulWidget {
  const ActivityEditScreen({super.key});

  @override
  State<ActivityEditScreen> createState() => _ActivityEditScreenState();
}

class _ActivityEditScreenState extends State<ActivityEditScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _formUrl = TextEditingController();
  String _type = '试听课';
  bool _saving = false;

  static const _types = ['试听课', '体验课', '0元领取', '拼团', '老带新', '开放日'];

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _formUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请填写活动名称')));
      return;
    }
    setState(() => _saving = true);
    final a = Activity(
      title: _title.text.trim(),
      type: _type,
      description: _desc.text.trim(),
      formUrl: _formUrl.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    await AppDatabase.instance.insertActivity(a);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('新建招生活动')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('活动名称', style: _labelStyle),
          const SizedBox(height: 6),
          TextField(
            controller: _title,
            decoration: const InputDecoration(hintText: '如：暑期少儿美术体验课'),
          ),
          const SizedBox(height: 16),
          const Text('活动类型', style: _labelStyle),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: _types
                .map((t) => ChoiceChip(
                      label: Text(t),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text('活动说明（选填）', style: _labelStyle),
          const SizedBox(height: 6),
          TextField(
            controller: _desc,
            maxLines: 3,
            decoration: const InputDecoration(hintText: '课程亮点、时间、地点等'),
          ),
          const SizedBox(height: 16),
          const Text('报名表单链接', style: _labelStyle),
          const SizedBox(height: 6),
          TextField(
            controller: _formUrl,
            decoration: const InputDecoration(
                hintText: '粘贴腾讯问卷/金数据等报名链接'),
          ),
          const SizedBox(height: 8),
          const Text(
            '提示：用腾讯问卷或金数据创建报名表（采集姓名/电话并加授权勾选），\n把生成的链接粘到这里，App 会生成可发圈的二维码。',
            style: TextStyle(color: Colors.black45, fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('保存活动'),
          ),
        ],
      ),
    );
  }
}

const _labelStyle =
    TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF374151));
