use anyhow::{Context, Result};
use rusqlite::{params, Connection};
use serde::{Deserialize, Serialize};

/// Dimensi vektor representasi visual (SimCLR / EfficientNet-B3 + ArcFace)
pub const EMBEDDING_DIM: usize = 512;

/// Ambang batas jarak kosinus maksimum untuk pencocokan visual (< 0.35)
pub const MAX_COSINE_DISTANCE: f32 = 0.35;

/// Metadata lengkap produk ritel dan rokok Indonesia
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ProductMetadata {
    pub id: String,
    pub sku: String,
    pub name: String,
    pub brand: String,
    pub category: String,
    pub macro_class: String, // bungkus_rokok, dispenser_rokok, makanan, minuman, kosmetik, obat_obatan, alat_mandi, peralatan_dapur
    pub price_idr: i64,
    pub barcode: String,
    pub unit: String,
    pub stick_count: Option<u32>,   // 12 vs 16 batang untuk rokok
    pub sugar_g: Option<f32>,       // Kandungan gula terverifikasi
    pub expiry_date: Option<String>, // Tanggal kedaluwarsa terverifikasi
}

/// Basis data vektor tertanam lokal berbasis SQLite dan ekstensi SQLite-vec (vec0)
pub struct CatalogVectorDb {
    conn: Connection,
}

impl CatalogVectorDb {
    /// Inisialisasi basis data SQLite lokal dan muat ekstensi virtual table vec0
    pub fn new(db_path: &str) -> Result<Self> {
        let conn = if db_path == ":memory:" {
            Connection::open_in_memory()?
        } else {
            Connection::open(db_path)?
        };

        // Daftarkan ekstensi sqlite-vec jika tersedia secara native
        unsafe {
            let _ = rusqlite::ffi::sqlite3_auto_extension(Some(std::mem::transmute(
                sqlite_vec::sqlite3_vec_init as *const (),
            )));
        }

        let db = Self { conn };
        db.create_tables()?;
        db.seed_indonesian_retail_catalog()?;
        Ok(db)
    }

    /// Membuat skema tabel relasional dan tabel virtual vektor
    fn create_tables(&self) -> Result<()> {
        // 1. Tabel metadata produk relasional
        self.conn.execute_batch(
            r#"
            CREATE TABLE IF NOT EXISTS products (
                id TEXT PRIMARY KEY,
                sku TEXT UNIQUE NOT NULL,
                name TEXT NOT NULL,
                brand TEXT NOT NULL,
                category TEXT NOT NULL,
                macro_class TEXT NOT NULL,
                price_idr INTEGER NOT NULL,
                barcode TEXT NOT NULL,
                unit TEXT NOT NULL,
                stick_count INTEGER,
                sugar_g REAL,
                expiry_date TEXT
            );

            CREATE INDEX IF NOT EXISTS idx_products_barcode ON products(barcode);
            CREATE INDEX IF NOT EXISTS idx_products_macro_class ON products(macro_class);
            "#,
        ).context("Gagal membuat tabel relasional products")?;

        // 2. Tabel virtual SQLite-vec (vec0) untuk pencarian kemiripan vektor 512-dimensi
        let vec_table_res = self.conn.execute(
            r#"
            CREATE VIRTUAL TABLE IF NOT EXISTS vec_skus USING vec0(
                product_id TEXT PRIMARY KEY,
                embedding float[512] distance_metric=cosine
            );
            "#,
            [],
        );

        // Fallback tabel vektor standar jika sqlite-vec belum terkompilasi di environment
        if vec_table_res.is_err() {
            self.conn.execute_batch(
                r#"
                CREATE TABLE IF NOT EXISTS fallback_vec_skus (
                    product_id TEXT PRIMARY KEY,
                    embedding_blob BLOB NOT NULL
                );
                "#,
            )?;
        }

        Ok(())
    }

