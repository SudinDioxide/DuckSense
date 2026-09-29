import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/telemetry_model.dart';
import '../models/inventory_model.dart';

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
        await Firebase.initializeApp();
        _isFirebaseInitialized = true;
      }

      if (_isFirebaseInitialized) {
        _rtdb = FirebaseDatabase.instance;
        _firestore = FirebaseFirestore.instance;
      }
    } catch (e) {
      debugPrint('⚠️ [FirebaseService] Running in Hybrid/Demo Simulator mode: $e');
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

  // Add Charity Infaq Distribution to Firestore
  Future<void> addCharityInfaq(CharityInfaqDistribution infaq) async {
    if (_isFirebaseInitialized && _firestore != null) {
      await _firestore!.collection('charity_infaq').add(infaq.toMap());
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
