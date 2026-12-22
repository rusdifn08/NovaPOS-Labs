/// PRD Modul 5 — HRM: karyawan, komisi otomatis, payroll prep.
class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.roleName,
    this.commissionPct = 0,
    this.active = true,
  });

  final String id;
  final String name;
  final String roleName;
  final double commissionPct; // 0.4 = 40% dari nilai jasa
  final bool active;

  Map<String, Object?> toRow() => {
        'id': id,
        'user_id': id,
        'name': name,
        'role_name': roleName,
        'commission_pct': commissionPct,
        'active': active ? 1 : 0,
      };

  factory Employee.fromRow(Map<String, Object?> r) => Employee(
        id: r['id'] as String,
        name: r['name'] as String,
        roleName: (r['role_name'] as String?) ?? 'Kasir',
        commissionPct: (r['commission_pct'] as num?)?.toDouble() ?? 0,
        active: (r['active'] as int?) == 1,
      );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.type,
    required this.at,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String employeeId;
  final String type; // 'in' | 'out'
  final DateTime at;
  final double? latitude;
  final double? longitude;

  Map<String, Object?> toRow() => {
        'id': id,
        'employee_id': employeeId,
        'type': type,
        'photo_path': '',
        'latitude': latitude,
        'longitude': longitude,
        'created_at': at.toIso8601String(),
      };
}
