import 'package:cloud_firestore/cloud_firestore.dart';

class Workshop {
  final String workshopId;
  final String workshopName;
  final String workshopDescription;
  final String workshopDate;
  final String workshopLocation;
  final String workshopQrData;
  final String workshopImagePath;
  final String workshopCost;

  Workshop({
    this.workshopId = '',
    this.workshopName = '',
    this.workshopDescription = '',
    this.workshopDate = '',
    this.workshopLocation = '',
    this.workshopQrData = '',
    this.workshopImagePath = '',
    this.workshopCost = '',
  });

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<List<Map<String, dynamic>>> getWorkshops() async {
    final querySnapshot = await _firestore.collection('Workshops').get();
    return querySnapshot.docs.map((doc) => doc.data()).toList();
  }

  static Future<void> addWorkshop(Map<String, dynamic> newWorkshop) async {
    await _firestore
        .collection('Workshops')
        .doc(newWorkshop['id'])
        .set(newWorkshop);
  }
}
