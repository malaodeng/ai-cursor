import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/activity.dart';
import 'activity_edit_screen.dart';
import 'activity_detail_screen.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  List<Activity> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await AppDatabase.instance.getActivities();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _create() async {
    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => const ActivityEditScreen()));
    if (ok == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('招生活动')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: const Text('新建活动'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? _empty()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _items.length,
                    itemBuilder: (_, i) => _tile(_items[i]),
                  ),
                ),
    );
  }

  Widget _empty() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.campaign_outlined,
                size: 72, color: Colors.black26),
            const SizedBox(height: 12),
            const Text('还没有招生活动',
                style: TextStyle(color: Colors.black54, fontSize: 16)),
            const SizedBox(height: 4),
            const Text('点右下角“新建活动”，几步生成报名二维码',
                style: TextStyle(color: Colors.black38)),
          ],
        ),
      );

  Widget _tile(Activity a) => Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFE0E7FF),
            child: const Icon(Icons.campaign, color: Color(0xFF2563EB)),
          ),
          title: Text(a.title,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${a.type} · ${a.createdAt.split("T").first}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ActivityDetailScreen(activity: a)));
            _load();
          },
        ),
      );
}
