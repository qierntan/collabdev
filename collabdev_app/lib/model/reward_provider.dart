import 'dart:convert';
import 'package:collabdev_app/entity/bottle.dart';
import 'package:collabdev_app/services/ai/gemini_service.dart';
import 'package:collabdev_app/services/auth/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:provider/provider.dart';

class RewardProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> loadUserData() async {
    final currentUserEmail = FirebaseService.currentEmail;
    if (currentUserEmail != null) {
      try {
        final userDoc = await FirebaseService().getCurrentUser();
        return userDoc?.data() as Map<String, dynamic>?;
      } catch (e) {
        print('Error loading user data: $e');
        return null;
      }
    }
    return null;
  }

  Future<List<String>> getRedeemedBottles(String? currentUserEmail) async {
    if (currentUserEmail == null) return [];
    final userDoc =
        await _firestore.collection('Users').doc(currentUserEmail).get();
    final defaultBottle = ['defaultBottle'];
    // Merge Firestore data with the default list
    final redeemedBottles = List<String>.from(
      userDoc.data()?['redeemedBottles'] ?? [],
    );
    return {...redeemedBottles, ...defaultBottle}.toList();
  }

  Future<List<String>> getRedeemedWorkshops(String? currentUserEmail) async {
    if (currentUserEmail == null) return [];
    final userDoc =
        await _firestore.collection('Users').doc(currentUserEmail).get();
    return List<String>.from(userDoc.data()?['redeemedWorkshops'] ?? []);
  }

  Future<void> redeemBottle(
    String currentUserEmail,
    String bottleId,
    int cost,
  ) async {
    await _firestore.runTransaction((transaction) async {
      final userRef = _firestore.collection('Users').doc(currentUserEmail);
      final userDoc = await transaction.get(userRef);

      // Update coins
      final newCoins = userDoc.data()?['coins'] - cost;

      // Add to redeemed bottles
      List<String> redeemedBottles = List<String>.from(
        userDoc.data()?['redeemedBottles'] ?? [],
      );
      redeemedBottles.add(bottleId);

      transaction.update(userRef, {
        'coins': newCoins,
        'redeemedBottles': redeemedBottles,
      });
    });
  }

  Future<void> redeemWorkshop(
    String currentUserEmail,
    String workshopId,
    int cost,
  ) async {
    await _firestore.runTransaction((transaction) async {
      final userRef = _firestore.collection('Users').doc(currentUserEmail);
      final userDoc = await transaction.get(userRef);

      // Update coins
      final newCoins = userDoc.data()?['coins'] - cost;

      // Add to redeemed workshops
      List<String> redeemedWorkshops = List<String>.from(
        userDoc.data()?['redeemedWorkshops'] ?? [],
      );
      redeemedWorkshops.add(workshopId);

      transaction.update(userRef, {
        'coins': newCoins,
        'redeemedWorkshops': redeemedWorkshops,
      });
    });
  }

  Future<void> setDefaultBottle(
    BuildContext context,
    String currentUserEmail,
    String bottleId,
    String bottleIconId,
  ) async {
    try {
      // Update Firestore
      await _firestore.collection('Users').doc(currentUserEmail).update({
        'selectedBottleId': bottleId,
        'selectedBottleIconId': bottleIconId,
      });

      // Update local state for immediate UI update
      final bottleProvider = Provider.of<Bottle>(context, listen: false);
      bottleProvider.setSelectedBottle(bottleId, bottleIconId);
    } catch (e) {
      debugPrint('Error setting default bottle: $e');
      throw Exception('Failed to set default bottle');
    }
  }

  Future<String> translateDescription(
    BuildContext context,
    String description,
  ) async {
    final currentLocale =
        LocalizedApp.of(context).delegate.currentLocale.languageCode;

    if (currentLocale == 'en') {
      return description;
    }

    if (['ja', 'ko', 'th', 'zh', 'bm'].contains(currentLocale)) {
      // Load the translation from a local JSON file
      final translations = await DefaultAssetBundle.of(
        context,
      ).loadString('assets/i18n/$currentLocale.json');
      final Map<String, dynamic> translationMap = json.decode(translations);
      return translationMap[description] ?? description;
    }

    // Fallback to using the message service for other locales
    final translatedText = await MessageApiService().sendMessage(
      'Translate this text to $currentLocale: $description',
    );
    return translatedText;
  }
}
