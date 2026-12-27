# Salinan kode tim (jangan diedit di sini)

Disalin apa adanya agar System 4 dapat membangun dan mengaudit pipeline tim tanpa folder lain.
Perbarui dengan menyalin ulang dari sumbernya.

| Folder | Isi | Sumber | Commit |
|---|---|---|---|
| `s3/` | `ekf_types_v2.h`, `ekf_algebra_v2.c` (Role 3, revisi pre-RTL v2.1) | `System_3` (micelele1) | `856828d` |
| `s3/` | `ekf_algebra_v2.h`, `ekf_algebra_v2_adapter.c` | integrasi System 5 | `2e69d42` |
| `s5/` | `ekf_predict.{c,h}` (Role 1), `meas_update.{c,h}` (Role 2), `ekf_algebra_bridge.{c,h}`, `flight_input.csv` | integrasi System 5 | `2e69d42` |
