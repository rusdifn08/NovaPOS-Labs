import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;
import '../domain/entities/employee.dart';

/// PRD Modul 5 — HRM: absensi, komisi otomatis, payroll prep.
class HrmPage extends StatelessWidget {
  const HrmPage({super.key});

  static const _employees = <Employee>[
    Employee(
        id: 'e1', name: 'Andi Pratama', roleName: 'Kasir', commissionPct: 0),
    Employee(
        id: 'e2', name: 'Rina Wijaya', roleName: 'Barber', commissionPct: 0.40),
    Employee(
        id: 'e3',
        name: 'Joko Susilo',
        roleName: 'Mekanik',
        commissionPct: 0.35),
  ];

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'Karyawan',
        subtitle: 'Absensi, komisi otomatis & persiapan payroll',
        child: ListView(
          children: [
            const SectionHeader(
                title: 'Absensi hari ini',
                subtitle: 'Masuk/pulang dengan selfie & GPS'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.login_rounded,
                  label: 'Clock In',
                  color: AppColors.success,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.logout_rounded,
                  label: 'Clock Out',
                  color: AppColors.danger,
                  onTap: () {},
                ),
              ),
            ]),
            const SizedBox(height: 24),
            const SectionHeader(
                title: 'Daftar karyawan',
                subtitle: 'Komisi diakumulasi otomatis per transaksi jasa'),
            const SizedBox(height: 12),
            ..._employees.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _EmployeeTile(employee: e),
                )),
          ],
        ),
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HoverCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w800, fontSize: 14)),
        ]),
      );
}

class _EmployeeTile extends StatelessWidget {
  const _EmployeeTile({required this.employee});
  final Employee employee;

  @override
  Widget build(BuildContext context) => HoverCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.paleBlue,
            child: Text(
              employee.name.characters.first,
              style: const TextStyle(
                  color: AppColors.brand, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(employee.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  employee.commissionPct > 0
                      ? '${employee.roleName} · komisi '
                          '${(employee.commissionPct * 100).toStringAsFixed(0)}%'
                      : employee.roleName,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (employee.commissionPct > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Komisi aktif',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 10,
                      fontWeight: FontWeight.w800)),
            ),
        ]),
      );
}
