use crate::models::StoreConfig;
use axum::{
    extract::State,
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use std::sync::Arc;
use tokio::sync::RwLock;

pub type SharedState = Arc<RwLock<AppState>>;

pub struct AppState {
    pub store_config: StoreConfig,
    pub products: Vec<crate::models::ProductItem>,
    pub orders: Vec<crate::models::OrderTransaction>,
    pub tx_broadcast: tokio::sync::broadcast::Sender<String>,
}

pub async fn get_store_config(State(state): State<SharedState>) -> impl IntoResponse {
    let s = state.read().await;
    Json(s.store_config.clone())
}

pub async fn update_store_config(
    State(state): State<SharedState>,
    Json(payload): Json<StoreConfig>,
) -> impl IntoResponse {
    let mut s = state.write().await;
    s.store_config = payload.clone();
    (StatusCode.as_u16(), Json(s.store_config.clone()))
}
