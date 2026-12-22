/// PRD Modul 1 — Void/Refund dengan otorisasi PIN manajer + audit trail.
enum VoidStatus { pending, approved, rejected }

class VoidRequest {
  const VoidRequest({
    required this.id,
    required this.transactionId,
    required this.reason,
    required this.createdAt,
    this.status = VoidStatus.pending,
    this.approvedBy,
  });

  final String id;
  final String transactionId;
  final String reason;
  final VoidStatus status;
  final String? approvedBy;
  final DateTime createdAt;

  Map<String, Object?> toRow() => {
        'id': id,
        'transaction_id': transactionId,
        'reason': reason,
        'approved_by': approvedBy,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
      };

  factory VoidRequest.fromRow(Map<String, Object?> r) => VoidRequest(
        id: r['id'] as String,
        transactionId: r['transaction_id'] as String,
        reason: r['reason'] as String,
        approvedBy: r['approved_by'] as String?,
        status: VoidStatus.values.firstWhere(
          (s) => s.name == r['status'],
          orElse: () => VoidStatus.pending,
        ),
        createdAt: DateTime.parse(r['created_at'] as String),
      );
}
