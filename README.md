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

### 02. Adapter: menghubungkan model dan program

Proof di latihan 01 hanya berlaku untuk `main.bend`. `main.js` ditulis
terpisah, jadi kesamaan keduanya masih asumsi. Test di `conformance/`
mengecek asumsi itu dengan memanggil `main.js` yang asli.

#### Gambaran besar

```mermaid
flowchart TD
  L["LAWS.bend<br/>aturan"] --> P["PROOF.bend<br/>bukti"]
  B["main.bend<br/>model"] --> P
  P --> OK["Model terbukti<br/>memenuhi aturan"]

  B -->|"dikompilasi"| O["Model versi JS<br/>(oracle)"]
  J["main.js<br/>program asli"] --> A["adapter.js<br/>penghubung"]
  O --> C["check.js<br/>pembanding"]
  A --> C
  C --> T["Program sudah dites,<br/>belum terbukti"]
```

Jalur kiri adalah **proof**: berlaku untuk semua input yang memenuhi syarat
law. Jalur kanan adalah **testing**: hanya berlaku untuk input yang dicoba.

#### Satu kali pengecekan

```mermaid
sequenceDiagram
  participant C as check.js
  participant O as Model Bend (versi JS)
  participant A as adapter.js
  participant J as main.js

  C->>O: harga 999, diskon 10
  O-->>C: 900
  C->>A: JSON lewat stdin
  A->>J: calculateDiscount(999, 10)
  J-->>A: 900
  A-->>C: JSON lewat stdout
  Note over C: 900 sama dengan 900, lolos
```

Adapter cuma meneruskan input dan jawaban. Adapter **tidak boleh** menghitung
diskon sendiri. Kalau menghitung sendiri, yang dites adalah salinannya, bukan
`main.js`.

#### Arti hasilnya

```mermaid
flowchart TD
  Q1{"Ada jawaban<br/>yang berbeda?"}
  Q1 -->|"Ya"| F["FAILED<br/>exit 1"]
  Q1 -->|"Tidak"| Q2{"Semua kasus<br/>selesai dicek?"}
  Q2 -->|"Ya"| P["PASSED<br/>exit 0"]
  Q2 -->|"Tidak"| I["INCONCLUSIVE<br/>exit 2"]
```

`INCONCLUSIVE` berarti pengecekan tidak selesai dan belum ada perbedaan yang
ditemukan, misalnya karena program crash, timeout, atau Bend tidak ada. Ini
bukan berarti lolos.

#### Cara menjalankan

Butuh Node.js dan Bend 2:

```bash
npm run conformance
```

| Kelompok | Yang dites |
|---|---|
| `fixture` | 11 contoh di [fixtures.json](conformance/fixtures.json), termasuk input yang harus ditolak |
| `grid` | semua kombinasi harga 0–300 dan diskon 0–105 |
| `random` | 1.000 input acak, harga sampai 1 triliun dan diskon 0–105 |

Kalau gagal, pakai seed yang tampil untuk mengulang input acak yang sama:

```bash
SEED=123 npm run conformance
```

#### Batasan

- Hasil `PASSED` tetap bukan bukti formal untuk `main.js`.
- Compiler Bend dan runtime JS ikut dipercaya.
- Di hasil compile ke JS, `Nat` maksimal 2^48 − 1. Lewat dari itu, program
  error. Karena itu harga acak dibatasi sampai 1 triliun.
- Bilangan negatif, desimal, dan string bukan `Nat`. Kasus itu dan harga yang
  terlalu besar hanya dicek dengan jawaban di `fixtures.json`.
- Untuk input yang ditolak, yang dibandingkan hanya statusnya, bukan pesan
  error-nya.

#### Latihan

1. Di `main.js`, ganti `Math.floor` jadi `Math.ceil`. Jalankan `PROOF.bend` dan
   `npm run conformance`. Kenapa proof tetap lolos, tapi test-nya gagal?
   Setelah selesai, kembalikan ke `Math.floor`.
2. Buat bug yang cuma muncul di satu harga tertentu di atas 300. Apakah test
   selalu menemukannya? Apa bedanya dengan proof?
