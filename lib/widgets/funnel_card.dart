import 'package:flutter/material.dart';
import '../models/lead.dart';

class FunnelCard extends StatelessWidget {
  final Map<String, int> counts;
  const FunnelCard({super.key, required this.counts});

  @override
  Widget build(BuildContext context) {
    final order = LeadStage.funnelOrder;
    final maxVal = order
        .map((s) => counts[s] ?? 0)
        .fold<int>(1, (a, b) => a > b ? a : b);
    final total = counts[LeadStage.newLead] ?? 0;
    final deals = counts[LeadStage.deal] ?? 0;
    final rate = total > 0 ? (deals / total * 100) : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('转化漏斗',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text('成交率 ${rate.toStringAsFixed(0)}%',
                    style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            ...order.map((s) {
              final v = counts[s] ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    SizedBox(
                        width: 64,
                        child: Text(s,
                            style: const TextStyle(fontSize: 13))),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: v / maxVal,
                          minHeight: 18,
                          backgroundColor: const Color(0xFFEFF1F5),
                        ),
                      ),
                    ),
                    SizedBox(
                        width: 32,
                        child: Text(' $v',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600))),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
