import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';

class ApiService {
  static const String baseUrl = 'https://hacker-news.firebaseio.com/v0';

  Future<List<int>> getTopStories() async {
    final response = await http.get(Uri.parse('$baseUrl/topstories.json'));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.cast<int>();
    } else {
      throw Exception('Failed to load top stories');
    }
  }

  Future<Item> getItem(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/item/$id.json'));
    if (response.statusCode == 200) {
      if (response.body == 'null') {
         throw Exception('Item $id is null');
      }
      return Item.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load item $id');
    }
  }
}
