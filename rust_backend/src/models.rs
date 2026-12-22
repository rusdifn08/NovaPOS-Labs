use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StoreConfig {
    pub store_name: String,
    pub tagline: String,
    pub address: String,
    pub phone: String,
    pub receipt_header: String,
    pub receipt_footer: String,
    pub tax_rate: f64,
    pub service_charge_rate: f64,
    pub currency_symbol: String,
    pub node_role: String,
}

impl Default for StoreConfig {
    fn default() -> Self {
        Self {
            store_name: "Supernova Mart & Resto".to_string(),
            tagline: "Solusi POS & ERP Offline Terpadu".to_string(),
            address: "Jl. Boulevard Raya Blok A4 No. 12, Jakarta".to_string(),
            phone: "0812-8899-7700".to_string(),
            receipt_header: "Selamat Datang di Supernova Mart!".to_string(),
            receipt_footer: "Terima kasih atas kunjungan Anda.".to_string(),
            tax_rate: 11.0,
            service_charge_rate: 5.0,
            currency_symbol: "Rp".to_string(),
            node_role: "Master Server (POS Utama)".to_string(),
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ProductItem {
    pub id: String,
    pub sku: String,
    pub barcode: String,
    pub name: String,
    pub brand: String,
    pub category: String,
    pub price: f64,
    pub cost: f64,
    pub stock: i32,
    pub unit: String,
    pub updated_at: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct OrderItem {
    pub product_id: String,
    pub name: String,
    pub quantity: i32,
    pub price: f64,
    pub notes: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct OrderTransaction {
    pub id: String,
    pub invoice_number: String,
    pub cashier_name: String,
    pub terminal_id: String,
    pub items: Vec<OrderItem>,
    pub subtotal: f64,
    pub tax: f64,
    pub total: f64,
    pub payment_method: String,
    pub status: String,
    pub created_at: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct KitchenOrder {
    pub order_id: String,
    pub table_number: Option<String>,
    pub items: Vec<OrderItem>,
    pub status: String, // "NEW", "PREPARING", "READY", "SERVED"
    pub created_at: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DiscoveryBeacon {
    pub app: String,
    pub node_id: String,
    pub device_name: String,
    pub store_name: String,
    pub ip_address: String,
    pub port: u16,
    pub node_role: String,
    pub timestamp: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SyncDelta {
    pub source_node_id: String,
    pub products: Vec<ProductItem>,
    pub orders: Vec<OrderTransaction>,
    pub timestamp: i64,
}
