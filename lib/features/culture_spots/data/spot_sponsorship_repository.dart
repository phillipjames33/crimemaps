import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_env.dart';
import '../../../core/services/firebase_bootstrap.dart';
import '../domain/spot_sponsorship_lead.dart';

/// Repository contract for submitting B2B Culture Spot sponsorship inquiries.
abstract class SpotSponsorshipRepository {
  /// Persists a validated [SpotSponsorshipLead] and returns its reference ID.
  Future<String> submitLead(SpotSponsorshipLead lead);
}

/// Cloud Firestore implementation writing B2B leads to `spot_sponsorship_leads`
/// with graceful offline / uninitialized-Firebase fallback for tests and mock
/// sessions.
class FirestoreSpotSponsorshipRepository implements SpotSponsorshipRepository {
  FirestoreSpotSponsorshipRepository({
    FirebaseFirestore? firestore,
    bool Function()? liveModeOverride,
    DateTime Function()? clock,
    Uuid? uuid,
  }) : _firestoreOverride = firestore,
       _liveModeOverride = liveModeOverride,
       _clock = clock ?? DateTime.now,
       _uuid = uuid ?? const Uuid();

  /// Firestore collection matching `match /spot_sponsorship_leads/{leadId}`.
  static const String collectionName = 'spot_sponsorship_leads';

  final FirebaseFirestore? _firestoreOverride;
  final bool Function()? _liveModeOverride;
  final DateTime Function() _clock;
  final Uuid _uuid;
  final List<SpotSponsorshipLead> _localReceipts = <SpotSponsorshipLead>[];

  /// Local receipts recorded when Firebase is unavailable or in mock/test mode.
  List<SpotSponsorshipLead> get localReceipts =>
      List<SpotSponsorshipLead>.unmodifiable(_localReceipts);

  FirebaseFirestore? _resolveFirestore() {
    if (_firestoreOverride != null) return _firestoreOverride;
    final allowLive = _liveModeOverride != null
        ? _liveModeOverride()
        : (!AppEnv.useMockData && FirebaseBootstrap.isFirebaseReady);
    if (!allowLive) return null;
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  String _generateLocalReceiptId(String citySlug) {
    final normalized = citySlug
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), '');
    final prefix = normalized.isEmpty
        ? 'SPOT'
        : normalized.substring(0, normalized.length >= 3 ? 3 : normalized.length);
    final token = _uuid.v4().replaceAll('-', '').substring(0, 8).toUpperCase();
    return 'B2B-$prefix-$token';
  }

  @override
  Future<String> submitLead(SpotSponsorshipLead lead) async {
    final sanitized = lead.copyWith(
      spotId: lead.spotId.trim(),
      spotName: lead.spotName.trim(),
      spotCategory: lead.spotCategory.trim(),
      citySlug: lead.citySlug.trim().toLowerCase(),
      cityName: lead.cityName.trim(),
      businessName: lead.businessName.trim(),
      contactName: lead.contactName.trim(),
      contactEmail: lead.contactEmail.trim(),
      contactPhone: lead.contactPhone.trim(),
      promoNote: lead.promoNote.trim(),
      status: SpotSponsorshipLead.defaultStatus,
      createdAtIso: lead.createdAtIso.trim().isEmpty
          ? _clock().toUtc().toIso8601String()
          : lead.createdAtIso.trim(),
    );

    final validationError = sanitized.validate();
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    final db = _resolveFirestore();
    if (db != null) {
      try {
        final col = db.collection(collectionName);
        final docRef = sanitized.id.trim().isNotEmpty
            ? col.doc(sanitized.id.trim())
            : col.doc();
        final finalLead = sanitized.copyWith(
          id: docRef.id,
          status: SpotSponsorshipLead.defaultStatus,
        );
        await docRef.set(<String, dynamic>{
          ...finalLead.toJson(),
          'status': SpotSponsorshipLead.defaultStatus,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return docRef.id;
      } catch (_) {
        // Fall through to local receipt so an offline or uninitialized session
        // never strands a valid B2B inquiry.
      }
    }

    final fallbackId = sanitized.id.trim().isNotEmpty
        ? sanitized.id.trim()
        : _generateLocalReceiptId(sanitized.citySlug);
    final recorded = sanitized.copyWith(
      id: fallbackId,
      status: SpotSponsorshipLead.defaultStatus,
    );
    _localReceipts.add(recorded);
    return fallbackId;
  }
}

/// Riverpod provider exposing [SpotSponsorshipRepository] for B2B Culture Spot
/// sponsorship lead submission. Override in tests with a fake repository.
final Provider<SpotSponsorshipRepository> spotSponsorshipRepositoryProvider =
    Provider<SpotSponsorshipRepository>((Ref ref) {
      return FirestoreSpotSponsorshipRepository();
    });
