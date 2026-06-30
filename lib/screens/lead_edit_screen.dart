import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/activity.dart';
import '../models/lead.dart';

class LeadEditScreen extends StatefulWidget {
  final Lead? lead;
  const LeadEditScreen({super.key, this.lead});

  @override
  State<LeadEditScreen> createState() => _LeadEditScreenState();
}

class _LeadEditScreenState extends State<LeadEditScreen> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _note;
  late String _channel;
  late String _stage;
  int? _activityId;
  List<Activity> _activities = [];

  static const _channels = ['朋友圈', '家长群', '抖音', '地推', '传单', '老带新', '其他'];

  bool get _isEdit => widget.lead != null;

  @override
  void initState() {
    super.initState();
    final l = widget.lead;
    _name = TextEditingController(text: l?.name ?? '');
    _phone = TextEditingController(text: l?.phone ?? '');
    _note = TextEditingController(text: l?.note ?? '');
    _channel = l?.channel.isNotEmpty == true ? l!.channel : '朋友圈';
    _stage = l?.stage ?? LeadStage.newLead;
    _activityId = l?.activityId;
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    final a = await AppDatabase.instance.getActivities();
    if (!mounted) return;
    setState(() => _activities = a);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请填写姓名')));
      return;
    }
    final base = widget.lead;
    final lead = Lead(
      id: base?.id,
      activityId: _activityId,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      channel: _channel,
      stage: _stage,
      note: _note.text.trim(),
      createdAt: base?.createdAt ?? DateTime.now().toIso8601String(),
      nextFollowAt: base?.nextFollowAt,
    );
    if (_isEdit) {
      await AppDatabase.instance.updateLead(lead);
    } else {
      await AppDatabase.instance.insertLead(lead);
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    if (widget.lead?.id == null) return;
    await AppDatabase.instance.deleteLead(widget.lead!.id!);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? '编辑线索' : '录入线索'),
        actions: [
          if (_isEdit)
            IconButton(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _label('家长/学员姓名'),
          TextField(controller: _name),
          const SizedBox(height: 16),
          _label('电话'),
          TextField(
              controller: _phone,
              keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          _label('来源渠道'),
          Wrap(
            spacing: 8,
            children: _channels
                .map((c) => ChoiceChip(
                      label: Text(c),
                      selected: _channel == c,
                      onSelected: (_) => setState(() => _channel = c),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          _label('所属活动（选填）'),
          DropdownButtonFormField<int?>(
            value: _activityId,
            items: [
              const DropdownMenuItem(value: null, child: Text('未关联')),
              ..._activities.map((a) =>
                  DropdownMenuItem(value: a.id, child: Text(a.title))),
            ],
            onChanged: (v) => setState(() => _activityId = v),
          ),
          const SizedBox(height: 16),
          _label('跟进阶段'),
          Wrap(
            spacing: 8,
            children: LeadStage.all
                .map((s) => ChoiceChip(
                      label: Text(s),
                      selected: _stage == s,
                      onSelected: (_) => setState(() => _stage = s),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          _label('跟进备注'),
          TextField(controller: _note, maxLines: 3),
          const SizedBox(height: 28),
          FilledButton(onPressed: _save, child: const Text('保存')),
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
