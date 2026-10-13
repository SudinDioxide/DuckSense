import 'package:flutter/material.dart';
import '../models/inventory_model.dart';
import '../services/firebase_service.dart';

class InventoryProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  final List<EggCollection> _eggCollections = [];
  final List<CommercialSale> _commercialSales = [];
  final List<CharityInfaqDistribution> _infaqDistributions = [];

  // Feed Stock Management
  double _currentFeedStockKg = 320.0; // Initial stock
  final double _feedPerDuckPerDayKg = 0.160; // 160g per duck

  List<EggCollection> get eggCollections => List.unmodifiable(_eggCollections);
  List<CommercialSale> get commercialSales => List.unmodifiable(_commercialSales);
  List<CharityInfaqDistribution> get infaqDistributions => List.unmodifiable(_infaqDistributions);
  double get currentFeedStockKg => _currentFeedStockKg;

  // Calculated Metrics
  int get totalEggsCollected => _eggCollections.fold(0, (sum, item) => sum + item.totalEggs);
  int get totalGoodEggs => _eggCollections.fold(0, (sum, item) => sum + item.goodEggs);
  int get totalDamagedEggs => _eggCollections.fold(0, (sum, item) => sum + item.damagedEggs);

  int get totalCommercialEggsSold => _commercialSales.fold(0, (sum, item) => sum + item.quantityEggs);
  double get totalCommercialRevenue => _commercialSales.fold(0.0, (sum, item) => sum + item.totalAmount);

  int get totalInfaqEggsDistributed => _infaqDistributions.fold(0, (sum, item) => sum + item.quantityEggs);
  int get infaqBeneficiariesCount => _infaqDistributions.length;

  int get currentEggInventoryBalance {
    return totalGoodEggs - (totalCommercialEggsSold + totalInfaqEggsDistributed);
  }

  // Feed Depletion Forecast
  int get daysFeedRemaining {
    const flockSize = 450;
    final dailyBurnKg = flockSize * _feedPerDuckPerDayKg;
    if (dailyBurnKg <= 0) return 0;
    return (_currentFeedStockKg / dailyBurnKg).floor();
  }

  DateTime get estimatedFeedDepletionDate {
    return DateTime.now().add(Duration(days: daysFeedRemaining));
  }

  InventoryProvider() {
    _seedHistoricalLedgers();
    _listenToFirebase();
  }

  void _listenToFirebase() {
    if (!_firebaseService.isFirebaseInitialized) return;

    _firebaseService.streamEggCollections(coopId: 'coop_alpha').listen((data) {
      if (data.isNotEmpty) {
        _eggCollections.clear();
        _eggCollections.addAll(data);
        notifyListeners();
      }
    });

    _firebaseService.streamCommercialSales().listen((data) {
      if (data.isNotEmpty) {
        _commercialSales.clear();
        _commercialSales.addAll(data);
        notifyListeners();
      }
    });

    _firebaseService.streamCharityInfaq().listen((data) {
      if (data.isNotEmpty) {
        _infaqDistributions.clear();
        _infaqDistributions.addAll(data);
        notifyListeners();
      }
    });

    _firebaseService.streamFeedStock('coop_alpha').listen((stock) {
      if (stock != null) {
        _currentFeedStockKg = stock;
        notifyListeners();
      }
    });
  }

  void _seedHistoricalLedgers() {
    final now = DateTime.now();

    // 7 days of egg collections
    for (int i = 7; i >= 1; i--) {
      final date = now.subtract(Duration(days: i));
      int total = 370 + (i * 7) % 35;
      int damaged = 8 + (i * 3) % 7;
      _eggCollections.add(EggCollection(
        id: 'egg_col_$i',
        coopId: 'coop_alpha',
        date: date,
        totalEggs: total,
        goodEggs: total - damaged,
        damagedEggs: damaged,
        loggedBy: 'Pak Raden (Caretaker)',
        notes: 'Morning coop collection at 08:30 AM',
      ));
    }

    // Commercial sales
    _commercialSales.addAll([
      CommercialSale(
        id: 'sale_01',
        date: now.subtract(const Duration(days: 6)),
        buyerName: 'Pasar Borong Selayang Wholesale',
        quantityEggs: 800,
        unitPrice: 0.55,
        totalAmount: 440.00,
        paymentStatus: 'PAID',
        invoiceNo: 'INV-2026-088',
        recordedBy: 'Ustaz Azman',
      ),
      CommercialSale(
        id: 'sale_02',
        date: now.subtract(const Duration(days: 3)),
        buyerName: 'Restoran Iktikaf Barakah',
        quantityEggs: 650,
        unitPrice: 0.58,
        totalAmount: 377.00,
        paymentStatus: 'PAID',
        invoiceNo: 'INV-2026-092',
        recordedBy: 'Ustaz Azman',
      ),
    ]);

    // Charity / Infaq Distributions
    _infaqDistributions.addAll([
      CharityInfaqDistribution(
        id: 'infaq_01',
        date: now.subtract(const Duration(days: 5)),
        beneficiaryName: 'Rumah Kasih Anak Yatim & Asnaf',
        beneficiaryCategory: 'Orphanage',
        quantityEggs: 300,
        status: 'DELIVERED',
        verifiedBy: 'Ustaz Azman',
        notes: 'Delivered for weekly protein sustenance meal program.',
      ),
      CharityInfaqDistribution(
        id: 'infaq_02',
        date: now.subtract(const Duration(days: 2)),
        beneficiaryName: 'Pusat Jagaan Warga Emas Nurul Iman',
        beneficiaryCategory: 'Elderly Care',
        quantityEggs: 240,
        status: 'DELIVERED',
        verifiedBy: 'Ustaz Azman',
        notes: 'Direct donation from NGO coop harvest.',
      ),
      CharityInfaqDistribution(
        id: 'infaq_03',
        date: now.subtract(const Duration(days: 1)),
        beneficiaryName: 'B40 Kitchen Food Basket Project',
        beneficiaryCategory: 'B40 Community',
        quantityEggs: 200,
        status: 'DELIVERED',
        verifiedBy: 'Pak Raden',
        notes: 'Distributed to 20 needy households in Kampung Melayu.',
      ),
    ]);
  }

  Future<void> logDailyCollection({
    required int goodEggs,
    required int damagedEggs,
    required String loggedBy,
    String? notes,
  }) async {
    final entry = EggCollection(
      id: 'egg_col_${DateTime.now().millisecondsSinceEpoch}',
      coopId: 'coop_alpha',
      date: DateTime.now(),
      totalEggs: goodEggs + damagedEggs,
      goodEggs: goodEggs,
      damagedEggs: damagedEggs,
      loggedBy: loggedBy,
      notes: notes,
    );

    _eggCollections.insert(0, entry);
    await _firebaseService.addEggCollection(entry);
    notifyListeners();
  }

  Future<void> recordCommercialSale({
    required String buyerName,
    required int quantityEggs,
    required double unitPrice,
    required String recordedBy,
    String? invoiceNo,
  }) async {
    final entry = CommercialSale(
      id: 'sale_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      buyerName: buyerName,
      quantityEggs: quantityEggs,
      unitPrice: unitPrice,
      totalAmount: quantityEggs * unitPrice,
      paymentStatus: 'PAID',
      invoiceNo: invoiceNo ?? 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      recordedBy: recordedBy,
    );

    _commercialSales.insert(0, entry);
    await _firebaseService.addCommercialSale(entry);
    notifyListeners();
  }

  Future<void> recordInfaqDistribution({
    required String beneficiaryName,
    required String beneficiaryCategory,
    required int quantityEggs,
    required String verifiedBy,
    String? notes,
  }) async {
    final entry = CharityInfaqDistribution(
      id: 'infaq_${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      beneficiaryName: beneficiaryName,
      beneficiaryCategory: beneficiaryCategory,
      quantityEggs: quantityEggs,
      status: 'DELIVERED',
      verifiedBy: verifiedBy,
      notes: notes,
    );

    _infaqDistributions.insert(0, entry);
    await _firebaseService.addCharityInfaq(entry);
    notifyListeners();
  }

  void restockFeed(double addedKg) {
    _currentFeedStockKg += addedKg;
    notifyListeners();
  }
}
