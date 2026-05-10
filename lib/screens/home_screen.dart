import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/item.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<int> _topStoryIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTopStories();
  }

  Future<void> _fetchTopStories() async {
    try {
      final ids = await _apiService.getTopStories();
      if (mounted) {
        setState(() {
          _topStoryIds = ids;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hacker News'),
        backgroundColor: const Color(0xFFFF6600), // HN color
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _topStoryIds.length,
              itemBuilder: (context, index) {
                return StoryTile(
                  itemId: _topStoryIds[index],
                  index: index + 1,
                  apiService: _apiService,
                );
              },
            ),
    );
  }
}

class StoryTile extends StatefulWidget {
  final int itemId;
  final int index;
  final ApiService apiService;

  const StoryTile({
    super.key,
    required this.itemId,
    required this.index,
    required this.apiService,
  });

  @override
  State<StoryTile> createState() => _StoryTileState();
}

class _StoryTileState extends State<StoryTile> {
  Item? _item;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _fetchItem();
  }

  Future<void> _fetchItem() async {
    try {
      final item = await widget.apiService.getItem(widget.itemId);
      if (mounted) {
        setState(() {
          _item = item;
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
      return const ListTile(
        leading: CircularProgressIndicator(),
        title: Text('Loading...'),
      );
    }

    if (_hasError || _item == null) {
      return const SizedBox.shrink(); // Hide failed items
    }

    final item = _item!;
    final timeStr = _formatTime(item.time);
    final host = _getHost(item.url);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(item: item, apiService: widget.apiService),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                children: [
                  TextSpan(text: '${widget.index}. ', style: const TextStyle(color: Colors.grey)),
                  TextSpan(text: item.title),
                  if (host.isNotEmpty)
                    TextSpan(
                      text: ' ($host)',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${item.score} points by ${item.by} $timeStr | ${item.descendants} comments',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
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
}
