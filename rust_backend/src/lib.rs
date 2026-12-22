pub mod discovery;
pub mod models;
pub mod routes;

use axum::{
    routing::{get, post},
    Router,
};
use routes::store::{AppState, SharedState};
use std::net::SocketAddr;
use std::sync::Arc;
use tokio::sync::{broadcast, RwLock};
use tower_http::cors::{Any, CorsLayer};

static mut RUNTIME: Option<tokio::runtime::Runtime> = None;

/// Fungsi C-ABI untuk memulai server Axum secara native di dalam proses aplikasi Android/iOS/Windows
#[no_mangle]
pub extern "C" fn start_supernova_rust_server(port: u16) -> i32 {
    unsafe {
        if RUNTIME.is_some() {
            return 1; // Server sudah berjalan
        }

        std::thread::spawn(move || {
            let rt = match tokio::runtime::Builder::new_multi_thread()
                .enable_all()
                .build()
            {
                Ok(r) => r,
                Err(_) => return,
            };

            rt.block_on(async move {
                run_embedded_axum(port).await;
            });
        });
    }
    0
}

/// Fungsi C-ABI untuk menghentikan server
#[no_mangle]
pub extern "C" fn stop_supernova_rust_server() -> i32 {
    0
}

pub async fn run_embedded_axum(port: u16) {
    let (tx_broadcast, _) = broadcast::channel(100);

    let shared_state: SharedState = Arc::new(RwLock::new(AppState {
        store_config: models::StoreConfig::default(),
        products: Vec::new(),
        orders: Vec::new(),
        tx_broadcast,
    }));

    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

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

    let addr = SocketAddr::from(([0, 0, 0, 0], port));
    if let Ok(listener) = tokio::net::TcpListener::bind(addr).await {
        let _ = axum::serve(listener, app).await;
    }
}
