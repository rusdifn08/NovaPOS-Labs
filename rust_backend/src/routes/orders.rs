use crate::models::OrderTransaction;
use crate::routes::store::SharedState;
use axum::{extract::State, response::IntoResponse, Json};
use serde_json::json;

pub async fn get_orders(State(state): State<SharedState>) -> impl IntoResponse {
    let s = state.read().await;
    Json(json!({
        "total": s.orders.len(),
        "orders": s.orders.clone(),
    }))
}

pub async fn create_order(
    State(state): State<SharedState>,
    Json(order): Json<OrderTransaction>,
) -> impl IntoResponse {
    let mut s = state.write().await;
    let order_id = order.id.clone();
    s.orders.push(order.clone());

    // Broadcast instant order update to Kitchen Display & other connected terminals
    let _ = s.tx_broadcast.send(json!({
        "event": "NEW_ORDER",
        "order": order,
    }).to_string());

    Json(json!({
        "status": "created",
        "order_id": order_id,
        "total_orders": s.orders.len(),
    }))
}
