import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/hike.dart';

class HikeListViewModel extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Hike> _hikes = [];
  List<Hike> get hikes => _hikes;

  HikeListViewModel() {
    loadHikes();
  }

  Future<void> loadHikes() async {
    _hikes = await _dbHelper.getHikes();
    notifyListeners();
  }

  Future<void> searchHikes(String query) async {
    if (query.isEmpty) {
      await loadHikes();
    } else {
      _hikes = await _dbHelper.searchHikes(query, null, null, null);
    }
    notifyListeners();
  }

  Future<void> deleteHike(int id) async {
    await _dbHelper.deleteHike(id);
    loadHikes();
  }

  Future<void> deleteAllHikes() async {
    await _dbHelper.deleteAllHikes();
    loadHikes();
  }
}
