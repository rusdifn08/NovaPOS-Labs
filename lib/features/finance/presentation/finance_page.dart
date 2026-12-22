import 'package:flutter/material.dart';
import '../../../core/database/local_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../../shared/atoms/supernova_icons.dart';
import '../../dashboard/presentation/app_shell.dart';
import '../../../core/utils/currency_formatter.dart';
import '../data/local_finance_repository.dart';
import '../data/local_debt_repository.dart';
import '../domain/entities/petty_cash_entry.dart';
import '../domain/entities/payable.dart';
import '../domain/services/payable_service.dart';
import '../data/local_payable_repository.dart';
import '../domain/entities/debt.dart';
import '../domain/services/debt_service.dart';
import '../domain/services/finance_service.dart';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  final db = InMemoryLocalDatabase();
  late final FinanceService service;
  late final DebtService debtService;
  late final PayableService payableService;

  List<PettyCashEntry> entries = [];
  List<Debt> debts = [];
  List<Payable> payables = [];
  bool loading = true;
  int activeTab = 0; // 0: Kas Kecil, 1: Piutang Pelanggan, 2: Hutang Supplier

  @override
  void initState() {
    super.initState();
    service = FinanceService(LocalFinanceRepository(db));
    debtService = DebtService(LocalDebtRepository(db));
    payableService = PayableService(LocalPayableRepository(db));
    _load();
  }

  Future<void> _load() async {
    await db.initialize();
    entries = await service.repository.getCashEntries();
    debts = await debtService.getOpenDebts();
    payables = await payableService.getOpenPayables();
    if (mounted) setState(() => loading = false);
  }

  // Professional Dialog for Kas Masuk / Kas Keluar
  Future<void> _add(PettyCashType type) async {
    int amount = 0;
    String category = type == PettyCashType.income ? 'Modal Kasir Tambahan' : 'Operasional Toko';
    final TextEditingController descController = TextEditingController();

    final incomeCategories = [
      'Modal Kasir Tambahan',
      'Setoran Tunai Toko',
      'Pendapatan Non-Kasir',
      'Koreksi Kas Lebih',
      'Lain-lain',
    ];

    final expenseCategories = [
      'Operasional Toko',
      'Beli Kantong Plastik / Kresek',
      'Air Galon & Listrik',
      'Uang Kebersihan & Keamanan',
      'Konsumsi / Makan Karyawan',
      'Transportasi & BBM',
      'Lain-lain',
    ];

    final categories = type == PettyCashType.income ? incomeCategories : expenseCategories;
    final isIncome = type == PettyCashType.income;
    final color = isIncome ? AppColors.success : AppColors.danger;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return ProDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SupernovaIcon(
                    type: isIncome ? SupernovaIconType.cashIn : SupernovaIconType.cashOut,
                    size: 24,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isIncome ? 'Catat Kas Masuk (+)' : 'Catat Kas Keluar (-)',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        isIncome ? 'Pemasukan kas kecil operasional' : 'Pengeluaran kas kecil operasional',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nominal Banner Display
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: color.withAlpha(16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withAlpha(45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nominal Kas', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(
                            formatRupiah(amount),
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: color,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick Denomination Increments
                    const Text('Tambah Cepat Nominal', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _QuickChip(
                          label: '+Rp 10.000',
                          onTap: () => setModalState(() => amount += 10000),
                        ),
                        _QuickChip(
                          label: '+Rp 20.000',
                          onTap: () => setModalState(() => amount += 20000),
                        ),
                        _QuickChip(
                          label: '+Rp 50.000',
                          onTap: () => setModalState(() => amount += 50000),
                        ),
                        _QuickChip(
                          label: '+Rp 100.000',
                          onTap: () => setModalState(() => amount += 100000),
                        ),
                        _QuickChip(
                          label: '+Rp 500.000',
                          onTap: () => setModalState(() => amount += 500000),
                        ),
                        _QuickChip(
                          label: 'Reset 0',
                          color: AppColors.muted,
                          onTap: () => setModalState(() => amount = 0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Category Selection
                    const Text('Kategori Transaksi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      isExpanded: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)))).toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => category = v);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Description
                    const Text('Keterangan / Keperluan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descController,
                      decoration: InputDecoration(
                        hintText: 'Contoh: Beli kresek ukuran sedang 5 pack',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: color),
                onPressed: amount <= 0
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: Text('Simpan ${isIncome ? 'Kas Masuk' : 'Kas Keluar'}'),
              ),
            ],
          );
        },
      ),
    );

    if (result == true && amount > 0) {
      final desc = descController.text.trim().isEmpty ? category : '$category - ${descController.text.trim()}';
      try {
        await service.recordCash(
          type: type,
          amount: amount,
          description: desc,
        );
        _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Berhasil mencatat ${isIncome ? 'Kas Masuk' : 'Kas Keluar'} ${formatRupiah(amount)}'),
              backgroundColor: color,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
    descController.dispose();
  }

  // Professional Dialog for Piutang Pelanggan
  Future<void> _addDebt() async {
    final customerController = TextEditingController();
    int amount = 0;
    int dueDays = 14;

    final customerSuggestions = [
      'Warung Bu Joko',
      'Kantin Bu Dewi',
      'Pak RT Heri',
      'Bpk Ahmad (Catering)',
      'Ibu Rina (Langganan)',
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return ProDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const SupernovaIcon(
                    type: SupernovaIconType.receivable,
                    size: 24,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Catat Piutang Pelanggan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text('Tagihan kas bon penjualan tempo', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nominal Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.brand.withAlpha(16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.brand.withAlpha(45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nominal Tagihan Piutang', style: TextStyle(fontSize: 11, color: AppColors.brand, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(
                            formatRupiah(amount),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.brand,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Quick Chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _QuickChip(label: '+20rb', onTap: () => setModalState(() => amount += 20000)),
                        _QuickChip(label: '+50rb', onTap: () => setModalState(() => amount += 50000)),
                        _QuickChip(label: '+100rb', onTap: () => setModalState(() => amount += 100000)),
                        _QuickChip(label: '+250rb', onTap: () => setModalState(() => amount += 250000)),
                        _QuickChip(label: '+500rb', onTap: () => setModalState(() => amount += 500000)),
                        _QuickChip(label: 'Reset', color: AppColors.muted, onTap: () => setModalState(() => amount = 0)),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Customer Name
                    const Text('Nama Pelanggan / Warung', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: customerController,
                      decoration: InputDecoration(
                        hintText: 'Ketik atau pilih pelanggan...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: customerSuggestions.map((s) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(s, style: const TextStyle(fontSize: 11)),
                            onPressed: () {
                              customerController.text = s;
                              setModalState(() {});
                            },
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Due date selector
                    const Text('Jangka Waktu Jatuh Tempo', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _DueDaysPill(days: 7, selected: dueDays == 7, onTap: () => setModalState(() => dueDays = 7)),
                        const SizedBox(width: 8),
                        _DueDaysPill(days: 14, selected: dueDays == 14, onTap: () => setModalState(() => dueDays = 14)),
                        const SizedBox(width: 8),
                        _DueDaysPill(days: 30, selected: dueDays == 30, onTap: () => setModalState(() => dueDays = 30)),
                        const SizedBox(width: 8),
                        _DueDaysPill(days: 60, selected: dueDays == 60, onTap: () => setModalState(() => dueDays = 60)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: amount <= 0 || customerController.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('Simpan Piutang'),
              ),
            ],
          );
        },
      ),
    );

    if (result == true && amount > 0 && customerController.text.isNotEmpty) {
      try {
        await debtService.createDebt(
          customerId: customerController.text.trim(),
          amount: amount,
          dueAt: DateTime.now().add(Duration(days: dueDays)),
        );
        _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Piutang ${customerController.text} (${formatRupiah(amount)}) tercatat.'),
              backgroundColor: AppColors.brand,
            ),
          );
        }
      } catch (_) {}
    }
    customerController.dispose();
  }

  // Professional Dialog for Hutang Supplier
  Future<void> _addPayable() async {
    final supplierController = TextEditingController();
    int amount = 0;
    int dueDays = 30;

    final supplierSuggestions = [
      'PT Indomarco Adi Prima (Indofood)',
      'Mayora Distributor Resmi',
      'Wings Food Logistik',
      'PT Tirta Investama (Danone Aqua)',
      'Unilever Supply Chain',
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return ProDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const SupernovaIcon(
                    type: SupernovaIconType.payable,
                    size: 24,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Catat Hutang Supplier', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      Text('Tagihan faktur pembelian barang tempo', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nominal Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withAlpha(16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.warning.withAlpha(45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nominal Faktur Hutang', style: TextStyle(fontSize: 11, color: AppColors.warning, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(
                            formatRupiah(amount),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Quick Chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _QuickChip(label: '+500rb', onTap: () => setModalState(() => amount += 500000)),
                        _QuickChip(label: '+1 Juta', onTap: () => setModalState(() => amount += 1000000)),
                        _QuickChip(label: '+2.5 Juta', onTap: () => setModalState(() => amount += 2500000)),
                        _QuickChip(label: '+5 Juta', onTap: () => setModalState(() => amount += 5000000)),
                        _QuickChip(label: 'Reset', color: AppColors.muted, onTap: () => setModalState(() => amount = 0)),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Supplier Name
                    const Text('Nama Distributor / Supplier', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: supplierController,
                      decoration: InputDecoration(
                        hintText: 'Ketik nama supplier...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: supplierSuggestions.map((s) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(s, style: const TextStyle(fontSize: 11)),
                            onPressed: () {
                              supplierController.text = s;
                              setModalState(() {});
                            },
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Due date selector
                    const Text('Jangka Waktu Jatuh Tempo', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _DueDaysPill(days: 14, selected: dueDays == 14, onTap: () => setModalState(() => dueDays = 14)),
                        const SizedBox(width: 8),
                        _DueDaysPill(days: 30, selected: dueDays == 30, onTap: () => setModalState(() => dueDays = 30)),
                        const SizedBox(width: 8),
                        _DueDaysPill(days: 45, selected: dueDays == 45, onTap: () => setModalState(() => dueDays = 45)),
                        const SizedBox(width: 8),
                        _DueDaysPill(days: 60, selected: dueDays == 60, onTap: () => setModalState(() => dueDays = 60)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.warning),
                onPressed: amount <= 0 || supplierController.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('Simpan Hutang'),
              ),
            ],
          );
        },
      ),
    );

    if (result == true && amount > 0 && supplierController.text.isNotEmpty) {
      try {
        await payableService.createPayable(
          supplierId: supplierController.text.trim(),
          amount: amount,
          dueAt: DateTime.now().add(Duration(days: dueDays)),
        );
        _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Hutang ke ${supplierController.text} (${formatRupiah(amount)}) tercatat.'),
              backgroundColor: AppColors.warning,
            ),
          );
        }
      } catch (_) {}
    }
    supplierController.dispose();
  }

  Future<void> _payDebt(Debt debt) async {
    final controller = TextEditingController(text: '${debt.remainingAmount}');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => ProDialog(
        title: Text('Pelunasan Cicilan · ${debt.customerId}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.paleBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sisa Piutang Saat Ini:', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(formatRupiah(debt.remainingAmount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal pembayaran yang diterima',
                prefixText: 'Rp ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                await debtService.pay(debt: debt, amount: int.parse(controller.text));
                if (dialogCtx.mounted) Navigator.pop(dialogCtx, true);
              } catch (_) {}
            },
            child: const Text('Konfirmasi Terima Bayar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == true) _load();
  }

  Future<void> _payPayable(Payable payable) async {
    final controller = TextEditingController(text: '${payable.remainingAmount}');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => ProDialog(
        title: Text('Bayar Hutang Supplier · ${payable.supplierId}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.paleBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sisa Tagihan Faktur:', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(formatRupiah(payable.remainingAmount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal yang dibayarkan ke supplier',
                prefixText: 'Rp ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                await payableService.pay(payable: payable, amount: int.parse(controller.text));
                if (dialogCtx.mounted) Navigator.pop(dialogCtx, true);
              } catch (_) {}
            },
            child: const Text('Konfirmasi Bayar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 680;

    // Summary calculations
    final totalPettyCash = entries.fold<int>(0, (sum, e) => sum + (e.type == PettyCashType.income ? e.amount : -e.amount));
    final totalReceivables = debts.fold<int>(0, (sum, d) => sum + d.remainingAmount);
    final totalPayables = payables.fold<int>(0, (sum, p) => sum + p.remainingAmount);

    return PageFrame(
      title: 'Keuangan & Kas Toko',
      subtitle: 'Kelola kas kecil, piutang pelanggan, dan hutang supplier secara rapi.',
      icon: Icons.account_balance_wallet_rounded,
      accent: AppColors.success,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(isCompact ? 16 : 24, 6, isCompact ? 16 : 24, 24),
              children: [
                // Top Summary Cards with Custom SVG Icons
                LayoutBuilder(builder: (context, box) {
                  final cards = [
                    _FinanceHeaderCard(
                      title: 'Saldo Kas Kecil',
                      value: formatRupiah(totalPettyCash),
                      subtitle: '${entries.length} riwayat mutasi',
                      customIcon: SupernovaIconType.pettyCash,
                      color: AppColors.success,
                    ),
                    _FinanceHeaderCard(
                      title: 'Total Piutang Pelanggan',
                      value: formatRupiah(totalReceivables),
                      subtitle: '${debts.length} tagihan belum lunas',
                      customIcon: SupernovaIconType.receivable,
                      color: AppColors.brand,
                    ),
                    _FinanceHeaderCard(
                      title: 'Hutang Dagang Supplier',
                      value: formatRupiah(totalPayables),
                      subtitle: '${payables.length} faktur tempo aktif',
                      customIcon: SupernovaIconType.payable,
                      color: AppColors.warning,
                    ),
                  ];

                  if (box.maxWidth < 750) {
                    return Column(
                      children: [
                        cards[0],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: cards[1]),
                            const SizedBox(width: 10),
                            Expanded(child: cards[2]),
                          ],
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[1]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[2]),
                    ],
                  );
                }),
                const SizedBox(height: 16),

                // Quick Action Buttons (+ Kas Masuk, + Kas Keluar)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Aksi Cepat Kas:',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.muted),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onPressed: () => _add(PettyCashType.income),
                        icon: const SupernovaIcon(type: SupernovaIconType.cashIn, size: 18, color: Colors.white),
                        label: const Text('+ Kas Masuk', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onPressed: () => _add(PettyCashType.expense),
                        icon: const SupernovaIcon(type: SupernovaIconType.cashOut, size: 18, color: Colors.white),
                        label: const Text('- Kas Keluar', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Category Tabs
                Row(
                  children: [
                    _TabChip(
                      label: 'Riwayat Kas Kecil (${entries.length})',
                      active: activeTab == 0,
                      onTap: () => setState(() => activeTab = 0),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Piutang Pelanggan (${debts.length})',
                      active: activeTab == 1,
                      onTap: () => setState(() => activeTab = 1),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Hutang Supplier (${payables.length})',
                      active: activeTab == 2,
                      onTap: () => setState(() => activeTab = 2),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Tab Content
                if (activeTab == 0) ...[
                  // Kas Kecil
                  if (entries.isEmpty)
                    const _EmptyBox(message: 'Belum ada transaksi kas kecil tercatat.')
                  else
                    ...entries.reversed.map((e) => _PettyCashTile(entry: e)),
                ] else if (activeTab == 1) ...[
                  // Piutang
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Piutang Tempo Pelanggan',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      FilledButton.icon(
                        onPressed: _addDebt,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tambah Piutang Baru'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (debts.isEmpty)
                    const _EmptyBox(message: 'Semua tagihan piutang pelanggan sudah lunas.')
                  else
                    ...debts.map((debt) => _DebtTile(debt: debt, onPay: () => _payDebt(debt))),
                ] else ...[
                  // Hutang
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Hutang Faktur Supplier',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.warning),
                        onPressed: _addPayable,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Catat Hutang Baru'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (payables.isEmpty)
                    const _EmptyBox(message: 'Tidak ada hutang tagihan supplier yang aktif.')
                  else
                    ...payables.map((payable) => _PayableTile(payable: payable, onPay: () => _payPayable(payable))),
                ],
              ],
            ),
    );
  }
}

class _FinanceHeaderCard extends StatelessWidget {
  const _FinanceHeaderCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.customIcon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final SupernovaIconType customIcon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withAlpha(190)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SupernovaIcon(type: customIcon, size: 24, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -0.3)),
                Text(subtitle, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.brand : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? AppColors.brand : AppColors.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _PettyCashTile extends StatelessWidget {
  const _PettyCashTile({required this.entry});

  final PettyCashEntry entry;

  @override
  Widget build(BuildContext context) {
    final isIncome = entry.type == PettyCashType.income;
    final color = isIncome ? AppColors.success : AppColors.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.description,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')} · ${isIncome ? 'Kas Masuk' : 'Kas Keluar'}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'}${formatRupiah(entry.amount)}',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtTile extends StatelessWidget {
  const _DebtTile({required this.debt, required this.onPay});

  final Debt debt;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final isOverdue = debt.status == DebtStatus.overdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isOverdue ? AppColors.danger.withAlpha(80) : AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isOverdue ? AppColors.danger : AppColors.brand).withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOverdue ? Icons.warning_rounded : Icons.person_rounded,
              color: isOverdue ? AppColors.danger : AppColors.brand,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.customerId,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                Text(
                  'Jatuh tempo: ${debt.dueAt.day}/${debt.dueAt.month}/${debt.dueAt.year} · Tagihan Awal: ${formatRupiah(debt.originalAmount)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(debt.remainingAmount),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isOverdue ? AppColors.danger : AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              OutlinedButton(
                onPressed: onPay,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Bayar Cicilan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayableTile extends StatelessWidget {
  const _PayableTile({required this.payable, required this.onPay});

  final Payable payable;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final isOverdue = payable.status == PayableStatus.overdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isOverdue ? AppColors.danger.withAlpha(80) : AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.warning.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_shipping_rounded, color: AppColors.warning, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payable.supplierId,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                Text(
                  'Jatuh tempo: ${payable.dueAt.day}/${payable.dueAt.month}/${payable.dueAt.year} · Tagihan Awal: ${formatRupiah(payable.originalAmount)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(payable.remainingAmount),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isOverdue ? AppColors.danger : AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              FilledButton.tonal(
                onPressed: onPay,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Bayar Tagihan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.onTap,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.brand;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: c.withAlpha(16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.withAlpha(45)),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c),
        ),
      ),
    );
  }
}

class _DueDaysPill extends StatelessWidget {
  const _DueDaysPill({
    required this.days,
    required this.selected,
    required this.onTap,
  });

  final int days;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.brand : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? AppColors.brand : AppColors.line),
          ),
          child: Text(
            '$days Hari',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
