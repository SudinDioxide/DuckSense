import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/inventory_model.dart';
import '../services/firebase_service.dart';

class InventoryProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  final List<EggCollection> _eggCollections = [];
  final List<CommercialSale> _commercialSales = [];
  final List<DuckMortalityRecord> _mortalityRecords = [];

  // Flock & Feed Stock Management
  int _initialFlockCount = 450;
  double _currentFeedStockKg = 320.0; // Initial stock
  final double _feedPerDuckPerDayKg = 0.160; // 160g per duck
  DateTime _lastFeedRestockDate = DateTime.now().subtract(const Duration(days: 5));

  List<EggCollection> get eggCollections => List.unmodifiable(_eggCollections);
  List<CommercialSale> get commercialSales => List.unmodifiable(_commercialSales);
  List<DuckMortalityRecord> get mortalityRecords => List.unmodifiable(_mortalityRecords);
  int get initialFlockCount => _initialFlockCount;
  int get totalDeadDucks => _mortalityRecords.fold(0, (sum, item) => sum + item.count);
  int get currentDuckCount => (_initialFlockCount - totalDeadDucks).clamp(0, 100000);
  double get currentFeedStockKg => _currentFeedStockKg;
  DateTime get lastFeedRestockDate => _lastFeedRestockDate;

  // Calculated Metrics
  int get totalEggsCollected => _eggCollections.fold(0, (sum, item) => sum + item.totalEggs);
  int get totalGoodEggs => _eggCollections.fold(0, (sum, item) => sum + item.goodEggs);
  int get totalDamagedEggs => _eggCollections.fold(0, (sum, item) => sum + item.damagedEggs);

  int get totalCommercialEggsSold => _commercialSales.fold(0, (sum, item) => sum + item.quantityEggs);
  double get totalCommercialRevenue => _commercialSales.fold(0.0, (sum, item) => sum + item.totalAmount);

  int get currentEggInventoryBalance {
    return totalGoodEggs - totalCommercialEggsSold;
  }

  // Feed Depletion Forecast
  int get daysFeedRemaining {
    final dailyBurnKg = currentDuckCount * _feedPerDuckPerDayKg;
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

    _firebaseService.streamFeedStock('coop_alpha').listen((stock) {
      if (stock != null) {
        _currentFeedStockKg = stock;
        notifyListeners();
      }
    });

    _firebaseService.streamMortalityRecords(coopId: 'coop_alpha').listen((data) {
      if (data.isNotEmpty) {
        _mortalityRecords.clear();
        _mortalityRecords.addAll(data);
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
    final fmt = DateFormat('dd MMM yyyy');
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
        period: '${fmt.format(now.subtract(const Duration(days: 7)))} - ${fmt.format(now.subtract(const Duration(days: 4)))}',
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
        period: '${fmt.format(now.subtract(const Duration(days: 3)))} - ${fmt.format(now)}',
      ),
    ]);
  }

  Future<void> logDailyCollection({
    required int goodEggs,
    required int damagedEggs,
    required String loggedBy,
    DateTime? date,
    String? notes,
  }) async {
    final entry = EggCollection(
      id: 'egg_col_${DateTime.now().millisecondsSinceEpoch}',
      coopId: 'coop_alpha',
      date: date ?? DateTime.now(),
      totalEggs: goodEggs + damagedEggs,
      goodEggs: goodEggs,
      damagedEggs: damagedEggs,
      loggedBy: loggedBy,
      notes: notes,
    );

    _eggCollections.insert(0, entry);
    _eggCollections.sort((a, b) => b.date.compareTo(a.date));
    await _firebaseService.addEggCollection(entry);
    notifyListeners();
  }

  Future<void> recordCommercialSale({
    required String buyerName,
    required int quantityEggs,
    required double unitPrice,
    required String recordedBy,
    DateTime? date,
    String? invoiceNo,
    String? period,
  }) async {
    final now = DateTime.now();
    final entry = CommercialSale(
      id: 'sale_${now.millisecondsSinceEpoch}',
      date: date ?? now,
      buyerName: buyerName,
      quantityEggs: quantityEggs,
      unitPrice: unitPrice,
      totalAmount: quantityEggs * unitPrice,
      paymentStatus: 'PAID',
      invoiceNo: invoiceNo ?? 'INV-${now.millisecondsSinceEpoch.toString().substring(7)}',
      recordedBy: recordedBy,
      period: period,
    );

    _commercialSales.insert(0, entry);
    _commercialSales.sort((a, b) => b.date.compareTo(a.date));
    await _firebaseService.addCommercialSale(entry);
    notifyListeners();
  }

  void restockFeed(double addedKg, {DateTime? restockDate}) {
    _currentFeedStockKg += addedKg;
    _lastFeedRestockDate = restockDate ?? DateTime.now();
    notifyListeners();
  }

  Future<void> reportDeadDuck({
    required int count,
    required String cause,
    required String reportedBy,
    DateTime? date,
    String? notes,
  }) async {
    if (count <= 0) return;
    final entry = DuckMortalityRecord(
      id: 'mort_${DateTime.now().millisecondsSinceEpoch}',
      coopId: 'coop_alpha',
      date: date ?? DateTime.now(),
      count: count,
      cause: cause,
      reportedBy: reportedBy,
      notes: notes,
    );

    _mortalityRecords.insert(0, entry);
    _mortalityRecords.sort((a, b) => b.date.compareTo(a.date));
    await _firebaseService.addMortalityRecord(entry);
    notifyListeners();
  }

  void setInitialFlockCount(int newCount) {
    if (newCount >= 0) {
      _initialFlockCount = newCount;
      notifyListeners();
    }
  }
}
