import 'package:cloud_firestore/cloud_firestore.dart';

class ChildService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;


  static Future<void> sendRequest({
    required String parentEmail,
    required String childEmail,
  }) async {

    if (parentEmail == childEmail) return;

    /// 🔍 CHECK ONLY PENDING REQUESTS
    final existingRequest = await _db
        .collection('child_requests')
        .where('parentEmail', isEqualTo: parentEmail)
        .where('childEmail', isEqualTo: childEmail)
        .where('status', isEqualTo: 'pending') // 🔥 IMPORTANT
        .get();

    if (existingRequest.docs.isNotEmpty) {
      return; // already pending
    }

    /// 🔍 CHECK IF ALREADY LINKED
    final existingChild = await _db
        .collection('children')
        .where('parentEmail', isEqualTo: parentEmail)
        .where('childEmail', isEqualTo: childEmail)
        .get();

    if (existingChild.docs.isNotEmpty) {
      return; // already added
    }

    /// ✅ CREATE NEW REQUEST
    await _db.collection('child_requests').add({
      'parentEmail': parentEmail,
      'childEmail': childEmail,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }


  static Stream<QuerySnapshot> getPendingRequests(String email) {
    return _db
        .collection('child_requests')
        .where('childEmail', isEqualTo: email)
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }


  static Future<void> acceptRequest(String docId) async {
    final doc =
    await _db.collection('child_requests').doc(docId).get();

    if (!doc.exists) return;

    final parentEmail = doc['parentEmail'];
    final childEmail = doc['childEmail'];

    /// 🔍 STEP 1: CHECK IF ALREADY LINKED
    final existing = await _db
        .collection('children')
        .where('parentEmail', isEqualTo: parentEmail)
        .where('childEmail', isEqualTo: childEmail)
        .get();

    /// 🚫 IF ALREADY EXISTS → DO NOTHING
    if (existing.docs.isNotEmpty) {
      await _db.collection('child_requests').doc(docId).update({
        'status': 'approved',
      });
      return;
    }

    /// ✅ STEP 2: CREATE RELATION ONLY ONCE
    await _db.collection('children').add({
      'parentEmail': parentEmail,
      'childEmail': childEmail,
      'linkedAt': FieldValue.serverTimestamp(),
    });

    /// ✅ STEP 3: UPDATE REQUEST STATUS
    await _db.collection('child_requests').doc(docId).update({
      'status': 'approved',
    });
  }


  static Future<void> rejectRequest(String docId) async {
    await _db.collection('child_requests').doc(docId).delete();
  }


  static Stream<QuerySnapshot> getChildren(String parentEmail) {
    return _db
        .collection('children')
        .where('parentEmail', isEqualTo: parentEmail)
        .snapshots();
  }


  static Future<void> removeChild(String docId) async {

    final doc = await _db.collection('children').doc(docId).get();

    if (!doc.exists) return;

    final parentEmail = doc['parentEmail'];
    final childEmail = doc['childEmail'];

    /// 🗑 Remove child
    await _db.collection('children').doc(docId).delete();

    /// 🧹 ALSO DELETE OLD REQUESTS (OPTIONAL CLEANUP)
    final requests = await _db
        .collection('child_requests')
        .where('parentEmail', isEqualTo: parentEmail)
        .where('childEmail', isEqualTo: childEmail)
        .get();

    for (var r in requests.docs) {
      await r.reference.delete();
    }
  }
}