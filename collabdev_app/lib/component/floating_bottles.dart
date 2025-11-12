import 'dart:math';
import 'package:collabdev_app/services/ai/cloudinary_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/utils/responsive_size.dart';
import '../services/auth/firebase_service.dart';

class FloatingBottles extends StatefulWidget {
  final String seaName;
  const FloatingBottles({super.key, required this.seaName});

  @override
  State<FloatingBottles> createState() => _FloatingBottlesState();
}

class _FloatingBottlesState extends State<FloatingBottles>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final _firestore = FirebaseFirestore.instance;
  String? currentUserEmail;
  bool _isLoading = true;
  String? selectedBottleImage;

  // Add constant for maximum bottles
  static const int MAX_DISPLAYED_BOTTLES = 20;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _fetchCurrentUser();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentUser() async {
    currentUserEmail = FirebaseService.currentEmail;
    if (currentUserEmail != null) {
      final userDoc =
          await _firestore.collection('Users').doc(currentUserEmail).get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        selectedBottleImage =
            userData['selectedBottleId']?.isNotEmpty == true
                ? userData['selectedBottleId']
                : 'defaultBottle'; // Use default if empty
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<QuerySnapshot>(
      stream:
          _firestore
              .collection('Messages')
              .where('seaName', isEqualTo: widget.seaName)
              .where('status', isEqualTo: 'available')
              .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        // Get all bottles, exclude current user's bottles and thrown-back bottles
        final filteredBottles =
            snapshot.data!.docs
                .where(
                  (doc) =>
                      doc['senderEmail'] != currentUserEmail &&
                      !doc['thrownBackBy'].contains(currentUserEmail),
                )
                .toList();

        // Randomly select MAX_DISPLAYED_BOTTLES bottles if we have more
        List<QueryDocumentSnapshot> displayedBottles = filteredBottles;
        if (filteredBottles.length > MAX_DISPLAYED_BOTTLES) {
          displayedBottles =
              List.from(filteredBottles)
                ..shuffle(Random())
                ..take(MAX_DISPLAYED_BOTTLES);
        }

        return Stack(children: _generateBottles(displayedBottles));
      },
    );
  }

  List<Widget> _generateBottles(List<QueryDocumentSnapshot> messages) {
    if (messages.isEmpty) return [];

    double screenWidth = MediaQuery.sizeOf(context).width;
    double screenHeight = MediaQuery.sizeOf(context).height;
    double minY = 200;
    double maxY = screenHeight - 270;

    double availableWidth = screenWidth - 12; // Account for bottle width
    double availableHeight = maxY - minY;

    int gridColumns = sqrt(MAX_DISPLAYED_BOTTLES).ceil();
    int gridRows = (MAX_DISPLAYED_BOTTLES / gridColumns).ceil();

    double cellWidth = availableWidth / gridColumns;
    double cellHeight = availableHeight / gridRows;

    Random random = Random();
    List<Offset> positions = [];
    Map<String, Future<String?>> cachedImageUrls = {}; // Cache for image URLs

    print('Cached Image URLs: $cachedImageUrls');

    return messages.take(MAX_DISPLAYED_BOTTLES).map((message) {
      double randomX, randomY;
      bool overlaps;
      int attempts = 0;
      const maxAttempts = 20;

      do {
        int col = positions.length % gridColumns;
        int row = (positions.length / gridColumns).floor();

        double baseX = col * cellWidth;
        double baseY = minY + (row * cellHeight);

        randomX =
            baseX +
            random.nextDouble() * (cellWidth - 60); // 60 is bottle width
        randomY =
            baseY +
            random.nextDouble() * (cellHeight - 60); // 60 is bottle height

        overlaps = positions.any(
          (pos) => (pos - Offset(randomX, randomY)).distance < 70,
        );

        attempts++;
      } while (overlaps && attempts < maxAttempts);

      positions.add(Offset(randomX, randomY));

      // Cache the image URL
      if (!cachedImageUrls.containsKey(selectedBottleImage)) {
        print('Fetching bottle image for: $selectedBottleImage');
        cachedImageUrls[selectedBottleImage!] =
            selectedBottleImage == 'defaultBottle'
                ? Future.value('assets/images/defaultBottle.png')
                : CloudinaryService().fetchBottleImage(selectedBottleImage!);
      }

      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          double floatY = sin(_controller.value * pi * 2) * 8;
          return Positioned(
            left: randomX,
            top: randomY + floatY,
            child: FutureBuilder<String?>(
              future:
                  cachedImageUrls[selectedBottleImage!], // Use cached future
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator(); // Show loading indicator
                } else if (snapshot.hasError || snapshot.data == null) {
                  // Fallback to default bottle image if fetch fails
                  return Image.asset(
                    'assets/images/defaultBottle.png',
                    width: ResponsiveSize.getProportionateScreenWidth(60),
                    height: ResponsiveSize.getProportionateScreenWidth(60),
                  );
                } else {
                  // Display the fetched Cloudinary bottle image or local asset
                  return Image.network(
                    snapshot.data!,
                    width: ResponsiveSize.getProportionateScreenWidth(60),
                    height: ResponsiveSize.getProportionateScreenWidth(60),
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback to default bottle image if network image fails
                      return Image.asset(
                        'assets/images/defaultBottle.png',
                        width: ResponsiveSize.getProportionateScreenWidth(60),
                        height: ResponsiveSize.getProportionateScreenWidth(60),
                      );
                    },
                  );
                }
              },
            ),
          );
        },
      );
    }).toList();
  }
}
