import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Bottle extends ChangeNotifier {
  final String bottleId;
  final String bottleName;
  final int bottleCost;
  final String bottleImagePath;
  final String bottleIconId;

  Bottle({
    this.bottleId = '',
    this.bottleName = '',
    this.bottleCost = 0,
    this.bottleImagePath = '',
    this.bottleIconId = '',
  });

  static Future<List<Map<String, dynamic>>> fetchBottles() async {
    final bottlesSnapshot =
        await FirebaseFirestore.instance.collection('Bottles').get();
    return bottlesSnapshot.docs
        // ignore: unnecessary_cast
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList();
  }

  String _selectedBottleIcon = 'assets/images/defaultBottleIcon.png';
  String _selectedBottleId = 'assets/images/defaultBottle.png';

  String get selectedBottleIcon => _selectedBottleIcon;
  String get selectedBottleId => _selectedBottleId;

  Future<void> loadSelectedBottle(
    String? bottleId,
    String? bottleIconId,
  ) async {
    debugPrint(
      'Loading selected bottle: bottleId=$bottleId, bottleIconId=$bottleIconId',
    );

    String previousBottleId = _selectedBottleId;
    String previousBottleIcon = _selectedBottleIcon;

    if (bottleId == null || bottleId.isEmpty) {
      _selectedBottleId = 'assets/images/defaultBottle.png';
    } else {
      _selectedBottleId = bottleId;
    }

    if (bottleIconId == null || bottleIconId.isEmpty) {
      _selectedBottleIcon = 'assets/images/defaultBottleIcon.png';
    } else {
      _selectedBottleIcon = bottleIconId;
    }

    if (_selectedBottleId != previousBottleId ||
        _selectedBottleIcon != previousBottleIcon) {
      notifyListeners();
    }

    debugPrint(
      'Selected bottle updated: _selectedBottleId=$_selectedBottleId, _selectedBottleIcon=$_selectedBottleIcon',
    );
  }

  void setSelectedBottle(String bottleId, String bottleIconId) {
    print('Updating selected bottle: $bottleId with iconId: $bottleIconId');
    _selectedBottleId = bottleId;
    _selectedBottleIcon =
        bottleIconId.isEmpty
            ? 'assets/images/defaultBottleIcon.png' // Default local asset
            : bottleIconId; // Use the bottleIconId directly
    notifyListeners();
  }
}
