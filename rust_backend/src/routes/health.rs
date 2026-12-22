use axum::{response::IntoResponse, Json};
use serde_json::json;

pub async fn health_check() -> impl IntoResponse {
    Json(json!({
        "status": "healthy",
        "engine": "Rust Axum High-Performance Engine",
        "version": "0.1.0",
        "mode": "100% Offline Local WiFi",
        "timestamp": chrono::Utc::now().to_rfc3339(),
    }))
}
