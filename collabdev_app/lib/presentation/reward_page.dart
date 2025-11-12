import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/component/cancelButton.dart';
import 'package:collabdev_app/component/error_message.dart';
import 'package:collabdev_app/component/success_message.dart';
import 'package:collabdev_app/entity/bottle.dart';
import 'package:collabdev_app/entity/workshop.dart';
import 'package:collabdev_app/model/reward_provider.dart';
import 'package:collabdev_app/services/auth/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:collabdev_app/component/bottom_navigation.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'home_page.dart';
import 'workshop_details_page.dart';

class RewardPage extends StatefulWidget {
  final int initialTabIndex; // Add this parameter

  const RewardPage({
    super.key,
    this.initialTabIndex = 0,
  }); // Default to 0 (Bottle tab)

  @override
  State<RewardPage> createState() => _RewardPageState();
}

class _RewardPageState extends State<RewardPage> {
  String? currentUserEmail;
  int userCoins = 0;
  String? selectedBottleId;
  bool _isDialogOpen = false; // Add this flag to track if a dialog is open

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await RewardProvider().loadUserData();

    if (userData != null) {
      setState(() {
        currentUserEmail = FirebaseService.currentEmail;
        userCoins =
            userData['coins'] is int
                ? userData['coins'] // Use directly if it's already an int
                : int.parse(userData['coins']); // Parse if it's a String
        selectedBottleId =
            userData['selectedBottleId'] ??
            'defaultBottle'; // Default to 'defaultBottle'

        // If no bottle is selected, set the default bottle as selected
        if (selectedBottleId == null || selectedBottleId!.isEmpty) {
          selectedBottleId = 'defaultBottle';
        }
      });
    } else {
      print('Failed to load user data.');
    }
  }

  Future<void> _confirmRedeem(String itemName, Function onConfirm) async {
    if (_isDialogOpen) return; // Prevent multiple dialogs
    _isDialogOpen = true;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(translate('reward.confirm_redeem_title')),
            content: Text(
              translate(
                'reward.confirm_redeem_message',
              ).replaceAll('{item}', itemName),
            ),
            actions: [
              CancelButton(
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              ElevatedButton(
                autofocus: _isDialogOpen = false,
                onPressed: () {
                  Navigator.pop(context);
                  onConfirm();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(translate('button.confirm')),
              ),
            ],
          ),
    ).then((_) {
      // Reset the flag when the dialog is closed
      _isDialogOpen = false;
    });
  }

  Future<void> _redeemBottle(
    String bottleId,
    int cost,
    String bottleName,
  ) async {
    if (currentUserEmail == null || userCoins < cost) return;

    await _confirmRedeem(bottleName, () async {
      _isDialogOpen = true;
      try {
        await RewardProvider().redeemBottle(currentUserEmail!, bottleId, cost);

        setState(() {
          userCoins -= cost;
        });

        final successDialog = SuccessDialog(context);
        await successDialog.showSuccessDialog(
          title: translate('success.title'),
          message: translate(
            'reward.bottle_redeemed',
          ).replaceAll('{bottle}', bottleName),
        );
      } catch (e) {
        final errorDialog = ErrorDialog(context);
        await errorDialog.showErrorDialog(
          message: translate('error.redeem_failed'),
        );
      } finally {
        _isDialogOpen = false; // Reset the flag when the dialog is closed
      }
    });
  }

  Future<void> _redeemWorkshop(
    String workshopId,
    int cost,
    String workshopName,
  ) async {
    if (currentUserEmail == null || userCoins < cost) return;

    await _confirmRedeem(workshopName, () async {
      _isDialogOpen = true;
      try {
        await RewardProvider().redeemWorkshop(
          currentUserEmail!,
          workshopId,
          cost,
        );

        setState(() {
          userCoins -= cost;
        });

        final successDialog = SuccessDialog(context);
        await successDialog.showSuccessDialog(
          title: translate('success.title'),
          message: translate(
            'reward.workshop_redeemed',
          ).replaceAll('{workshop}', workshopName),
        );
      } catch (e) {
        final errorDialog = ErrorDialog(context);
        await errorDialog.showErrorDialog(
          message: translate('error.redeem_failed'),
        );
      } finally {
        _isDialogOpen = false; // Reset the flag when the dialog is closed
      }
    });
  }

  Future<void> _setDefaultBottle(String bottleId, String bottleIconId) async {
    if (currentUserEmail == null) return;

    try {
      // Update Firestore with the selected bottle
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUserEmail)
          .update({
            'selectedBottleId': bottleId,
            'selectedBottleIconId': bottleIconId,
          });
      print(
        'Firestore updated successfully with bottleId: $bottleId and iconId: $bottleIconId',
      );

      // Update the UI state
      setState(() {
        selectedBottleId = bottleId;
      });
      print('UI updated with selectedBottleId: $selectedBottleId');

      // Show success dialog
      final successDialog = SuccessDialog(context);
      await successDialog.showSuccessDialog(
        title: translate('success.title'),
        message: translate('reward.bottle_selected'),
      );
    } catch (e) {
      print('Error updating Firestore: $e');
      final errorDialog = ErrorDialog(context);
      await errorDialog.showErrorDialog(
        message: translate('error.selection_failed'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
        }
        return Future.value();
      },
      child: DefaultTabController(
        length: 2,
        initialIndex: widget.initialTabIndex, // Use the passed tab index
        child: Scaffold(
          body: Stack(
            children: [
              // Background image
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                        'assets/images/backgroundImage.jpg',
                      ), // Replace with your image path
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              // Main content
              Column(
                children: [
                  Expanded(
                    child: Scaffold(
                      backgroundColor:
                          Colors.transparent, // Transparent background
                      appBar: AppBar(
                        backgroundColor:
                            Colors.transparent, // Make AppBar transparent
                        elevation: 0, // Remove shadow under the AppBar
                        leading: null,
                        automaticallyImplyLeading: false,
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              translate('reward.title'),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (currentUserEmail != null)
                              Text(
                                '${translate('reward.coins')}: $userCoins',
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        bottom: TabBar(
                          labelColor: Colors.white,
                          unselectedLabelColor: const Color.fromARGB(
                            255,
                            200,
                            197,
                            197,
                          ),
                          indicatorColor: Colors.white,
                          tabs: [
                            Tab(
                              text: translate('reward.bottles'),
                              iconMargin: const EdgeInsets.only(bottom: 4),
                            ),
                            Tab(
                              text: translate('reward.workshops'),
                              iconMargin: const EdgeInsets.only(bottom: 4),
                            ),
                          ],
                        ),
                      ),
                      body: TabBarView(
                        children: [_buildBottlesTab(), _buildWorkshopsTab()],
                      ),
                    ),
                  ),
                  // BottomNavigationBar
                  BottomNavigation(
                    currentIndex:
                        3, // Set the current index to match the RewardPage
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottlesTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Bottle.fetchBottles(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final bottles = snapshot.data!;

        // Add the default bottle if it doesn't exist
        const defaultBottle = {
          'id': 'defaultBottle',
          "iconId": 'defaultBottleIcon',
          'name': 'Default Bottle',
          'cost': 0,
          'imageUrl': 'assets/images/defaultBottle.png', // Local image path
        };

        if (!bottles.any((bottle) => bottle['id'] == 'defaultBottle')) {
          bottles.insert(0, defaultBottle);
        }

        return FutureBuilder<List<String>>(
          future: RewardProvider().getRedeemedBottles(currentUserEmail),
          builder: (context, redeemedSnapshot) {
            final redeemedBottles = redeemedSnapshot.data ?? [];

            // Add the default bottle to redeemedBottles if not already redeemed
            if (!redeemedBottles.contains('defaultBottle')) {
              redeemedBottles.insert(0, 'defaultBottle');
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translate('reward.your_bottles'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildRedeemedBottles(redeemedBottles, bottles),
                  const Divider(
                    height: 32,
                    color: Color.fromARGB(255, 148, 146, 146),
                    thickness: 2,
                  ),
                  Text(
                    translate('reward.available_bottles'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildAvailableBottles(bottles, redeemedBottles),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAvailableBottles(
    List<Map<String, dynamic>> bottles,
    List<String> redeemedBottles,
  ) {
    // Filter out redeemed bottles
    final availableBottles =
        bottles
            .where((bottle) => !redeemedBottles.contains(bottle['id']))
            .toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: availableBottles.length,
      itemBuilder: (context, index) {
        final bottle = availableBottles[index];
        final imageUrl = bottle['imageUrl'];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading:
                imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                      imageUrl, // Fetch image from Cloudinary
                      width: 40,
                      height: 40,
                      errorBuilder:
                          (context, error, stackTrace) => Image.asset(
                            'assets/images/defaultBottle.png', // Default local image
                            width: 40,
                            height: 40,
                          ),
                    )
                    : Image.asset(
                      'assets/images/defaultBottle.png', // Default local image
                      width: 40,
                      height: 40,
                    ),
            title: Text(bottle['name']),
            subtitle: Text('${bottle['cost']} ${translate('reward.coins')}'),
            trailing: ElevatedButton(
              onPressed:
                  userCoins < bottle['cost']
                      ? null
                      : () => _redeemBottle(
                        bottle['id'],
                        bottle['cost'],
                        bottle['name'],
                      ),
              child: Text(translate('reward.redeem')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWorkshopsTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Workshop.getWorkshops(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final workshops = snapshot.data!;
        return FutureBuilder<List<String>>(
          future: RewardProvider().getRedeemedWorkshops(currentUserEmail),
          builder: (context, redeemedSnapshot) {
            final redeemedWorkshops = redeemedSnapshot.data ?? [];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User's redeemed workshops
                  if (redeemedWorkshops.isNotEmpty) ...[
                    Text(
                      translate('reward.your_workshops'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildRedeemedWorkshops(redeemedWorkshops),
                    const Divider(
                      height: 32,
                      color: Color.fromARGB(255, 148, 146, 146),
                      thickness: 2,
                    ),
                  ],

                  // Available workshops
                  Text(
                    translate('reward.available_workshops'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildAvailableWorkshops(workshops, redeemedWorkshops),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRedeemedBottles(
    List<String> redeemedBottles,
    List<Map<String, dynamic>> bottles,
  ) {
    // Ensure the default bottle is in the redeemed list
    if (!redeemedBottles.contains('defaultBottle')) {
      redeemedBottles.insert(0, 'defaultBottle');
    }

    // Move the selected bottle to the top
    redeemedBottles.sort(
      (a, b) =>
          a == selectedBottleId
              ? -1
              : b == selectedBottleId
              ? 1
              : 0,
    );

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: redeemedBottles.length,
      itemBuilder: (context, index) {
        final bottleId = redeemedBottles[index];
        final bottle = bottles.firstWhere(
          (bottle) => bottle['id'] == bottleId,
          orElse: () => <String, dynamic>{},
        );

        if (bottle.isEmpty) {
          return const SizedBox(); // Skip rendering this item
        }

        final imageUrl = bottle['imageUrl'];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading:
                imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                      imageUrl, // Fetch image from Cloudinary
                      width: 40,
                      height: 40,
                      errorBuilder:
                          (context, error, stackTrace) => Image.asset(
                            'assets/images/defaultBottle.png', // Default local image
                            width: 40,
                            height: 40,
                          ),
                    )
                    : Image.asset(
                      'assets/images/defaultBottle.png', // Default local image
                      width: 40,
                      height: 40,
                    ),
            title: Text(bottle['name']),
            trailing: ElevatedButton(
              onPressed:
                  selectedBottleId == bottleId
                      ? null
                      : () => _setDefaultBottle(bottleId, bottle['iconId']),
              child: Text(
                translate(
                  selectedBottleId == bottleId
                      ? 'reward.selected'
                      : 'reward.select',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    selectedBottleId == bottleId
                        ? Colors.green
                        : Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRedeemedWorkshops(List<String> redeemedWorkshops) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Workshop.getWorkshops(), // Fetch workshops from Firestore
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final workshops = snapshot.data!;
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: redeemedWorkshops.length,
          itemBuilder: (context, index) {
            final workshopId = redeemedWorkshops[index];
            final workshop = workshops.firstWhere(
              (workshop) => workshop['id'] == workshopId,
              orElse: () => <String, dynamic>{}, // Return an empty map
            );

            if (workshop.isEmpty) {
              return const SizedBox(); // Skip if the workshop is not found
            }

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: Image.network(
                  workshop['imageUrl'],
                  width: 40,
                  height: 40,
                ),
                title: Text(workshop['name']),
                subtitle: Text(workshop['description']),
                trailing: ElevatedButton(
                  onPressed: () {
                    // Navigate to WorkshopDetailsPage
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => WorkshopDetailsPage(
                              workshop: Workshop(
                                workshopId: workshop['id'],
                                workshopName: workshop['name'],
                                workshopDescription: workshop['description'],
                                workshopDate: workshop['date'],
                                workshopLocation: workshop['location'],
                                workshopQrData: workshop['qrData'],
                              ),
                            ),
                      ),
                    );
                  },
                  child: Text(translate('reward.view_details')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAvailableWorkshops(
    List<Map<String, dynamic>> workshops,
    List<String> redeemedWorkshops,
  ) {
    final availableWorkshops =
        workshops
            .where((workshop) => !redeemedWorkshops.contains(workshop['id']))
            .toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: availableWorkshops.length,
      itemBuilder: (context, index) {
        final workshop = availableWorkshops[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: Image.network(workshop['imageUrl'], width: 40, height: 40),
            title: Text(workshop['name']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  workshop['description'],
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  '${workshop['cost']} ${translate('reward.coins')}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color.fromARGB(255, 112, 112, 112),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            trailing: ElevatedButton(
              onPressed:
                  userCoins < workshop['cost']
                      ? null
                      : () => _redeemWorkshop(
                        workshop['id'],
                        workshop['cost'],
                        workshop['name'],
                      ),
              child: Text(translate('reward.redeem')),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    userCoins < workshop['cost']
                        ? Colors.grey
                        : Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
