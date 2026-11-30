# belajar-fv
pake bend

### 01. Discount Calculator

Objective:
Understand function correctness.

Languages:
- JavaScript
- Bend

Concepts:
- Preconditions
- Postconditions
- Invariants
- Assertions
- Formal Specification

Files:
- [program/main.js](program/main.js): versi JavaScript, dicek saat program jalan
- [fv/main.bend](fv/main.bend): versi Bend 2
- [fv/LAWS.bend](fv/LAWS.bend): spesifikasi formal (apa yang harus benar)
- [fv/PROOF.bend](fv/PROOF.bend): bukti bahwa `main.bend` memenuhi spesifikasi

Run:

```bash
node program/main.js
bend fv/main.bend
bend fv/PROOF.bend
```

Kalau `bend` belum ada di PATH, pakai `~/.bend/bin/bend`.

| Konsep | JavaScript | Bend |
|---|---|---|
| Precondition | `throw` | tipe `Nat`, `accepts_valid`, `rejects_invalid` |
| Postcondition | `console.assert` | `zero_discount`, `full_discount`, `rounds_down` |
| Invariant | `console.assert` | `never_exceeds_price`, `conserves_price` |
| Assertion | contoh dengan `console.assert` | `twenty_percent_of_100` |

Harga dan diskon berupa bilangan bulat. Potongan harga dibulatkan ke bawah:
999 diskon 10% = potongan 99, harga akhir 900.

#### Pelajaran: proof cuma sekuat spec-nya

Fungsi ini salah, tapi memenuhi semua law selain `rounds_down` dan
`conserves_price` (untuk diskon 0–100):

```js
const cheat = (price, discount) =>
  discount === 100 ? 0 : price === 100 && discount === 20 ? 80 : price;
```

Harga 2 diskon 50% seharusnya 1, tapi `cheat` menghasilkan 2. Potongannya 0,
jadi sisa pembagiannya 2 × 50 − 0 × 100 = 100. `rounds_down` mewajibkan sisa
di bawah 100, sehingga potongan 0 ditolak. `conserves_price` lalu mengikat
harga akhir ke potongan itu.

#### Latihan

1. Ubah `Nat.sub` jadi `Nat.add` di `final_price`, lalu jalankan `PROOF.bend`.
   Sebelum memperbaiki, tentukan law mana yang memang salah dan mana yang
   cuma buktinya perlu disesuaikan.
2. Tulis law `bigger_discount_never_costs_more`: kalau `d1 <= d2`, harga akhir
   dengan `d2` tidak lebih besar dari `d1`. Buktikan.
