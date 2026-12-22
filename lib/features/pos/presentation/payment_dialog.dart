import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/entities/transaction.dart';
import '../domain/services/payment_calculator.dart';

class PaymentDialog extends StatefulWidget {
  const PaymentDialog({required this.total, super.key});
  final int total;

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  PaymentMethod method = PaymentMethod.cash;
  final amountController = TextEditingController();
  String? error;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void submit() {
    final paid = method == PaymentMethod.cash
        ? int.tryParse(
                amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0
        : widget.total;
    try {
      Navigator.of(context).pop(PaymentCalculator.calculate(
          method: method, total: widget.total, paidAmount: paid));
    } on Object catch (exception) {
      setState(
          () => error = exception.toString().replaceFirst('Bad state: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => ProDialog(
        title: const Text('Pembayaran'),
        content: SizedBox(
          width: 380,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total ${formatRupiah(widget.total)}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                DropdownButtonFormField<PaymentMethod>(
                  initialValue: method,
                  decoration:
                      const InputDecoration(labelText: 'Metode pembayaran'),
                  items: const [
                    PaymentMethod.cash,
                    PaymentMethod.qris,
                    PaymentMethod.debit
                  ]
                      .map((item) => DropdownMenuItem(
                          value: item,
                          child: Text({
                            'cash': 'Tunai',
                            'qris': 'QRIS',
                            'debit': 'Debit'
                          }[item.name]!)))
                      .toList(),
                  onChanged: (value) => setState(() {
                    method = value!;
                    error = null;
                  }),
                ),
                if (method == PaymentMethod.cash) ...[
                  const SizedBox(height: 12),
                  TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Nominal diterima', prefixText: 'Rp ')),
                ],
                if (error != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(error!,
                          style: const TextStyle(color: AppColors.danger))),
              ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(onPressed: submit, child: const Text('Konfirmasi'))
        ],
      );
}
