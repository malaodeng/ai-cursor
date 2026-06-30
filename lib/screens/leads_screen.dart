import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/lead.dart';
import 'lead_edit_screen.dart';
import '../widgets/funnel_card.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  List<Lead> _leads = [];
  Map<String, int> _funnel = {};
  bool _loading = true;
  String _filter = '全部';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final leads = await AppDatabase.instance.getLeads();
    final funnel = await AppDatabase.instance.funnelCounts();
    if (!mounted) return;
    setState(() {
      _leads = leads;
      _funnel = funnel;
      _loading = false;
    });
  }

  List<Lead> get _filtered {
    if (_filter == '全部') return _leads;
    return _leads.where((l) => l.stage == _filter).toList();
  }

  Future<void> _add() async {
    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => const LeadEditScreen()));
    if (ok == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['全部', ...LeadStage.all];
    return Scaffold(
      appBar: AppBar(title: const Text('线索')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.person_add_alt),
        label: const Text('录入线索'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  FunnelCard(counts: _funnel),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: filters
                          .map((f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(f),
                                  selected: _filter == f,
                                  onSelected: (_) =>
                                      setState(() => _filter = f),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                          child: Text('暂无线索，点右下角录入',
                              style: TextStyle(color: Colors.black45))),
                    )
                  else
                    ..._filtered.map(_leadTile),
                ],
              ),
            ),
    );
  }

  Widget _leadTile(Lead l) => Card(
        child: ListTile(
          title: Text(l.name,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
              '${l.phone.isEmpty ? "无电话" : l.phone} · ${l.channel.isEmpty ? "未标渠道" : l.channel}'),
          trailing: _stageBadge(l.stage),
          onTap: () async {
            final ok = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                    builder: (_) => LeadEditScreen(lead: l)));
            if (ok == true) _load();
          },
        ),
      );

  Widget _stageBadge(String stage) {
    final color = switch (stage) {
      LeadStage.newLead => Colors.blue,
      LeadStage.contacted => Colors.orange,
      LeadStage.visited => Colors.purple,
      LeadStage.deal => Colors.green,
      _ => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(stage,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
