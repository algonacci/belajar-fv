# Pembahasan

Coba kerjakan latihan di [README.md](README.md) dulu sebelum membaca jawabannya.

## Tahap 1: pahami aturannya

### 1. Arti setiap law

| Law | Artinya |
|---|---|
| `accepts_valid` | Diskon 0–100 diterima, dan hasilnya sama dengan `final_price` |
| `rejects_invalid` | Diskon 101 ke atas ditolak |
| `zero_discount` | Diskon 0% tidak mengubah harga |
| `full_discount` | Diskon 100% membuat harga menjadi 0 |
| `never_exceeds_price` | Harga akhir tidak pernah lebih besar dari harga awal |
| `rounds_down` | Potongan adalah `harga × diskon / 100`, dibulatkan ke bawah |
| `conserves_price` | Untuk diskon 0–100, harga akhir + potongan = harga awal |
| `bigger_discount_never_costs_more` | Diskon yang lebih besar tidak pernah membuat harga akhir lebih mahal |
| `twenty_percent_of_100` | Harga 100 dengan diskon 20% menjadi 80 |

### 2. Kenapa `rounds_down` dan `conserves_price` dipakai bersama?

`rounds_down` hanya mengatur potongan. `conserves_price` hanya menghubungkan
potongan dengan harga akhir. Kalau salah satunya dihapus dan tidak ada law lain
yang melengkapi, masih ada celah:

- Tanpa `conserves_price`, potongannya bisa benar, tapi harga akhirnya salah.
- Tanpa `rounds_down`, potongan dan harga akhir bisa sama-sama salah, tapi
  jumlahnya tetap sama dengan harga awal.

Contohnya, `cheat(2, 50)` menghasilkan 2, padahal seharusnya 1:

| Potongan yang dipakai | Law yang dilanggar |
|---|---|
| 0, supaya 2 + 0 = 2 | `rounds_down`: sisanya 2 × 50 − 0 × 100 = 100, padahal harus kurang dari 100 |
| 1, potongan yang benar | `conserves_price`: 2 + 1 bukan 2 |

`cheat` juga melanggar `bigger_discount_never_costs_more`. Untuk harga 100,
diskon 20% menghasilkan 80, tapi diskon 21% menghasilkan 100. Walaupun begitu,
law ini tidak bisa menggantikan kedua law tadi, karena tidak menentukan hasil
yang tepat.

### 3. Kenapa `main.js` belum tentu benar?

`PROOF.bend` memeriksa `main.bend` dan tidak pernah membaca `main.js`. Kesamaan
keduanya hanya dites untuk sebagian input. Law-nya juga bisa saja kurang
lengkap atau tidak sesuai dengan yang kita mau.

## Tahap 2: rusak kodenya

### 4. `Math.floor` menjadi `Math.ceil`

- **Proof tetap lolos**, karena `main.bend` tidak berubah.
- **Conformance menghasilkan `FAILED`**. Harga 999 dengan diskon 10% seharusnya
  900, tapi program menghasilkan 899.

Inilah gunanya adapter: menemukan perbedaan antara model dan program asli.

### 5. `Nat.sub` menjadi `Nat.add`

**Proof gagal.** Conformance menghasilkan **`INCONCLUSIVE`**, karena jawaban
model untuk contoh pertama di `fixtures.json` sekarang 120000, bukan 80000.
Pengecekan berhenti karena modelnya tidak lagi bisa dipercaya sebagai oracle.

Lima law benar-benar salah. Contohnya:

| Law | Contoh yang melanggar |
|---|---|
| `full_discount` | harga 1, diskon 100% → 2, bukan 0 |
| `never_exceeds_price` | harga 1, diskon 100% → 2, lebih besar dari 1 |
| `conserves_price` | harga 1, diskon 100% → 2 + potongan 1 = 3, bukan 1 |
| `bigger_discount_never_costs_more` | harga 1: diskon 0% → 1, diskon 100% → 2 |
| `twenty_percent_of_100` | hasilnya 120, bukan 80 |

Empat law tetap benar: `accepts_valid`, `rejects_invalid`, `zero_discount`, dan
`rounds_down`. `zero_discount` tetap benar karena harga + 0 = harga, tapi
buktinya perlu ditulis ulang karena masih memakai `Nat.sub`.

Jadi, **proof yang gagal tidak selalu berarti law-nya salah**. Bisa jadi
buktinya yang tidak cocok lagi. Untuk memastikan law-nya salah, cari contoh
yang melanggarnya.

### 6. Bug di satu harga

Contohnya, ganti `return finalPrice;` menjadi:

```js
return price === 123456789 ? finalPrice + 1 : finalPrice;
```

Harga itu tidak ada di `grid` maupun `fixture`. Peluang input acak memilihnya
sangat kecil, jadi bug ini hampir selalu lolos. Testing hanya menjamin input
yang dicoba.

Kalau bug yang sama ditulis di model Bend, law yang mengatur hasil untuk semua
harga tidak bisa lagi dibuktikan. Misalnya, `zero_discount` gagal karena harga
123456789 dengan diskon 0% menghasilkan 123456790.

## Tahap 3: tulis buktinya

Jawaban lengkapnya ada di [PROOF.bend](discount/fv/PROOF.bend).

### 7. `sub_self`

Buktikan bahwa `n - n = 0`.

- Untuk `0n`, hasilnya langsung 0, jadi pakai `{==}`.
- Untuk `1n+p`, Bend menyederhanakan `(1 + p) - (1 + p)` menjadi `p - p`. Itu
  klaim yang sama untuk angka yang lebih kecil, jadi pakai `sub_self(p)`.

