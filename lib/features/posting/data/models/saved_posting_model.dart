import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/saved_posting.dart';

/// Firestore dokümanı ↔ [SavedPosting] dönüşümleri – docs/04 §3.16. Doküman ID'si ilanın ID'sidir.
SavedPosting savedPostingFromFirestore(String id, Map<String, dynamic> data) => SavedPosting(
      postingId: id,
      title: data['postingTitle'] as String? ?? '',
      companyName: data['companyName'] as String? ?? '',
      cityName: data['cityName'] as String? ?? '',
      deadline: (data['deadline'] as Timestamp?)?.toDate() ?? DateTime(2000),
    );

Map<String, Object?> savedPostingToFirestore(SavedPosting posting) => {
      'postingId': posting.postingId,
      'postingTitle': posting.title,
      'companyName': posting.companyName,
      'cityName': posting.cityName,
      'deadline': Timestamp.fromDate(posting.deadline),
      'savedAt': FieldValue.serverTimestamp(),
    };
