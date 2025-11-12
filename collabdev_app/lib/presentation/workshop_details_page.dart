import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_translate/flutter_translate.dart';
import '../entity/workshop.dart';

class WorkshopDetailsPage extends StatelessWidget {
  final Workshop workshop;

  const WorkshopDetailsPage({super.key, required this.workshop});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Extend the body behind the AppBar
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/backgroundImage.jpg', // Replace with your image path
              fit: BoxFit.cover,
            ),
          ),
          // Main content
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 100), // Add spacing for the AppBar
                // QR Code Section
                Center(
                  child: QrImageView(
                    data: workshop.workshopQrData,
                    version: QrVersions.auto,
                    size: 200.0,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                // Details Container
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailItem(
                        translate('workshop.name'),
                        workshop.workshopName,
                      ),
                      const Divider(),
                      _buildDetailItem(
                        translate('workshop.date'),
                        workshop.workshopDate,
                      ),
                      const Divider(),
                      _buildDetailItem(
                        translate('workshop.location'),
                        workshop.workshopLocation,
                      ),
                      const Divider(),
                      _buildDetailItem(
                        translate('workshop.description'),
                        workshop.workshopDescription,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      appBar: AppBar(
        title: Text(
          translate('workshop.details'),
          style: const TextStyle(
            color: Colors.white,
          ), // Make AppBar title white
        ),
        backgroundColor: Colors.transparent, // Make AppBar transparent
        elevation: 0, // Remove shadow under the AppBar
        iconTheme: const IconThemeData(
          color: Colors.white,
        ), // Make back icon white
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black, // Make label text black
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87, // Make value text black
              ),
              textAlign: TextAlign.right, // Align value text to the right
            ),
          ),
        ],
      ),
    );
  }
}
