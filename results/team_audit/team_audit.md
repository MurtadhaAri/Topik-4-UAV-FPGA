# Audit Role 4 terhadap pipeline integrasi (dibangkitkan otomatis)

Data: `flight_input.csv` (2000 langkah IMU 100 Hz). Kode tim: `third_party/team/SOURCES.md`.
Twin = konfigurasi yang sama tanpa kuantisasi. E_cov = ||P - P_twin||_F / ||P_twin||_F.
Ground truth hanya posisi dan yaw; kecepatan acuan = beda pusat posisi GT.

| # | Konfigurasi | RMSE pos [m] | RMSE vel [m/s] | RMSE yaw [rad] | GNSS | clamp D | E_cov rata2 | E_cov maks | dpos maks [m] | E_orth maks | NaN |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | TEAM float (System_3 asli) | 0.8710 | 0.5325 | 0.0110 | 178 | lihat run 1 | - | - | - | - | 0 |
| 1 | EMU twin S3 (tanpa kuantisasi) | 0.8710 | 0.5325 | 0.0110 | 178 | 10793 | 8.39e-06 | 2.49e-05 | 3.91e-05 | 3.57e-03 | 0 |
| 2 | S3 types TRN SAT | 1.5470 | 1.9080 | 1.4950 | 178 | 12742 | 7.07e+00 | 6.51e+01 | 6.05e+00 | 9.32e-01 | 0 |
| 3 | S3 types RND SAT | 0.5516 | 0.0602 | 0.0061 | 178 | 66995 | 8.75e-01 | 9.92e-01 | 1.60e+00 | 7.71e-02 | 0 |
| 4 | S3 types TRN WRAP | 252.1116 | 43.0486 | 1.7873 | 178 | 7492 | 2.21e+01 | 1.65e+02 | 6.41e+02 | 8.44e-01 | 0 |
| 5 | S3 types + recip fix | 0.5695 | 0.3159 | 0.0139 | 178 | 68977 | 6.85e-01 | 9.85e-01 | 1.98e+00 | 2.31e-01 | 0 |
| 6 | EMU twin usulan (S_max) | 0.5705 | 0.2078 | 0.0052 | 178 | 0 | - | - | - | 2.44e-15 | 0 |
| 7 | Usulan Role 4 RND SAT | 0.5712 | 0.2078 | 0.0052 | 178 | 0 | 4.34e-03 | 9.58e-03 | 3.05e-02 | 1.25e-03 | 0 |
| 8 | Usulan Role 4 TRN SAT | 0.5714 | 0.2089 | 0.0052 | 178 | 1277 | 2.98e-02 | 4.49e-02 | 3.27e-02 | 1.85e-02 | 0 |

## Rentang dinamis dan kesalahan: run 2 (S3 types TRN SAT)

| Variabel | Tipe | Format | min | max | maks format | LSB | penugasan | saturasi | underflow ke 0 |
|---|---|---|---|---|---|---|---|---|---|
| dx | err | ap_fixed<18,5> | -6.36 | 6.09 | 16 | 0.000122 | 34320 | 0 | 348 |
| U | u | ap_fixed<18,5> | -168 | 210 | 16 | 0.000122 | 732605 | 136957 | 289 |
| D | d | ap_fixed<27,9> | 2e-05 | 1.28 | 256 | 3.81e-06 | 99735 | 0 | 0 |
| W | u | ap_fixed<18,5> | -272 | 272 | 16 | 0.000122 | 14442192 | 384556 | 64945 |
| q_d | d | ap_fixed<27,9> | 1e-10 | 2.5e-07 | 256 | 3.81e-06 | 58176 | 0 | 58176 |
| dyn (dt,R,a,w) | dyn | ap_fixed<18,5> | -10.5 | 11.4 | 16 | 0.000122 | 77568 | 0 | 24 |
| y_tilde | err | ap_fixed<18,5> | -7.1 | 78.6 | 16 | 0.000122 | 2858 | 1 | 0 |
| f | err | ap_fixed<18,5> | -16 | 16 | 16 | 0.000122 | 28158 | 0 | 0 |
| g | acc | ap_fixed<48,16> | -0.626 | 2.76 | 3.28e+04 | 2.33e-10 | 28158 | 0 | 0 |
| S_total | acc | ap_fixed<48,16> | 0.0026 | 28.7 | 3.28e+04 | 2.33e-10 | 31016 | 0 | 0 |
| innov | acc | ap_fixed<48,16> | -7.13 | 16 | 3.28e+04 | 2.33e-10 | 2858 | 0 | 0 |
| alpha | acc | ap_fixed<48,16> | 0.0026 | 28.7 | 3.28e+04 | 2.33e-10 | 27000 | 0 | 0 |
| 1/x (inv) | inv | ap_fixed<32,18> | 0.0348 | 1.64e+04 | 1.31e+05 | 6.1e-05 | 102008 | 0 | 0 |
| lambda | acc | ap_fixed<48,16> | -1.67e+03 | 2.15e+03 | 3.28e+04 | 2.33e-10 | 27000 | 0 | 0 |
| ratio | acc | ap_fixed<48,16> | 0.0491 | 1.01 | 3.28e+04 | 2.33e-10 | 27000 | 0 | 0 |
| k_vec | acc | ap_fixed<48,16> | -2.03 | 26.5 | 3.28e+04 | 2.33e-10 | 223565 | 0 | 6 |
| scale | acc | ap_fixed<48,16> | -25.5 | 13.8 | 3.28e+04 | 2.33e-10 | 2288 | 0 | 0 |
| d_j_acc | acc | ap_fixed<48,16> | 0 | 1.28 | 3.28e+04 | 2.33e-10 | 1963440 | 0 | 269 |
| num | acc | ap_fixed<48,16> | -0.686 | 2.98 | 3.28e+04 | 2.33e-10 | 13744080 | 0 | 63 |
| W_acc | acc | ap_fixed<48,16> | -272 | 272 | 3.28e+04 | 2.33e-10 | 16362000 | 0 | 0 |
| x_nom | nom | ap_fixed<32,12> | -20.3 | 17.3 | 2.05e+03 | 9.54e-07 | 108496 | 0 | 0 |

