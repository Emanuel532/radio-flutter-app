import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:radio_app/screens/radio_stations_favorites_screen.dart';
import '../models/radio_station.dart';
import 'package:flutter/services.dart';

import 'package:path_provider/path_provider.dart';
import 'dart:io';

class RStations with ChangeNotifier {
  bool favorite = false;

  String valoareCautare = '';

  int ecranDeschis = 0;

  String _currentSort = 'popularity';

  String get currentSort => _currentSort;

  void setSortOption(String sortStr) {
    _currentSort = sortStr;
    _applySort();
  }

  void _applySort() {
    if (_currentSort == 'alphabetical') {
      _radio_stations_list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    } else {
      _radio_stations_list.sort((a, b) => a.popularityIndex.compareTo(b.popularityIndex));
    }
    notifyListeners();
  }

  void changeEcranDeschis(int newValue) {
    ecranDeschis = newValue;
    notifyListeners();
  }

  void toggleFavorites() {
    favorite = !favorite;
    notifyListeners();
  }

  List<RadioStation> _radio_stations_list = [];

  Future<void> loadDefaultStations() async {
    try {
      final jsonString = await rootBundle.loadString('assets/romania_stations.json');
      final data = json.decode(jsonString) as List;
      int pIndex = 0;
      _radio_stations_list = data.map((element) => RadioStation(
          imageUrl: element['imageUrl'] ?? '',
          title: element['title'] ?? '',
          url: element['url'] ?? '',
          isFavorite: false,
          popularityIndex: pIndex++
      )).toList();
      _applySort();
      await readUserData();
    } catch (e) {
      print("Error loading default stations: $e");
    }
  }

  get favorit {
    return favorite;
  }

  void setareValoareCautare(String val) {
    print('ds');
    valoareCautare = val;
    notifyListeners();
  }

  get getList {
    return [...(_radio_stations_list)];
  }

  get getFavoriteList {
    return _radio_stations_list.where((element) => element.isFavorite).toList();
  }

  void changeFavoriteStatus(String titluPostSelectat) {
    _radio_stations_list
            .firstWhere((element) => element.title == titluPostSelectat)
            .isFavorite =
        !_radio_stations_list
            .firstWhere((element) => element.title == titluPostSelectat)
            .isFavorite;
    notifyListeners();
  }

  //file management |||
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();

    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/counter.txt');
  }

  Future<File> writeJsonFile(String json) async {
    final file = await _localFile;

    // Write the file
    return file.writeAsString(json);
  }

  void savesDataLocally() {
    String jsonString =
        jsonEncode(_radio_stations_list.map((e) => e.toJson()).toList())
            .toString();
    writeJsonFile(jsonString);
  }

  Future<int> readUserData() async {
    try {
      final file = await _localFile;

      // Read the file
      final contents = await file.readAsString();
      var data = json.decode(contents);
      // Update favorites in the new list
      for (var element in data) {
        if (element['isFavorite'] == true) {
          try {
            var existing = _radio_stations_list.firstWhere((s) => s.title == element['title']);
            existing.isFavorite = true;
          } catch (e) {}
        }
      }
      notifyListeners();

      return 0;
    } catch (e) {
      print(e.toString());
      // If encountering an error, return 0
      return 0;
    }
  }
}

//file management ||
