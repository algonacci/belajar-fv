# Tarik saldo

## Tujuan

Menghitung sisa saldo setelah penarikan. Penarikan hanya boleh terjadi kalau
saldonya cukup.

## Di luar scope

Penyimpanan saldo, biaya admin, batas harian, mata uang, dan beberapa penarikan
yang terjadi bersamaan.

## Contoh

| Saldo | Penarikan | Hasil |
|---|---|---|
| 100000 | 30000 | sisa 70000 |
| 100000 | 100000 | sisa 0 |
| 100000 | 0 | sisa 100000 |
| 100000 | 100001 | ditolak |
| -1, 0.5, atau "100" | 10 | ditolak |

## Aturan

| Law | Aturan |
|---|---|
| `accepts_enough_balance` | Kalau penarikan <= saldo, penarikan wajib diterima |
| `rejects_insufficient_balance` | Kalau penarikan > saldo, penarikan wajib ditolak |
| `conserves_balance` | Kalau diterima, sisa saldo + penarikan = saldo awal |

Saldo dan penarikan adalah bilangan bulat dan tidak boleh negatif.
