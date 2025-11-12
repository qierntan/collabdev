import 'dart:async'; // For Timer
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For SystemChannels
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth/firebase_service.dart';
import 'home_page.dart';
import '../extra/addWorkshop.dart'; // Import the AddWorkshopPage
import '../extra/addBottle.dart'; // Import the AddBottlePage

class GatePage extends StatefulWidget {
  GatePage({super.key});

  @override
  _GatePageState createState() => _GatePageState();
}

class _GatePageState extends State<GatePage> {
  DateTime? _lastPressed;

  // login as current user method
  void _selectUser(BuildContext context, String email) {
    // Set the selected email in AuthService
    FirebaseService().setCurrentEmail(email);

    // Navigate to HomePage
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent default back navigation
      onPopInvoked: (bool didPop) async {
        if (!didPop) {
          final now = DateTime.now();
          if (_lastPressed == null ||
              now.difference(_lastPressed!) > const Duration(seconds: 2)) {
            _lastPressed = now;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Press again to exit'),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            SystemChannels.platform.invokeMethod(
              'SystemNavigator.pop',
            ); // Exit the app
          }
        }
        return Future.value(); // Prevent default back navigation
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/backgroundImage.jpg',
                fit: BoxFit.cover,
              ),
            ),
            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Select User Account',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Stream builder to get users from Firestore
                  StreamBuilder<QuerySnapshot>(
                    stream:
                        FirebaseFirestore.instance
                            .collection('Users')
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.white),
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }

                      final users = snapshot.data?.docs ?? [];

                      if (users.isEmpty) {
                        return const Text(
                          'No users found',
                          style: TextStyle(color: Colors.white),
                        );
                      }

                      return Column(
                        children:
                            users.map((userDoc) {
                              final email =
                                  userDoc
                                      .id; // firestore storing user doument id = email of user
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: ElevatedButton(
                                  onPressed: () => _selectUser(context, email),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white.withOpacity(
                                      0.9,
                                    ),
                                    foregroundColor: Colors.blue[700],
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    email,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton(
              heroTag: 'addWorkshop',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddWorkshopPage(),
                  ),
                );
              },
              backgroundColor: Colors.blue,
              child: const Icon(Icons.add, color: Colors.white),
              tooltip: 'Add Workshop',
            ),
            const SizedBox(height: 10), // Spacing between buttons
            FloatingActionButton(
              heroTag: 'addBottle',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddBottlePage(),
                  ),
                );
              },
              backgroundColor: Colors.green,
              child: const Icon(Icons.local_drink, color: Colors.white),
              tooltip: 'Add Bottle',
            ),
          ],
        ),
      ),
    );
  }
}
