import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/api_service.dart';
import '../widgets/comment_widget.dart';

class DetailScreen extends StatelessWidget {
  final Item item;
  final ApiService apiService;

  const DetailScreen({super.key, required this.item, required this.apiService});

  @override
  Widget build(BuildContext context) {
    final host = _getHost(item.url);
    final timeStr = _formatTime(item.time);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (host.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('($host)', style: const TextStyle(color: Colors.grey)),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${item.score} points by ${item.by} $timeStr | ${item.descendants} comments',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (item.text.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(_stripHtml(item.text)),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(thickness: 1),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final commentId = item.kids[index];
                return CommentWidget(
                  commentId: commentId,
                  apiService: apiService,
                  level: 0,
                );
              },
              childCount: item.kids.length,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays} days ago';
    if (diff.inHours > 0) return '${diff.inHours} hours ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} minutes ago';
    return 'just now';
  }

  String _getHost(String urlStr) {
    if (urlStr.isEmpty) return '';
    try {
      final uri = Uri.parse(urlStr);
      return uri.host.startsWith('www.') ? uri.host.substring(4) : uri.host;
    } catch (e) {
      return '';
    }
  }

  String _stripHtml(String htmlString) {
    String text = htmlString
        .replaceAll(RegExp(r'<p>|<br\s*/?>', caseSensitive: false), '\n\n')
        .replaceAll('&quot;', '"')
        .replaceAll('&#x27;', "'")
        .replaceAll('&#x2F;', "/")
        .replaceAll('&gt;', '>')
        .replaceAll('&lt;', '<')
        .replaceAll('&amp;', '&');
        
    RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    return text.replaceAll(exp, '').trim();
  }
}
