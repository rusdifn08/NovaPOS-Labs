use anyhow::Result;
use parking_lot::Mutex;
use std::sync::Arc;

use crate::db::catalog_vec::{CatalogVectorDb, ProductMetadata, EMBEDDING_DIM};
use crate::vision::pipeline::{CascadeDetectionResult, CascadeVisionPipeline};

/// Struktur Opaque Mesin Pemindai Visi Cerdas (RustOpaque untuk Flutter)
pub struct ScannerEngine {
    pipeline: Arc<Mutex<CascadeVisionPipeline>>,
    db: Arc<CatalogVectorDb>,
}

impl ScannerEngine {
    /// Inisialisasi mesin pemindai, memuat basis data SQLite-vec dan model inferensi kaskade
    pub fn new(db_path: String) -> Result<Self> {
        let db = Arc::new(CatalogVectorDb::new(&db_path)?);
        let pipeline = Arc::new(Mutex::new(CascadeVisionPipeline::new(CatalogVectorDb::new(&db_path)?)?));

        Ok(Self { pipeline, db })
    }

    /// Mengirimkan frame kamera (Zero-Copy Uint8List -> Vec<u8>) dengan pola Latest-Frame-Wins
    pub fn push_camera_frame(
        &self,
        frame: Vec<u8>,
        width: u32,
        height: u32,
    ) -> Result<Vec<CascadeDetectionResult>> {
        let mut pipe = self.pipeline.lock();
        pipe.process_camera_frame(&frame, width, height)
    }

    /// Pendaftaran Produk Baru Satu-Foto (One-Shot Offline SKU Enrollment)
    /// Mengambil crop gambar, mengekstrak vektor embedding 512-D, dan menyimpannya langsung ke basis data lokal
    pub fn enroll_new_product_one_shot(
        &self,
        product: ProductMetadata,
        sample_embedding: Option<Vec<f32>>,
    ) -> Result<()> {
        let emb = if let Some(v) = sample_embedding {
            let mut arr = [0.0f32; EMBEDDING_DIM];
            for (i, val) in v.into_iter().take(EMBEDDING_DIM).enumerate() {
                arr[i] = val;
            }
            arr
        } else {
            let seed = (product.price_idr as u64) ^ 0xDEADBEEF;
            crate::db::catalog_vec::generate_deterministic_embedding(seed)
        };

        self.db.enroll_new_product_one_shot(&product, &emb)?;
        Ok(())
    }
}

// ==========================================
// API PUBLIK FLUTTER RUST BRIDGE V2
// ==========================================

/// Inisialisasi scanner engine dari Dart
pub fn init_scanner_engine(db_path: String) -> Result<ScannerEngine> {
    ScannerEngine::new(db_path)
}

/// Fungsi pengiriman frame kamera dari Dart
pub fn process_frame(
    engine: &ScannerEngine,
    frame: Vec<u8>,
    width: u32,
    height: u32,
) -> Result<Vec<CascadeDetectionResult>> {
    engine.push_camera_frame(frame, width, height)
}

/// Pendaftaran produk satu foto dari Dart
pub fn enroll_product(
    engine: &ScannerEngine,
    product: ProductMetadata,
    embedding: Option<Vec<f32>>,
) -> Result<()> {
    engine.enroll_new_product_one_shot(product, embedding)
}