    /// Pendaftaran Produk Baru Satu-Foto Secara Offline (One-Shot Offline SKU Enrollment)
    /// Menyimpan vektor embedding 512-D SimCLR/ArcFace langsung ke vec0 tanpa perlu retrain YOLO.
    pub fn enroll_new_product_one_shot(
        &self,
        product: &ProductMetadata,
        embedding: &[f32; EMBEDDING_DIM],
    ) -> Result<()> {
        self.conn.execute(
            r#"
            INSERT OR REPLACE INTO products (
                id, sku, name, brand, category, macro_class,
                price_idr, barcode, unit, stick_count, sugar_g, expiry_date
            ) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12)
            "#,
            params![
                product.id,
                product.sku,
                product.name,
                product.brand,
                product.category,
                product.macro_class,
                product.price_idr,
                product.barcode,
                product.unit,
                product.stick_count,
                product.sugar_g,
                product.expiry_date,
            ],
        )?;

        // Simpan vektor ke SQLite-vec (atau fallback blob)
        let vec_inserted = self.conn.execute(
            "INSERT OR REPLACE INTO vec_skus(product_id, embedding) VALUES (?1, ?2)",
            params![product.id, embedding.as_slice()],
        );

        if vec_inserted.is_err() {
            let bytes: Vec<u8> = embedding
                .iter()
                .flat_map(|f| f.to_le_bytes().to_vec())
                .collect();
            self.conn.execute(
                "INSERT OR REPLACE INTO fallback_vec_skus(product_id, embedding_blob) VALUES (?1, ?2)",
                params![product.id, bytes],
            )?;
        }

