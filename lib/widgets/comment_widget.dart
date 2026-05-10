import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/api_service.dart';

class CommentWidget extends StatefulWidget {
  final int commentId;
  final ApiService apiService;
  final int level;

  const CommentWidget({
    super.key,
    required this.commentId,
    required this.apiService,
    required this.level,
  });

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  Item? _comment;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    _fetchComment();
  }

  Future<void> _fetchComment() async {
    try {
      final comment = await widget.apiService.getItem(widget.commentId);
      if (mounted) {
        setState(() {
          _comment = comment;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: EdgeInsets.only(left: 16.0 + (widget.level * 16.0), top: 8.0, bottom: 8.0),
        child: const Text('Loading comment...', style: TextStyle(color: Colors.grey)),
      );
    }

    if (_hasError || _comment == null || _comment!.deleted || _comment!.dead) {
      return const SizedBox.shrink(); // Don't show deleted/dead comments or failed ones
    }

    final comment = _comment!;
    final timeStr = _formatTime(comment.time);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: 16.0 + (widget.level * 12.0),
            right: 16.0,
            top: 8.0,
            bottom: 4.0,
          ),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: widget.level > 0 ? Colors.grey.shade300 : Colors.transparent,
                  width: 2.0,
                ),
              ),
            ),
            padding: EdgeInsets.only(left: widget.level > 0 ? 8.0 : 0.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  child: Row(
                    children: [
                      Text(
                        comment.by,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeStr,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      if (comment.kids.isNotEmpty) ...[
                         const SizedBox(width: 8),
                         Text(
                           _isExpanded ? '[-]' : '[+${comment.kids.length}]',
                           style: const TextStyle(color: Colors.grey),
                         ),
                      ]
                    ],
                  ),
                ),
                if (_isExpanded && comment.text.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(_stripHtml(comment.text)),
                ]
              ],
            ),
          ),
        ),
        if (_isExpanded && comment.kids.isNotEmpty)
          ...comment.kids.map((kidId) => CommentWidget(
                commentId: kidId,
                apiService: widget.apiService,
                level: widget.level + 1,
              )),
      ],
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
