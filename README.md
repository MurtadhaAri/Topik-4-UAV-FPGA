# System 4 — Fixed-Point & Bit-Accurate Model

Menentukan format bit (Q-format) dan skala agar ES-EKF 15-DOF tetap akurat di FPGA.

## Hasil
Konfigurasi terbaik (`include/system4.h`), lulus 4 test sintetis 60 s tanpa saturasi:

| Variabel | Format |
|---|---|
| p, v, q, bias (nominal) | Q16.16, Q8.24, Q2.30, Q4.28 |
| dx, U, D, ΔΦ (error/kovarians) | Q4.20, Q7.17, Q1.31, Q1.23 |

16-bit seragam gagal. D butuh 32 bit. Tipe System 3 (U 18-bit, D 27-bit) ditolak. Detail: `results/proof/best_config_proof.md`.

## Audit pre-RTL kode tim
Kode Role 1–3 dan pipeline integrasi System 5 dijalankan dengan emulator `ap_fixed` bit-accurate.
Tipe `ekf_types_v2.h` System 3 apa adanya: q_d seluruhnya underflow, U tersaturasi 136 957 kali, sikap divergen.
Usulan Role 4 (`include/system4.h` bagian 4): normalisasi S_max, U 24 bit, tipe `ekf_dyn_t`, perbaikan reciprocal, AP_RND.
Hasilnya E_cov 0,43 % terhadap kembaran float, tanpa saturasi. Penjelasan: `docs/ROLE4_AUDIT_PRE_RTL.md`.

## Isi
| Folder | Fungsi |
|---|---|
| `include/system4.h` | Konfigurasi terbaik, ambang penerimaan, template DUT, usulan tipe untuk Role 3 |
| `include/core`, `src/core` | Aritmetika fixed-point, divider, CORDIC |
| `include/model`, `src/model` | Adapter float↔fixed, model studi, konversi layout System 1–3 |
| `include/team`, `src/team` | Emulator `ap_fixed` dan model bit-accurate Thornton/Bierman Role 3 |
| `include/analysis`, `src/analysis` | Dataset sintetis, metrik RMSE, referensi dense |
| `tools/` | Analisis studi dan audit pipeline tim (`s4_team_audit`) |
| `third_party/team` | Salinan kode tim untuk audit (lihat `SOURCES.md`) |
| `tests/unit`, `tests/proof` | Unit test dan bukti konfigurasi terbaik |
| `docs/` | Kontrak antarmuka dan analisis |

## Jalankan
```bash
./scripts/run_all_tests.sh              # build + semua test + audit tim
./scripts/run_all_tests.sh --analysis   # + analisis dan plot
./build/bin/system4_proof results       # bukti konfigurasi terbaik
make audit                              # audit pipeline tim -> results/team_audit/
```
Butuh `gcc` (C99), `make`, `python3` (hanya untuk plot).

## Integrasi dengan tim
Header ICD resmi ada di `third_party/icd/`. Perbedaan dengan System 1–3 (U 120 vs 105, Φₖ vs `imu_dyn`, Qd 15 vs 12) ada di `docs/INTERFACE_CONTRACT.md` bagian 8.
Belum ada: magnetometer 3-axis (Bierman dense), ekspor `.mem`, verifikasi dengan `ap_fixed.h` Vitis asli.
