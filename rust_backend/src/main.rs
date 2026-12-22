mod discovery;
mod models;
mod routes;

use axum::{
    routing::{get, post},
    Router,
};
use routes::store::{AppState, SharedState};
use std::net::SocketAddr;
use std::sync::Arc;
use tokio::sync::{broadcast, RwLock};
use tower_http::cors::{Any, CorsLayer};

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt::init();

    println!("=======================================================");
    println!(" ⚡ SUPERNOVA POS — EMBEDDED RUST AXUM BACKEND SERVER");
    println!(" 100% OFFLINE LOCAL WIFI & LAN REAL-TIME ENGINE");
    println!("=======================================================");

    let (tx_broadcast, _) = broadcast::channel(100);

    let shared_state: SharedState = Arc::new(RwLock::new(AppState {
        store_config: models::StoreConfig::default(),
        products: Vec::new(),
        orders: Vec::new(),
        tx_broadcast,
    }));

    // Setup CORS agar bisa diakses oleh seluruh client di subnet WiFi
    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    // Setup Axum Router
    let app = Router::new()
        .route("/health", get(routes::health::health_check))
        .route("/api/v1/store", get(routes::store::get_store_config))
        .route("/api/v1/store", post(routes::store::update_store_config))
        .route("/api/v1/catalog", get(routes::catalog::get_catalog))
        .route("/api/v1/catalog/sync", post(routes::catalog::sync_catalog))
        .route("/api/v1/orders", get(routes::orders::get_orders))
        .route("/api/v1/orders", post(routes::orders::create_order))
        .route("/api/v1/sync/ws", get(routes::ws::ws_handler))
        .layer(cors)
        .with_state(shared_state);

    let port = std::env::var("PORT")
        .unwrap_or_else(|_| "8080".to_string())
        .parse::<u16>()
        .unwrap_or(8080);

    let discovery_port = 8888;
    let local_ip = local_ip_address::local_ip()
        .map(|ip| ip.to_string())
        .unwrap_or_else(|_| "127.0.0.1".to_string());

    println!("[Rust Engine] Server berjalan di: http://{}:{}", local_ip, port);
    println!("[Rust Engine] Port Auto-Discovery UDP: {}", discovery_port);

    // Jalankan UDP Discovery Beacon
    let beacon = models::DiscoveryBeacon {
        app: "supernova_pos".to_string(),
        node_id: uuid::Uuid::new_v4().to_string(),
        device_name: "Supernova Rust Master Server".to_string(),
        store_name: "Supernova Mart & Resto".to_string(),
        ip_address: local_ip.clone(),
        port,
        node_role: "Master Server (POS Utama)".to_string(),
        timestamp: chrono::Utc::now().timestamp(),
    };

    discovery::start_beacon_broadcast(beacon, discovery_port).await;
    discovery::start_beacon_listener(discovery_port, |peer| {
        println!("[Rust Discovery] Peer ditemukan: {} ({}:{}) - Role: {}", 
            peer.device_name, peer.ip_address, peer.port, peer.node_role);
    }).await;

    let addr = SocketAddr::from(([0, 0, 0, 0], port));
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();

    println!("[Rust Engine] Axum siap menerima koneksi dari kasir, KDS, & tablet...");
    axum::serve(listener, app).await.unwrap();
}
