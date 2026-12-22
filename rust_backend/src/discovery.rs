use crate::models::DiscoveryBeacon;
use std::net::SocketAddr;
use std::sync::Arc;
use tokio::net::UdpSocket;
use tokio::time::{sleep, Duration};

/// Mengirimkan UDP beacon broadcast setiap 5 detik ke seluruh subnet LAN lokal
/// agar perangkat POS lain (kasir 2, tablet pelayan, kitchen display)
/// dapat langsung saling mendeteksi secara instan tanpa internet.
pub async fn start_beacon_broadcast(beacon: DiscoveryBeacon, broadcast_port: u16) {
    let bind_addr: SocketAddr = "0.0.0.0:0".parse().unwrap();
    let socket = match UdpSocket::bind(bind_addr).await {
        Ok(s) => {
            let _ = s.set_broadcast(true);
            Arc::new(s)
        }
        Err(e) => {
            eprintln!("[Rust Discovery] Gagal bind UDP socket: {}", e);
            return;
        }
    };

    let target_addr: SocketAddr = format!("255.255.255.255:{}", broadcast_port)
        .parse()
        .unwrap();

    tokio::spawn(async move {
        loop {
            let mut payload = beacon.clone();
            payload.timestamp = chrono::Utc::now().timestamp();

            if let Ok(json_data) = serde_json::to_vec(&payload) {
                let _ = socket.send_to(&json_data, target_addr).await;
            }
            sleep(Duration::from_secs(5)).await;
        }
    });
}

/// Mendengarkan paket discovery beacon dari terminal lain di jaringan lokal
pub async fn start_beacon_listener<F>(listen_port: u16, on_peer_discovered: F)
where
    F: Fn(DiscoveryBeacon) + Send + Sync + 'static,
{
    let listen_addr: SocketAddr = format!("0.0.0.0:{}", listen_port).parse().unwrap();
    let socket = match UdpSocket::bind(listen_addr).await {
        Ok(s) => Arc::new(s),
        Err(e) => {
            eprintln!("[Rust Discovery] Gagal bind UDP listener di port {}: {}", listen_port, e);
            return;
        }
    };

    let callback = Arc::new(on_peer_discovered);

    tokio::spawn(async move {
        let mut buf = [0u8; 2048];
        loop {
            match socket.recv_from(&mut buf).await {
                Ok((len, _src)) => {
                    if let Ok(beacon) = serde_json::from_slice::<DiscoveryBeacon>(&buf[..len]) {
                        if beacon.app == "supernova_pos" {
                            callback(beacon);
                        }
                    }
                }
                Err(e) => {
                    eprintln!("[Rust Discovery] Error menerima paket: {}", e);
                }
            }
        }
    });
}
