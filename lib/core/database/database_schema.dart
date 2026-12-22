abstract final class DatabaseSchema {
  static const version = 3;

  static const tables = <String, List<String>>{
    'roles': ['id', 'name', 'permissions_json'],
    'users': ['id', 'role_id', 'name', 'pin_hash', 'active'],
    'products': ['id', 'sku', 'name', 'category', 'type', 'price', 'stock'],
    'inventory_locations': ['id', 'name', 'type'],
    'stock_ledgers': [
      'id',
      'product_id',
      'location_id',
      'quantity_delta',
      'reason',
      'reference_id',
      'created_at'
    ],
    'transactions': [
      'id',
      'cashier_id',
      'status',
      'subtotal',
      'tax',
      'service_charge',
      'total',
      'payment_method',
      'created_at'
    ],
    'transaction_items': [
      'id',
      'transaction_id',
      'product_id',
      'quantity',
      'unit_price',
      'line_total',
      'modifier_json'
    ],
    'debts': [
      'id',
      'customer_id',
      'transaction_id',
      'original_amount',
      'remaining_amount',
      'due_at',
      'status'
    ],
    'debt_payments': [
      'id',
      'debt_id',
      'amount',
      'payment_method',
      'created_at'
    ],
    'payables': [
      'id',
      'supplier_id',
      'purchase_order_id',
      'original_amount',
      'remaining_amount',
      'due_at',
      'status'
    ],
    'payable_payments': [
      'id',
      'payable_id',
      'amount',
      'payment_method',
      'created_at'
    ],
    'audit_logs': [
      'id',
      'actor_id',
      'action',
      'entity',
      'entity_id',
      'metadata_json',
      'created_at'
    ],
    'petty_cash_entries': ['id', 'type', 'amount', 'description', 'created_at'],
    'shift_handovers': [
      'id',
      'cashier_id',
      'opening_cash',
      'expected_cash',
      'actual_cash',
      'difference',
      'created_at'
    ],
    // --- PRD Modul 4: CRM, Loyalty & Dynamic Pricing ---
    'customers': [
      'id',
      'name',
      'phone',
      'email',
      'tier',
      'points',
      'total_spend',
      'created_at'
    ],
    'promotions': [
      'id',
      'name',
      'type',
      'value',
      'min_purchase',
      'active',
      'starts_at',
      'ends_at'
    ],
    // --- PRD Modul 5: HRM & Payroll ---
    'employees': [
      'id',
      'user_id',
      'name',
      'role_name',
      'commission_pct',
      'active'
    ],
    'attendance': [
      'id',
      'employee_id',
      'type',
      'photo_path',
      'latitude',
      'longitude',
      'created_at'
    ],
    'commissions': [
      'id',
      'employee_id',
      'transaction_id',
      'amount',
      'created_at'
    ],
    // --- PRD Modul 2: Suppliers, PO & GRN ---
    'suppliers': ['id', 'name', 'phone', 'email', 'address', 'created_at'],
    'purchase_orders': [
      'id',
      'supplier_id',
      'status',
      'total',
      'ordered_at',
      'received_at'
    ],
    'purchase_order_items': [
      'id',
      'purchase_order_id',
      'product_id',
      'quantity',
      'unit_cost',
      'received_qty'
    ],
    // --- PRD Modul 2: BOM / Resep ---
    'bom_recipes': ['id', 'product_id', 'ingredient_id', 'quantity', 'unit'],
    // --- PRD Modul 1: Held Orders / Parkir Struk ---
    'held_orders': ['id', 'label', 'items_json', 'subtotal', 'created_at'],
    // --- PRD Modul 1: Void & Refund ---
    'void_requests': [
      'id',
      'transaction_id',
      'reason',
      'approved_by',
      'status',
      'created_at'
    ],
  };
}
