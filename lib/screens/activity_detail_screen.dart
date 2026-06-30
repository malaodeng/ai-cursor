import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../data/app_database.dart';
import '../models/activity.dart';

class ActivityDetailScreen extends StatefulWidget {
  final Activity activity;
  const ActivityDetailScreen({super.key, required this.activity});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final _channels = <String>['朋友圈', '家长群', '抖音', '地推', '传单'];
  String _channel = '朋友圈';
  final _qrKey = GlobalKey();

  String get _trackedUrl {
    final base = widget.activity.formUrl.trim();
    if (base.isEmpty) return '';
    final sep = base.contains('?') ? '&' : '?';
    return '$base${sep}ch=${Uri.encodeComponent(_channel)}';
  }

  Future<void> _shareQr() async {
    try {
      final boundary = _qrKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/qr_${_channel}.png');
      await f.writeAsBytes(bytes!.buffer.asUint8List());
      await Share.shareXFiles([XFile(f.path)],
          text: '${widget.activity.title} 报名（渠道：$_channel）');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('分享失败：$e')));
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('删除活动'),
        content: const Text('删除后该活动下的线索也会一并删除，确定吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('删除')),
        ],
      ),
    );
    if (ok == true && widget.activity.id != null) {
      await AppDatabase.instance.deleteActivity(widget.activity.id!);
      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = widget.activity.formUrl.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('活动详情'),
        actions: [
          IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.activity.title,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${widget.activity.type} · 创建于 ${widget.activity.createdAt.split("T").first}',
              style: const TextStyle(color: Colors.black54)),
          if (widget.activity.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(widget.activity.description,
                style: const TextStyle(height: 1.5)),
          ],
          const SizedBox(height: 24),
          if (!hasUrl)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: const [
                    Icon(Icons.link_off, color: Colors.orange, size: 36),
                    SizedBox(height: 8),
                    Text('该活动还没填报名表单链接',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: 4),
                    Text('编辑活动，粘贴腾讯问卷/金数据链接后即可生成二维码',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black45, fontSize: 13)),
                  ],
                ),
              ),
            )
          else ...[
            const Text('选择推广渠道（不同渠道生成不同二维码，方便统计来源）',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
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
            const SizedBox(height: 20),
            Center(
              child: RepaintBoundary(
                key: _qrKey,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      QrImageView(
                        data: _trackedUrl,
                        size: 220,
                      ),
                      const SizedBox(height: 8),
                      Text('扫码报名 · $_channel',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _shareQr,
              icon: const Icon(Icons.share),
              label: const Text('分享二维码到微信'),
            ),
            const SizedBox(height: 8),
            const Text(
              '把二维码发到对应渠道。家长扫码填表后，在“线索”页把信息录入并标注该渠道，即可统计各渠道效果。',
              style: TextStyle(color: Colors.black45, fontSize: 12.5, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