        Ok(())
    }

    /// Kueri pencarian tetangga terdekat (Nearest Neighbors) dengan metrik Jarak Kosinus
    pub fn search_nearest(
        &self,
        query_embedding: &[f32; EMBEDDING_DIM],
        max_distance: f32,
        macro_class_filter: Option<&str>,
        limit: usize,
    ) -> Result<Vec<(ProductMetadata, f32)>> {
        // Coba kueri SQLite-vec vec0 terlebih dahulu
        let mut results = Vec::new();

        let sql = r#"
            SELECT p.id, p.sku, p.name, p.brand, p.category, p.macro_class,
                   p.price_idr, p.barcode, p.unit, p.stick_count, p.sugar_g, p.expiry_date,
                   v.distance
            FROM vec_skus v
            JOIN products p ON v.product_id = p.id
            WHERE v.embedding MATCH ?1 AND v.distance < ?2
            ORDER BY v.distance ASC
            LIMIT ?3
        "#;

        let query_res = self.conn.prepare(sql);
        if let Ok(mut stmt) = query_res {
            let rows = stmt.query_map(
                params![query_embedding.as_slice(), max_distance, limit as i64],
                |row| {
                    Ok((
                        ProductMetadata {
                            id: row.get(0)?,
                            sku: row.get(1)?,
                            name: row.get(2)?,
                            brand: row.get(3)?,
                            category: row.get(4)?,
                            macro_class: row.get(5)?,
                            price_idr: row.get(6)?,
                            barcode: row.get(7)?,
                            unit: row.get(8)?,
                            stick_count: row.get(9)?,
                            sugar_g: row.get(10)?,
                            expiry_date: row.get(11)?,
                        },
                        row.get::<_, f64>(12)? as f32,
                    ))
                },
            );

            if let Ok(mapped) = rows {
                for item in mapped.flatten() {
                    if let Some(macro_filter) = macro_class_filter {
                        if item.0.macro_class != macro_filter {
                            continue;
                        }
                    }
                    results.push(item);
                }
            }
        }

        // Fallback exact brute-force cosine distance search jika vec0 belum terisi
        if results.is_empty() {
            let mut stmt = self.conn.prepare(
                "SELECT p.id, p.sku, p.name, p.brand, p.category, p.macro_class, \
                        p.price_idr, p.barcode, p.unit, p.stick_count, p.sugar_g, p.expiry_date, \
                        f.embedding_blob \
                 FROM fallback_vec_skus f \
                 JOIN products p ON f.product_id = p.id"
            )?;

            let rows = stmt.query_map([], |row| {
                let blob: Vec<u8> = row.get(12)?;
                let mut emb = [0.0f32; EMBEDDING_DIM];
                for (i, chunk) in blob.chunks_exact(4).enumerate() {
                    if i < EMBEDDING_DIM {
                        emb[i] = f32::from_le_bytes(chunk.try_into().unwrap_or([0; 4]));
                    }
                }
                Ok((
                    ProductMetadata {
                        id: row.get(0)?,
                        sku: row.get(1)?,
                        name: row.get(2)?,
                        brand: row.get(3)?,
                        category: row.get(4)?,
                        macro_class: row.get(5)?,
                        price_idr: row.get(6)?,
                        barcode: row.get(7)?,
                        unit: row.get(8)?,
                        stick_count: row.get(9)?,
                        sugar_g: row.get(10)?,
                        expiry_date: row.get(11)?,
                    },
                    emb,
                ))
            })?;

            let mut candidates: Vec<(ProductMetadata, f32)> = Vec::new();
            for item in rows.flatten() {
                if let Some(macro_filter) = macro_class_filter {
                    if item.0.macro_class != macro_filter {
                        continue;
                    }
                }
                let dist = cosine_distance(query_embedding, &item.1);
                if dist <= max_distance {
                    candidates.push((item.0, dist));
                }
            }

            candidates.sort_by(|a, b| a.1.partial_cmp(&b.1).unwrap_or(std::cmp::Ordering::Equal));
            candidates.truncate(limit);
            results = candidates;
        }

        Ok(results)
    }

    /// Seed data katalog produk FMCG dan Rokok Indonesia terlengkap
    fn seed_indonesian_retail_catalog(&self) -> Result<()> {
        let seeds = vec![
            // 🍜 MIE INSTAN & MAKANAN
            (
                ProductMetadata {
                    id: "sku-idm-abw-002".into(),
                    sku: "IDM-ABW-002".into(),
                    name: "Indomie Ayam Bawang".into(),
                    brand: "Indofood".into(),
                    category: "Makanan & Mie".into(),
                    macro_class: "makanan".into(),
                    price_idr: 3500,
                    barcode: "0089686010015".into(),
                    unit: "bungkus".into(),
                    stick_count: None,
                    sugar_g: Some(2.0),
                    expiry_date: Some("2027-05-18".into()),
                },
                generate_deterministic_embedding(1002),
            ),
            (
                ProductMetadata {
                    id: "sku-idm-gor-001".into(),
                    sku: "IDM-GOR-001".into(),
                    name: "Indomie Mi Goreng Original".into(),
                    brand: "Indofood".into(),
                    category: "Makanan & Mie".into(),
                    macro_class: "makanan".into(),
                    price_idr: 3500,
                    barcode: "0089686010947".into(),
                    unit: "bungkus".into(),
                    stick_count: None,
                    sugar_g: Some(4.0),
                    expiry_date: Some("2027-06-20".into()),
                },
                generate_deterministic_embedding(1001),
            ),
            (
                ProductMetadata {
                    id: "sku-idm-sot-003".into(),
                    sku: "IDM-SOT-003".into(),
                    name: "Indomie Soto Mie".into(),
                    brand: "Indofood".into(),
                    category: "Makanan & Mie".into(),
                    macro_class: "makanan".into(),
                    price_idr: 3500,
                    barcode: "0089686010343".into(),
                    unit: "bungkus".into(),
                    stick_count: None,
                    sugar_g: Some(1.5),
                    expiry_date: Some("2027-04-12".into()),
                },
                generate_deterministic_embedding(1003),
            ),
            (
                ProductMetadata {
                    id: "sku-idm-kri-004".into(),
                    sku: "IDM-KRI-004".into(),
                    name: "Indomie Kari Ayam".into(),
                    brand: "Indofood".into(),
                    category: "Makanan & Mie".into(),
                    macro_class: "makanan".into(),
                    price_idr: 3500,
                    barcode: "0089686010527".into(),
                    unit: "bungkus".into(),
                    stick_count: None,
                    sugar_g: Some(2.5),
                    expiry_date: Some("2027-07-01".into()),
                },
                generate_deterministic_embedding(1004),
            ),
            (
                ProductMetadata {
                    id: "sku-pop-aym-006".into(),
                    sku: "POP-AYM-006".into(),
                    name: "Pop Mie Rasa Ayam".into(),
                    brand: "Indofood".into(),
                    category: "Makanan & Mie".into(),
                    macro_class: "makanan".into(),
                    price_idr: 5500,
                    barcode: "0089686060027".into(),
                    unit: "cup".into(),
                    stick_count: None,
                    sugar_g: Some(2.0),
                    expiry_date: Some("2027-08-10".into()),
                },
                generate_deterministic_embedding(1006),
            ),

            // 🚬 ROKOK INDONESIA (Verifikasi Batang & Cukai)
            (
                ProductMetadata {
                    id: "sku-smp-aml-001".into(),
                    sku: "SMP-AML-001".into(),
                    name: "Sampoerna A Mild 16".into(),
                    brand: "HM Sampoerna".into(),
                    category: "Rokok".into(),
                    macro_class: "bungkus_rokok".into(),
                    price_idr: 34000,
                    barcode: "8992933111115".into(),
                    unit: "bungkus".into(),
                    stick_count: Some(16),
                    sugar_g: None,
                    expiry_date: None,
                },
                generate_deterministic_embedding(2001),
            ),
            (
                ProductMetadata {
                    id: "sku-gdg-sry-002".into(),
                    sku: "GDG-SRY-002".into(),
                    name: "Gudang Garam Surya 16".into(),
                    brand: "Gudang Garam".into(),
                    category: "Rokok".into(),
                    macro_class: "bungkus_rokok".into(),
                    price_idr: 33500,
                    barcode: "8998989100139".into(),
                    unit: "bungkus".into(),
                    stick_count: Some(16),
                    sugar_g: None,
                    expiry_date: None,
                },
                generate_deterministic_embedding(2002),
            ),
            (
                ProductMetadata {
                    id: "sku-djr-spr-003".into(),
                    sku: "DJR-SPR-003".into(),
                    name: "Djarum Super 12".into(),
                    brand: "Djarum".into(),
                    category: "Rokok".into(),
                    macro_class: "bungkus_rokok".into(),
                    price_idr: 23000,
                    barcode: "8992734000108".into(),
                    unit: "bungkus".into(),
                    stick_count: Some(12),
                    sugar_g: None,
                    expiry_date: None,
                },
                generate_deterministic_embedding(2003),
            ),
            (
                ProductMetadata {
                    id: "sku-mlb-red-004".into(),
                    sku: "MLB-RED-004".into(),
                    name: "Marlboro Red 20".into(),
                    brand: "Philip Morris".into(),
                    category: "Rokok".into(),
                    macro_class: "bungkus_rokok".into(),
                    price_idr: 42000,
                    barcode: "7622100902348".into(),
                    unit: "bungkus".into(),
                    stick_count: Some(20),
                    sugar_g: None,
                    expiry_date: None,
                },
                generate_deterministic_embedding(2004),
            ),
            (
                ProductMetadata {
                    id: "sku-dss-234-005".into(),
                    sku: "DSS-234-005".into(),
                    name: "Dji Sam Soe 234 Kretek 12".into(),
                    brand: "HM Sampoerna".into(),
                    category: "Rokok".into(),
                    macro_class: "bungkus_rokok".into(),
                    price_idr: 21000,
                    barcode: "8992933100102".into(),
                    unit: "bungkus".into(),
                    stick_count: Some(12),
                    sugar_g: None,
                    expiry_date: None,
                },
                generate_deterministic_embedding(2005),
            ),

            // 🥤 MINUMAN KEMASAN
            (
                ProductMetadata {
                    id: "sku-aqu-600-001".into(),
                    sku: "AQU-600-001".into(),
                    name: "Aqua Botol 600ml".into(),
                    brand: "Danone".into(),
                    category: "Minuman".into(),
                    macro_class: "minuman".into(),
                    price_idr: 3500,
                    barcode: "8886008101053".into(),
                    unit: "botol".into(),
                    stick_count: None,
                    sugar_g: Some(0.0),
                    expiry_date: Some("2028-01-01".into()),
                },
                generate_deterministic_embedding(3001),
            ),
            (
                ProductMetadata {
                    id: "sku-pch-jas-003".into(),
                    sku: "PCH-JAS-003".into(),
                    name: "Teh Pucuk Harum Jasmine 350ml".into(),
                    brand: "Mayora".into(),
                    category: "Minuman".into(),
                    macro_class: "minuman".into(),
                    price_idr: 4000,
                    barcode: "8996001600146".into(),
                    unit: "botol".into(),
                    stick_count: None,
                    sugar_g: Some(18.0),
                    expiry_date: Some("2027-11-20".into()),
                },
                generate_deterministic_embedding(3003),
            ),
            (
                ProductMetadata {
                    id: "sku-ult-cok-004".into(),
                    sku: "ULT-COK-004".into(),
                    name: "Ultra Milk Cokelat 250ml".into(),
                    brand: "Ultrajaya".into(),
                    category: "Minuman".into(),
                    macro_class: "minuman".into(),
                    price_idr: 6500,
                    barcode: "8992741911116".into(),
                    unit: "kotak".into(),
                    stick_count: None,
                    sugar_g: Some(21.0),
                    expiry_date: Some("2027-09-15".into()),
                },
                generate_deterministic_embedding(3004),
            ),

            // 🥔 MAKANAN RINGAN / SNACK
            (
                ProductMetadata {
                    id: "sku-cht-sp-001".into(),
                    sku: "CHT-SP-001".into(),
                    name: "Chitato Sapi Panggang 68g".into(),
                    brand: "Indofood".into(),
                    category: "Snack".into(),
                    macro_class: "makanan".into(),
                    price_idr: 11500,
                    barcode: "0089686598896".into(),
                    unit: "bungkus".into(),
                    stick_count: None,
                    sugar_g: Some(1.0),
                    expiry_date: Some("2027-06-30".into()),
                },
                generate_deterministic_embedding(4001),
            ),
            (
                ProductMetadata {
                    id: "sku-sqn-csh-005".into(),
                    sku: "SQN-CSH-005".into(),
                    name: "SilverQueen Cashew 58g".into(),
                    brand: "SilverQueen".into(),
                    category: "Snack".into(),
                    macro_class: "makanan".into(),
                    price_idr: 16500,
                    barcode: "8991001111289".into(),
                    unit: "bar".into(),
                    stick_count: None,
                    sugar_g: Some(26.0),
                    expiry_date: Some("2027-12-31".into()),
                },
                generate_deterministic_embedding(4005),
            ),
        ];

        for (prod, emb) in seeds {
            self.enroll_new_product_one_shot(&prod, &emb)?;
        }

        Ok(())
    }
}

/// Menghitung Jarak Kosinus (Cosine Distance) antara dua vektor L2-normalized: 1.0 - dot_product
pub fn cosine_distance(a: &[f32; EMBEDDING_DIM], b: &[f32; EMBEDDING_DIM]) -> f32 {
    let mut dot = 0.0f32;
    for i in 0..EMBEDDING_DIM {
        dot += a[i] * b[i];
    }
    (1.0 - dot).clamp(0.0, 2.0)
}

/// Menghasilkan vektor unit deterministik ternormalisasi L2 untuk seeding katalog offline
pub fn generate_deterministic_embedding(seed: u64) -> [f32; EMBEDDING_DIM] {
    let mut emb = [0.0f32; EMBEDDING_DIM];
    let mut norm_sq = 0.0f32;
    for i in 0..EMBEDDING_DIM {
        let val = (((seed.wrapping_mul(6364136223846793005).wrapping_add(i as u64)) % 1000) as f32) / 1000.0 - 0.5;
        emb[i] = val;
        norm_sq += val * val;
    }
    let norm = norm_sq.sqrt().max(1e-6);
    for i in 0..EMBEDDING_DIM {
        emb[i] /= norm;
    }
    emb
}
