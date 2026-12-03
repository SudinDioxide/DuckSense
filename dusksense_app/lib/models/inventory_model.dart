class EggCollection {
  final String id;
  final String coopId;
  final DateTime date;
  final int totalEggs;
  final int goodEggs;
  final int damagedEggs;
  final String loggedBy;
  final String? notes;

  EggCollection({
    required this.id,
    required this.coopId,
    required this.date,
    required this.totalEggs,
    required this.goodEggs,
    required this.damagedEggs,
    required this.loggedBy,
    this.notes,
  });

  factory EggCollection.fromMap(Map<String, dynamic> map, String id) {
    return EggCollection(
      id: id,
      coopId: map['coop_id'] as String? ?? 'coop_alpha',
      date: map['date'] != null
          ? DateTime.tryParse(map['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      totalEggs: (map['total_eggs'] as num?)?.toInt() ?? 0,
      goodEggs: (map['good_eggs'] as num?)?.toInt() ?? 0,
      damagedEggs: (map['damaged_eggs'] as num?)?.toInt() ?? 0,
      loggedBy: map['logged_by'] as String? ?? 'Caretaker',
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'coop_id': coopId,
      'date': date.toIso8601String(),
      'total_eggs': totalEggs,
      'good_eggs': goodEggs,
      'damaged_eggs': damagedEggs,
      'logged_by': loggedBy,
      'notes': notes,
    };
  }
}

class CommercialSale {
  final String id;
  final DateTime date;
  final String buyerName;
  final int quantityEggs;
  final double unitPrice;
  final double totalAmount;
  final String paymentStatus; // 'PAID', 'PENDING'
  final String invoiceNo;
  final String recordedBy;
  final String? period;

  CommercialSale({
    required this.id,
    required this.date,
    required this.buyerName,
    required this.quantityEggs,
    required this.unitPrice,
    required this.totalAmount,
    required this.paymentStatus,
    required this.invoiceNo,
    required this.recordedBy,
    this.period,
  });

  factory CommercialSale.fromMap(Map<String, dynamic> map, String id) {
    return CommercialSale(
      id: id,
      date: map['date'] != null
          ? DateTime.tryParse(map['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      buyerName: map['buyer_name'] as String? ?? 'Wholesale Partner',
      quantityEggs: (map['quantity_eggs'] as num?)?.toInt() ?? 0,
      unitPrice: (map['unit_price'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: map['payment_status'] as String? ?? 'PAID',
      invoiceNo: map['invoice_no'] as String? ?? 'INV-001',
      recordedBy: map['recorded_by'] as String? ?? 'Farm Manager',
      period: map['period'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'buyer_name': buyerName,
      'quantity_eggs': quantityEggs,
      'unit_price': unitPrice,
      'total_amount': totalAmount,
      'payment_status': paymentStatus,
      'invoice_no': invoiceNo,
      'recorded_by': recordedBy,
      'period': period,
    };
  }
}

class DuckMortalityRecord {
  final String id;
  final String coopId;
  final DateTime date;
  final int count;
  final String cause;
  final String reportedBy;
  final String? notes;

  DuckMortalityRecord({
    required this.id,
    required this.coopId,
    required this.date,
    required this.count,
    required this.cause,
    required this.reportedBy,
    this.notes,
  });

  factory DuckMortalityRecord.fromMap(Map<String, dynamic> map, String id) {
    return DuckMortalityRecord(
      id: id,
      coopId: map['coop_id'] as String? ?? 'coop_alpha',
      date: map['date'] != null
          ? DateTime.tryParse(map['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      count: (map['count'] as num?)?.toInt() ?? 0,
      cause: map['cause'] as String? ?? 'Unknown',
      reportedBy: map['reported_by'] as String? ?? 'Caretaker',
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'coop_id': coopId,
      'date': date.toIso8601String(),
      'count': count,
      'cause': cause,
      'reported_by': reportedBy,
      'notes': notes,
    };
  }
}
