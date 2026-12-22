use crate::models::ProductItem;
use crate::routes::store::SharedState;
use axum::{extract::State, response::IntoResponse, Json};
use serde_json::json;

pub async fn get_catalog(State(state): State<SharedState>) -> impl IntoResponse {
    let s = state.read().await;
    Json(json!({
        "total": s.products.len(),
        "products": s.products.clone(),
    }))
}

pub async fn sync_catalog(
    State(state): State<SharedState>,
    Json(incoming): Json<Vec<ProductItem>>,
) -> impl IntoResponse {
    let mut s = state.write().await;
    let mut added_count = 0;
    let mut updated_count = 0;

    for item in incoming {
        if let Some(existing) = s.products.iter_mut().find(|p| p.id == item.id) {
            if item.updated_at > existing.updated_at {
                *existing = item;
                updated_count += 1;
            }
        } else {
            s.products.push(item);
            added_count += 1;
        }
    }

    let _ = s.tx_broadcast.send(json!({
        "event": "CATALOG_UPDATED",
        "added": added_count,
        "updated": updated_count,
        "total": s.products.len(),
    }).to_string());

    Json(json!({
        "status": "success",
        "added": added_count,
        "updated": updated_count,
        "total": s.products.len(),
    }))
}
