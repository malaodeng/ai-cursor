import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/settings.dart';
import '../data/ai_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiKey = TextEditingController();
  final _orgName = TextEditingController();
  bool _obscure = true;
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _apiKey.text = await Settings.getApiKey();
    _orgName.text = await Settings.getOrgName();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _apiKey.dispose();
    _orgName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await Settings.setApiKey(_apiKey.text);
    await Settings.setOrgName(_orgName.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已保存')));
  }

  Future<void> _test() async {
    await _save();
    setState(() => _testing = true);
    try {
      await AiService.generate('用一句话夸夸这个招生工具');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('连接成功，AI 文案可以用了'),
          backgroundColor: Colors.green));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _openBailian() async {
    final uri = Uri.parse('https://bailian.console.aliyun.com/');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _label('机构名称'),
          TextField(
            controller: _orgName,
            decoration: const InputDecoration(hintText: '如：小星星美术中心'),
          ),
          const SizedBox(height: 20),
          _label('阿里云百炼 API Key'),
          TextField(
            controller: _apiKey,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: '粘贴 sk- 开头的 Key',
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _openBailian,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text('没有 Key？点这里打开阿里云百炼控制台申请（实名后免费领额度）',
                  style: TextStyle(
                      color: Color(0xFF2563EB), fontSize: 13)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                    onPressed: _save, child: const Text('保存')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _testing ? null : _test,
                  child: _testing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('测试连接'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Card(
            color: const Color(0xFFF0F4FF),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('数据安全说明',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                    '· 所有线索数据只保存在本机，不上传任何服务器。\n'
                    '· API Key 仅用于调用阿里云生成文案，存在本机。\n'
                    '· 采集家长信息请使用带授权勾选的报名表单，遵守个人信息保护法。',
                    style: TextStyle(
                        color: Colors.black54, height: 1.6, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Color(0xFF374151))),
      );
}
