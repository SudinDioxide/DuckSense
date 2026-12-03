import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import '../models/telemetry_model.dart';
import '../models/inventory_model.dart';
import '../models/alert_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  bool _isFirebaseInitialized = false;
  bool get isFirebaseInitialized => _isFirebaseInitialized;

  FirebaseDatabase? _rtdb;
  FirebaseFirestore? _firestore;

  Future<void> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _isFirebaseInitialized = true;
      } else {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        _isFirebaseInitialized = true;
      }

      if (_isFirebaseInitialized) {
        _rtdb = FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: 'https://ducksense-app-default-rtdb.asia-southeast1.firebasedatabase.app',
        );
        _firestore = FirebaseFirestore.instance;
      }
    } catch (e) {
      debugPrint('[FirebaseService] Running in Hybrid/Demo Simulator mode: $e');
      _isFirebaseInitialized = false;
    }
  }

  // Stream Telemetry from RTDB
  Stream<TelemetryData> streamTelemetry(String coopId) {
    if (_isFirebaseInitialized && _rtdb != null) {
      return _rtdb!
          .ref('coops/$coopId/telemetry')
          .onValue
          .map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          return TelemetryData.fromMap(data);
        }
        return _fallbackTelemetry();
      });
    }
    return Stream.periodic(const Duration(seconds: 5), (_) => _fallbackTelemetry());
  }

  // Stream Actuator State
  Stream<ActuatorState> streamActuatorState(String coopId) {
    if (_isFirebaseInitialized && _rtdb != null) {
      return _rtdb!
          .ref('coops/$coopId/actuators')
          .onValue
          .map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          return ActuatorState.fromMap(data);
        }
        return _fallbackActuator();
      });
    }
    return Stream.value(_fallbackActuator());
  }

  // Stream Fan Automation Thresholds from RTDB
  Stream<Map<String, double>?> streamConfig(String coopId) {
    if (_isFirebaseInitialized && _rtdb != null) {
      return _rtdb!.ref('coops/$coopId/config').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return null;
        return {
          'ammonia_warn': (data['ammonia_warn'] as num?)?.toDouble() ?? 20.0,
          'ammonia_hazard': (data['ammonia_hazard'] as num?)?.toDouble() ?? 25.0,
          'temp_warn': (data['temp_warn'] as num?)?.toDouble() ?? 32.0,
          'temp_hazard': (data['temp_hazard'] as num?)?.toDouble() ?? 35.0,
        };
      });
    }
    return const Stream.empty();
  }

  // Update Fan Automation Thresholds in RTDB
  Future<void> updateConfig(String coopId, Map<String, dynamic> config) async {
    if (_isFirebaseInitialized && _rtdb != null) {
      await _rtdb!.ref('coops/$coopId/config').update(config);
    }
  }

  // Update Manual Override & Exhaust Fan
  Future<void> setFanOverride({
    required String coopId,
    required bool manualOverride,
    required bool exhaustFan,
    int fanSpeed = 100,
  }) async {
    final payload = {
      'manual_override': manualOverride,
      'exhaust_fan': exhaustFan,
      'fan_speed': exhaustFan ? fanSpeed : 0,
      'mode': manualOverride ? 'MANUAL_OVERRIDE' : 'AUTOMATIC_AI',
      'last_updated': DateTime.now().toIso8601String(),
    };

    if (_isFirebaseInitialized && _rtdb != null) {
      await _rtdb!.ref('coops/$coopId/actuators').update(payload);
    }
  }

  // Stream Alerts from RTDB (with fallback to empty list)
  Stream<List<SystemAlert>> streamAlerts(String coopId) {
    if (_isFirebaseInitialized && _rtdb != null) {
      return _rtdb!.ref('coops/$coopId/alerts').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return <SystemAlert>[];
        final list = <SystemAlert>[];
        data.forEach((key, val) {
          if (val is Map) {
            list.add(SystemAlert.fromMap(val, key.toString()));
          }
        });
        list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return list;
      });
    }
    return Stream.value(<SystemAlert>[]);
  }

  // Stream Egg Collections from Firestore
  Stream<List<EggCollection>> streamEggCollections({String coopId = 'coop_alpha'}) {
    if (_isFirebaseInitialized && _firestore != null) {
      return _firestore!
          .collection('egg_collections')
          .where('coop_id', isEqualTo: coopId)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => EggCollection.fromMap(doc.data(), doc.id))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
      });
    }
    return const Stream.empty();
  }

  // Stream Commercial Sales from Firestore
  Stream<List<CommercialSale>> streamCommercialSales() {
    if (_isFirebaseInitialized && _firestore != null) {
      return _firestore!
          .collection('commercial_sales')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => CommercialSale.fromMap(doc.data(), doc.id))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
      });
    }
    return const Stream.empty();
  }

  // Stream Feed Silo Stock from Firestore
  Stream<double?> streamFeedStock(String coopId) {
    if (_isFirebaseInitialized && _firestore != null) {
      return _firestore!
          .collection('feed_silo')
          .doc(coopId)
          .snapshots()
          .map((snapshot) {
        if (!snapshot.exists) return null;
        final data = snapshot.data();
        return (data?['current_stock_kg'] as num?)?.toDouble();
      });
    }
    return const Stream.empty();
  }

  // Add Egg Collection to Firestore
  Future<void> addEggCollection(EggCollection collection) async {
    if (_isFirebaseInitialized && _firestore != null) {
      await _firestore!.collection('egg_collections').add(collection.toMap());
    }
  }

  // Add Commercial Sale to Firestore
  Future<void> addCommercialSale(CommercialSale sale) async {
    if (_isFirebaseInitialized && _firestore != null) {
      await _firestore!.collection('commercial_sales').add(sale.toMap());
    }
  }

  // Stream Duck Mortality Records from Firestore
  Stream<List<DuckMortalityRecord>> streamMortalityRecords({String coopId = 'coop_alpha'}) {
    if (_isFirebaseInitialized && _firestore != null) {
      return _firestore!
          .collection('duck_mortality')
          .where('coop_id', isEqualTo: coopId)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => DuckMortalityRecord.fromMap(doc.data(), doc.id))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
      });
    }
    return const Stream.empty();
  }

  // Add Duck Mortality Record to Firestore
  Future<void> addMortalityRecord(DuckMortalityRecord record) async {
    if (_isFirebaseInitialized && _firestore != null) {
      await _firestore!.collection('duck_mortality').add(record.toMap());
    }
  }

  // Stream All Users from Firestore
  Stream<List<AppUser>> streamUsers() {
    if (_isFirebaseInitialized && _firestore != null) {
      return _firestore!.collection('users').snapshots().map((snapshot) {
        return snapshot.docs.map((doc) => AppUser.fromMap(doc.data(), doc.id)).toList();
      });
    }
    return const Stream.empty();
  }

  // Ensure default Manager and Caretaker exist in Firestore
  Future<void> ensureDefaultUsersSeeded() async {
    if (!_isFirebaseInitialized || _firestore == null) return;
    try {
      final snap = await _firestore!.collection('users').limit(1).get();
      if (snap.docs.isEmpty) {
        final manager = AppUser(
          uid: 'user_mgr_01',
          email: 'manager@dusksense.org',
          displayName: 'Ustaz Azman',
          role: UserRole.farmManager,
          assignedCoopId: 'coop_alpha',
          phone: '+6012-3456789',
          staffId: 'DS-MGR-01',
          password: 'dusksense2026',
          biodata: 'Farm Director at Nur Iman Orphanage Farm. Authorized for commercial egg revenue, feed replenishment orders, and alert approvals.',
          createdAt: DateTime(2026, 1, 1),
        );
        final caretaker = AppUser(
          uid: 'user_care_02',
          email: 'caretaker@dusksense.org',
          displayName: 'Pak Raden',
          role: UserRole.caretaker,
          assignedCoopId: 'coop_alpha',
          phone: '+6019-8765432',
          staffId: 'DS-CR-02',
          password: 'dusksense2026',
          biodata: 'Head Caretaker. Responsible for daily flock feeding, nest inspection, egg collection logs, and responding to alarms.',
          createdAt: DateTime(2026, 1, 5),
        );
        await saveUserProfile(manager);
        await saveUserProfile(caretaker);
        debugPrint('[FirebaseService] Seeded default users into Firestore.');
      }
    } catch (e) {
      debugPrint('[FirebaseService] ensureDefaultUsersSeeded notice: $e');
    }
  }

  // Look up a user directly from Firestore by email
  Future<AppUser?> getUserByEmail(String email) async {
    if (!_isFirebaseInitialized || _firestore == null) return null;
    try {
      final snap = await _firestore!
          .collection('users')
          .where('email', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        return AppUser.fromMap(snap.docs.first.data(), snap.docs.first.id);
      }
    } catch (e) {
      debugPrint('[FirebaseService] getUserByEmail notice: $e');
    }
    return null;
  }

  // Save or Update Staff Profile in Firestore
  Future<void> saveUserProfile(AppUser user) async {
    if (_isFirebaseInitialized && _firestore != null) {
      await _firestore!.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
    }
  }

  // Delete Staff Profile from Firestore
  Future<void> deleteUser(String uid) async {
    if (_isFirebaseInitialized && _firestore != null) {
      await _firestore!.collection('users').doc(uid).delete();
    }
  }

  TelemetryData _fallbackTelemetry() {
    return TelemetryData(
      temperatureC: 29.8,
      humidityRh: 64.5,
      ammoniaPpm: 14.8,
      timestamp: DateTime.now(),
      predatorConfidence: 0.02,
      predatorDetected: false,
    );
  }

  ActuatorState _fallbackActuator() {
    return ActuatorState(
      exhaustFan: false,
      fanSpeed: 0,
      siren: false,
      manualOverride: false,
      mode: 'AUTOMATIC_AI',
      lastUpdated: DateTime.now(),
    );
  }
}