### 8. `add_zero`

Buktikan bahwa `n + 0 = n`. `Nat.add` memeriksa angka pertama, jadi `n + 0`
baru bisa disederhanakan setelah `n` di-`match`.

- Untuk `0n`, pakai `{==}`.
- Untuk `1n+p`, yang harus dibuktikan adalah `1 + (p + 0) = 1 + p`. Pakai
  `add_zero(p)` untuk mengganti `p` di sisi kanan dengan `p + 0`. Kedua sisi
  sekarang sama, jadi selesaikan dengan `{==}`.

### 9. `sub_add`

Buktikan bahwa kalau `b <= a`, maka `(a - b) + b = a`.

| Kasus | Cara membuktikannya |
|---|---|
| `a = 0`, `b = 0` | Langsung sama: `{==}` |
| `a = 0`, `b > 0` | Mustahil karena `b <= a`. Pakai `false_not_true`, lalu `Empty.absurd` |
| `a > 0`, `b = 0` | Pakai `add_zero` |
| `a > 0`, `b > 0` | Pindahkan `1 +` ke depan dengan `add_succ`, lalu pakai induksi |

### 10. `bigger_discount_never_costs_more`

Buktinya dibagi menjadi tiga langkah:

```text
small <= big
  → harga × small <= harga × big                          (mul_le)
  → harga × small / 100 <= harga × big / 100              (div_le)
  → harga − potongan besar <= harga − potongan kecil      (sub_le_sub)
```

Pembagian di sini dibulatkan ke bawah. Langkah tersulit adalah `div_le`:
membuktikan bahwa kalau `a <= b`, maka `a / 100 <= b / 100`. Caranya:

```text
(a / 100) × 100 <= a <= b < (b / 100 + 1) × 100
```

Jadi, `a / 100 < b / 100 + 1`. Karena semuanya bilangan bulat, artinya
`a / 100 <= b / 100`.

- Bagian kiri memakai `quot_fits`.
- Bagian kanan memakai `next_quot_is_too_big`.
- `le_trans` dan `le_lt_trans` menyambungkan semuanya.
- `mul_lt_cancel` menghilangkan `× 100`.

## Tahap 4: coba curangi `withdraw`

### 11. Tanpa `accepts_enough_balance`

Fungsi yang **selalu menolak** bisa lolos:

```python
def withdraw(balance: Nat, amount: Nat) -> Maybe<&2, Nat>:
  None{}
```

- Penarikan yang melebihi saldo memang ditolak.
- `conserves_balance` hanya berlaku kalau penarikan diterima. Karena tidak ada
  yang diterima, law ini tidak pernah dilanggar. Ini disebut *vacuous truth*:
  aturannya benar karena syaratnya tidak pernah terpenuhi.

Jadi, aturan yang melarang hal buruk saja tidak cukup. Harus ada juga aturan
yang **mewajibkan hal yang benar terjadi**.

### 12. Tanpa `conserves_balance`

Fungsi yang **menerima penarikan tanpa mengurangi saldo** bisa lolos. Caranya,
ganti `Some{Nat.sub(balance, amount)}` menjadi `Some{balance}`. Penarikan tetap
diterima atau ditolak dengan benar, tapi sisa saldonya salah.

### 13. Tanpa `rejects_insufficient_balance`

**Tidak ada.** Misalkan penarikan diterima. Menurut `conserves_balance`:

```text
sisa + penarikan = saldo
```

`Nat` tidak bisa negatif, jadi penarikan tidak mungkin lebih besar dari saldo.
Artinya, penarikan yang melebihi saldo pasti ditolak. Law ini sebenarnya sudah
tercakup oleh `conserves_balance`.

Law ini tetap ditulis karena langsung menyatakan aturan penting dan lebih mudah
dicocokkan dengan requirements. Law yang tumpang-tindih tidak salah, tapi
menambah bukti yang harus dirawat.

Ini berlaku karena model memakai `Nat`. JavaScript mengizinkan angka negatif,
jadi pengecekan `amount > balance` di `main.js` tetap wajib. Bug "saldo kurang
diterima" menunjukkan akibatnya: saldo 100000 dikurangi 100001 menjadi −1.

## Tahap 5: buat sendiri

### 14. `deposit`

Jawabannya bisa berbeda-beda, dan kodenya sengaja tidak disediakan. Gunakan
daftar ini untuk memeriksa hasilmu:

- [ ] Ada law yang mewajibkan setiap setoran `Nat` diterima.
- [ ] Ada law bahwa kalau setoran diterima, saldo baru = saldo lama + setoran.
- [ ] Fungsi yang selalu menolak dan fungsi yang tidak menambah saldo tidak bisa
      memenuhi semua law.
- [ ] Model mengembalikan `Maybe`, karena `tools/check.js` membaca `Some` dan
      `None`.
- [ ] Program JS menolak input dan hasil yang melewati
      `Number.MAX_SAFE_INTEGER`. Batas ini tidak ada di model, jadi tulis sebagai
      perbedaan antara model dan program.
- [ ] `largestNumber` di `lesson.js` menghitung saldo baru, bukan hanya inputnya.
- [ ] Ada fixture untuk angka 0, angka negatif, desimal, string, dan hasil yang
      terlalu besar.
- [ ] Minimal tiga bug ditanam, dan semuanya `CAUGHT`.
- [ ] `npm test` lolos.
