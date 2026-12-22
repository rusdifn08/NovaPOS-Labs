pub mod api;
pub mod db;
pub mod vision;

pub use api::scanner_api::*;
pub use db::catalog_vec::{CatalogVectorDb, ProductMetadata, EMBEDDING_DIM};
pub use vision::pipeline::{CascadeDetectionResult, CascadeVisionPipeline, NormalizedRect, YoloProposal};
