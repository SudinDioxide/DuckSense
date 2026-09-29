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
    };
  }
}

class CharityInfaqDistribution {
  final String id;
  final DateTime date;
  final String beneficiaryName;
  final String beneficiaryCategory; // 'Orphanage', 'B40 Community', 'School Meal Program', 'Elderly Care'
  final int quantityEggs;
  final String status; // 'DELIVERED', 'SCHEDULED'
  final String verifiedBy;
  final String? notes;

  CharityInfaqDistribution({
    required this.id,
    required this.date,
    required this.beneficiaryName,
    required this.beneficiaryCategory,
    required this.quantityEggs,
    required this.status,
    required this.verifiedBy,
    this.notes,
  });

  factory CharityInfaqDistribution.fromMap(Map<String, dynamic> map, String id) {
    return CharityInfaqDistribution(
      id: id,
      date: map['date'] != null
          ? DateTime.tryParse(map['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      beneficiaryName: map['beneficiary_name'] as String? ?? 'Community Center',
      beneficiaryCategory: map['beneficiary_category'] as String? ?? 'B40 Community',
      quantityEggs: (map['quantity_eggs'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'DELIVERED',
      verifiedBy: map['verified_by'] as String? ?? 'Farm Manager',
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'beneficiary_name': beneficiaryName,
      'beneficiary_category': beneficiaryCategory,
      'quantity_eggs': quantityEggs,
      'status': status,
      'verified_by': verifiedBy,
      'notes': notes,
    };
  }
}
