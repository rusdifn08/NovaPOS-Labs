import 'package:flutter/foundation.dart';

/// Konfigurasi dan identitas toko offline, tersimpan secara reaktif
/// dan dapat diubah secara langsung dari menu Pengaturan.
class StoreSettings {
  const StoreSettings({
    this.storeName = 'Supernova Mart & Resto',
    this.tagline = 'Solusi POS & ERP Offline Terpadu',
    this.address = 'Jl. Boulevard Raya Blok A4 No. 12, Jakarta',
    this.phone = '0812-8899-7700',
    this.receiptHeader = 'Selamat Datang di Supernova Mart!',
    this.receiptFooter = 'Terima kasih atas kunjungan Anda.\nBarang yang sudah dibeli tidak dapat ditukar.',
    this.cashierName = 'Andi Pratama',
    this.cashierRole = 'Head Cashier & Supervisor',
    this.cashierShift = 'Shift 1 (Pagi)',
    this.taxRate = 11.0,
    this.enableTax = true,
    this.serviceChargeRate = 5.0,
    this.enableServiceCharge = false,
    this.currencySymbol = 'Rp',
    this.paperSize = '58mm',
    this.soundEffects = true,
    this.hapticFeedback = true,
    this.voidPinRequired = true,
    this.nodeRole = 'Master Server (POS Utama)',
    this.rustBackendPort = 8080,
    this.discoveryPort = 8888,
    this.autoSyncIntervalSeconds = 15,
  });

  final String storeName;
  final String tagline;
  final String address;
  final String phone;
  final String receiptHeader;
  final String receiptFooter;
  final String cashierName;
  final String cashierRole;
  final String cashierShift;
  final double taxRate;
  final bool enableTax;
  final double serviceChargeRate;
  final bool enableServiceCharge;
  final String currencySymbol;
  final String paperSize;
  final bool soundEffects;
  final bool hapticFeedback;
  final bool voidPinRequired;
  final String nodeRole;
  final int rustBackendPort;
  final int discoveryPort;
  final int autoSyncIntervalSeconds;

  StoreSettings copyWith({
    String? storeName,
    String? tagline,
    String? address,
    String? phone,
    String? receiptHeader,
    String? receiptFooter,
    String? cashierName,
    String? cashierRole,
    String? cashierShift,
    double? taxRate,
    bool? enableTax,
    double? serviceChargeRate,
    bool? enableServiceCharge,
    String? currencySymbol,
    String? paperSize,
    bool? soundEffects,
    bool? hapticFeedback,
    bool? voidPinRequired,
    String? nodeRole,
    int? rustBackendPort,
    int? discoveryPort,
    int? autoSyncIntervalSeconds,
  }) {
    return StoreSettings(
      storeName: storeName ?? this.storeName,
      tagline: tagline ?? this.tagline,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      receiptHeader: receiptHeader ?? this.receiptHeader,
      receiptFooter: receiptFooter ?? this.receiptFooter,
      cashierName: cashierName ?? this.cashierName,
      cashierRole: cashierRole ?? this.cashierRole,
      cashierShift: cashierShift ?? this.cashierShift,
      taxRate: taxRate ?? this.taxRate,
      enableTax: enableTax ?? this.enableTax,
      serviceChargeRate: serviceChargeRate ?? this.serviceChargeRate,
      enableServiceCharge: enableServiceCharge ?? this.enableServiceCharge,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      paperSize: paperSize ?? this.paperSize,
      soundEffects: soundEffects ?? this.soundEffects,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      voidPinRequired: voidPinRequired ?? this.voidPinRequired,
      nodeRole: nodeRole ?? this.nodeRole,
      rustBackendPort: rustBackendPort ?? this.rustBackendPort,
      discoveryPort: discoveryPort ?? this.discoveryPort,
      autoSyncIntervalSeconds:
          autoSyncIntervalSeconds ?? this.autoSyncIntervalSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
        'storeName': storeName,
        'tagline': tagline,
        'address': address,
        'phone': phone,
        'receiptHeader': receiptHeader,
        'receiptFooter': receiptFooter,
        'cashierName': cashierName,
        'cashierRole': cashierRole,
        'cashierShift': cashierShift,
        'taxRate': taxRate,
        'enableTax': enableTax,
        'serviceChargeRate': serviceChargeRate,
        'enableServiceCharge': enableServiceCharge,
        'currencySymbol': currencySymbol,
        'paperSize': paperSize,
        'soundEffects': soundEffects,
        'hapticFeedback': hapticFeedback,
        'voidPinRequired': voidPinRequired,
        'nodeRole': nodeRole,
        'rustBackendPort': rustBackendPort,
        'discoveryPort': discoveryPort,
        'autoSyncIntervalSeconds': autoSyncIntervalSeconds,
      };

  factory StoreSettings.fromJson(Map<String, dynamic> json) => StoreSettings(
        storeName: json['storeName'] as String? ?? 'Supernova Mart & Resto',
        tagline: json['tagline'] as String? ?? 'Solusi POS & ERP Offline Terpadu',
        address: json['address'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        receiptHeader: json['receiptHeader'] as String? ?? '',
        receiptFooter: json['receiptFooter'] as String? ?? '',
        cashierName: json['cashierName'] as String? ?? 'Andi Pratama',
        cashierRole:
            json['cashierRole'] as String? ?? 'Head Cashier & Supervisor',
        cashierShift: json['cashierShift'] as String? ?? 'Shift 1 (Pagi)',
        taxRate: (json['taxRate'] as num?)?.toDouble() ?? 11.0,
        enableTax: json['enableTax'] as bool? ?? true,
        serviceChargeRate:
            (json['serviceChargeRate'] as num?)?.toDouble() ?? 5.0,
        enableServiceCharge: json['enableServiceCharge'] as bool? ?? false,
        currencySymbol: json['currencySymbol'] as String? ?? 'Rp',
        paperSize: json['paperSize'] as String? ?? '58mm',
        soundEffects: json['soundEffects'] as bool? ?? true,
        hapticFeedback: json['hapticFeedback'] as bool? ?? true,
        voidPinRequired: json['voidPinRequired'] as bool? ?? true,
        nodeRole: json['nodeRole'] as String? ?? 'Master Server (POS Utama)',
        rustBackendPort: json['rustBackendPort'] as int? ?? 8080,
        discoveryPort: json['discoveryPort'] as int? ?? 8888,
        autoSyncIntervalSeconds: json['autoSyncIntervalSeconds'] as int? ?? 15,
      );
}

/// Global reactive singleton holder untuk StoreSettings
class StoreSettingsController extends ValueNotifier<StoreSettings> {
  StoreSettingsController._() : super(const StoreSettings());
  static final StoreSettingsController instance = StoreSettingsController._();

  void updateSettings(StoreSettings Function(StoreSettings current) updater) {
    value = updater(value);
  }

  void setStoreName(String newName) {
    value = value.copyWith(storeName: newName.trim());
  }

  void setCashier({String? name, String? role, String? shift}) {
    value = value.copyWith(
      cashierName: name?.trim(),
      cashierRole: role?.trim(),
      cashierShift: shift?.trim(),
    );
  }
}