## Rentang dinamis dan kesalahan: run 7 (Usulan Role 4 RND SAT)

| Variabel | Tipe | Format | min | max | maks format | LSB | penugasan | saturasi | underflow ke 0 |
|---|---|---|---|---|---|---|---|---|---|
| dx | err | ap_fixed<18,5> | -3.67 | 6.22 | 16 | 0.000122 | 42660 | 0 | 4280 |
| U | u | ap_fixed<24,6> | -11.3 | 13.1 | 32 | 3.81e-06 | 775308 | 0 | 4479 |
| D | d | ap_fixed<27,8> | 0.000208 | 83.9 | 128 | 1.91e-06 | 103601 | 0 | 0 |
| W | u | ap_fixed<24,6> | -13.1 | 13.1 | 32 | 3.81e-06 | 14442192 | 0 | 272844 |
| q_d | d | ap_fixed<27,8> | 6.4e-05 | 0.000419 | 128 | 1.91e-06 | 58176 | 0 | 0 |
| dyn (dt,R,a,w) | dyn | ap_fixed<27,5> | -9.99 | 2.64 | 16 | 2.38e-07 | 77568 | 0 | 40 |
| y_tilde | err | ap_fixed<18,5> | -5.03 | 39.6 | 16 | 0.000122 | 2858 | 1 | 1 |
| f | err | ap_fixed<18,5> | -1.55 | 2.24 | 16 | 0.000122 | 28158 | 0 | 1923 |
| g | acc | ap_fixed<48,16> | -1.41 | 1.32 | 3.28e+04 | 2.33e-10 | 28158 | 0 | 0 |
| S_total | acc | ap_fixed<48,16> | 0.0308 | 2.66 | 3.28e+04 | 2.33e-10 | 31016 | 0 | 0 |
| innov | acc | ap_fixed<48,16> | -5.03 | 16 | 3.28e+04 | 2.33e-10 | 2858 | 0 | 0 |
| alpha | acc | ap_fixed<48,16> | 0.0308 | 2.66 | 3.28e+04 | 2.33e-10 | 30866 | 0 | 0 |
| 1/x (inv) | inv | ap_fixed<32,15> | 0.0119 | 4.81e+03 | 1.64e+04 | 7.63e-06 | 106430 | 0 | 0 |
| lambda | acc | ap_fixed<48,16> | -32.7 | 2.71 | 3.28e+04 | 2.33e-10 | 30866 | 0 | 0 |
| ratio | acc | ap_fixed<48,16> | 0.551 | 1 | 3.28e+04 | 2.33e-10 | 30866 | 0 | 0 |
| k_vec | acc | ap_fixed<48,16> | -1.41 | 5.45 | 3.28e+04 | 2.33e-10 | 266268 | 0 | 7 |
| scale | acc | ap_fixed<48,16> | -16.2 | 16.3 | 3.28e+04 | 2.33e-10 | 2844 | 0 | 0 |
| d_j_acc | acc | ap_fixed<48,16> | 0 | 83.9 | 3.28e+04 | 2.33e-10 | 1963440 | 0 | 7369 |
| num | acc | ap_fixed<48,16> | -31 | 23 | 3.28e+04 | 2.33e-10 | 13744080 | 0 | 4967 |
| W_acc | acc | ap_fixed<48,16> | -13.1 | 13.1 | 3.28e+04 | 2.33e-10 | 16362000 | 0 | 1850 |
| x_nom | nom | ap_fixed<32,12> | -20 | 16 | 2.05e+03 | 9.54e-07 | 117408 | 0 | 19 |

S_max usulan (log2 per kelompok p, v, th, ba, bg): 1, -4, -5, -7, -11
