# belajar-fv

Belajar *formal verification* lewat dua program kecil. Aturannya dibuktikan
dengan [Bend 2](https://bend-lang.com), lalu program JavaScript-nya dites
terhadap model yang sudah terbukti itu.

Setelah selesai, kamu bisa menjelaskan:

- bedanya **terbukti**, **dites**, dan **asumsi**
- kenapa proof yang lolos belum tentu berarti programnya benar
- cara menulis aturan yang tidak bisa diakali fungsi curang
- fungsi adapter dan oracle

Cukup paham JavaScript dasar. Tidak perlu pernah memakai Bend.

## Mulai

1. Install [Node.js](https://nodejs.org) dan Bend 2:

   ```bash
   curl -fsSL https://bend-lang.com/install.sh | sh
   ```

2. Clone repo ini. Tidak perlu `npm install`.

   ```bash
   git clone https://github.com/algonacci/belajar-fv.git
   ```

   ```bash
   cd belajar-fv
   ```

3. Jalankan semuanya:

   ```bash
   npm test
   ```

Semuanya benar kalau proof menampilkan `ALL PROOFS CHECK`, perbandingan
menampilkan `PASSED`, dan semua bug menampilkan `CAUGHT`.

Repo ini dites di macOS dengan Node.js 26 dan Bend 2.0.40. Versi Bend lain bisa
punya syntax yang berbeda. Script mencari Bend di `~/.bend/bin/bend`, lalu di
PATH. Kalau lokasinya lain, isi variabel `BEND` dengan path lengkapnya.

| Perintah | Yang dicek |
|---|---|
| `npm run proof` | Apakah model Bend memenuhi semua law? |
| `npm run conformance` | Apakah jawaban program JS sama dengan model Bend? |
| `npm run bugs` | Apakah bug yang sengaja ditanam ketahuan? |
| `npm test` | Ketiganya |

Untuk satu pelajaran saja, tambahkan namanya, misalnya
`npm run proof discount`.

## Gambaran besar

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

`main.js` dan `main.bend` ditulis terpisah, jadi kesamaan keduanya adalah
asumsi. Jarak ini disebut *model-code gap*. Testing memperkecil jaraknya, tapi
tidak menghilangkannya.

## Istilah

| Istilah | Artinya | Contoh |
|---|---|---|
| Precondition | Syarat sebelum fungsi boleh berjalan | diskon 0–100 |
| Postcondition | Yang harus benar tentang hasilnya | diskon 100% = gratis |
| Invariant | Yang harus selalu terjaga | sisa + penarikan = saldo |
| Assertion | Pengecekan di satu titik atau satu contoh | `console.assert(...)` |
| Formal specification | Aturan yang ditulis persis sehingga bisa dicek mesin | `LAWS.bend` |
| Law | Satu aturan di Bend | `conserves_balance` |
| Model | Versi program yang dibuktikan | `main.bend` |
| Oracle | Penentu jawaban yang benar saat testing | model Bend versi JS |
| Adapter | Penghubung antara test dan program asli | `tools/adapter.js` |

## Isi repo

```text
discount/            Pelajaran 1: menghitung diskon
withdraw/            Pelajaran 2: menarik saldo
  requirements.md    aturan dalam bahasa manusia (hanya withdraw)
  fv/LAWS.bend       aturan formal
  fv/main.bend       model
  fv/PROOF.bend      bukti
  program/main.js    program asli
  fixtures.json      contoh input dan jawabannya
  lesson.js          pengaturan test dan daftar bug
tools/               adapter dan script test, dipakai kedua pelajaran
PEMBAHASAN.md        jawaban latihan 1–13, checklist latihan 14
```

## Cara membaca Bend

```python
law sub_self:
  for n: Nat
  {Nat.sub(n, n) == 0n : Nat}

def sub_self(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      sub_self(p)
```

- `law` adalah klaim: untuk setiap `n`, `n - n = 0`.
- `def` dengan nama yang sama adalah buktinya.
- `Nat` adalah bilangan bulat 0, 1, 2, dan seterusnya. `0n` adalah nol, dan
  `1n+p` adalah satu lebih besar dari `p`.
- `{==}` berarti kedua sisi menghasilkan nilai yang sama setelah dihitung.
- `sub_self(p)` memakai bukti untuk angka yang lebih kecil. Ini disebut
  **induksi**.
- `%bukti : pola` mengganti satu sisi persamaan dengan sisi lainnya. Ini
  disebut **rewrite**. Tanda `_` menunjukkan bagian yang diganti.
- `Some{x}` berarti ada hasil `x`. `None{}` berarti ditolak.
- Tanda `+` di depan variabel berarti variabel itu boleh dipakai lebih dari
  sekali. Tanda `-` berarti variabel itu hanya dipakai untuk pengecekan.
- `exs x` berarti ada nilai `x` yang memenuhi klaim, dan bukti harus
  memberikannya.

Kalau bingung saat menulis bukti, tulis `?goal`. Bend akan menampilkan apa yang
masih harus dibuktikan. Panduan lengkapnya ada di perintah `bend guide`.

## Pelajaran 1: diskon

`calculateDiscount(price, discount)` menghitung harga setelah diskon. Harga dan
diskon adalah bilangan bulat, dan potongannya dibulatkan ke bawah. Contohnya,
harga 999 dengan diskon 10% mendapat potongan 99, jadi harga akhirnya 900.

| Konsep | JavaScript | Law di Bend |
|---|---|---|
| Precondition | `throw` | `accepts_valid`, `rejects_invalid` |
| Postcondition | `console.assert` | `zero_discount`, `full_discount`, `rounds_down` |
| Invariant | `console.assert` (kecuali law terakhir) | `never_exceeds_price`, `conserves_price`, `bigger_discount_never_costs_more` |
| Assertion | contoh dengan `console.assert` | `twenty_percent_of_100` |

Di Bend, bilangan negatif tidak perlu dicek karena tidak bisa menjadi `Nat`.

### Proof hanya sekuat aturannya

Fungsi ini salah:

```js
const cheat = (price, discount) =>
  discount === 100 ? 0 : price === 100 && discount === 20 ? 80 : price;
```

Harga 2 dengan diskon 50% seharusnya menjadi 1, tapi `cheat` menghasilkan 2.
Kalau aturannya hanya enam law berikut, fungsi ini tetap lolos untuk diskon
0–100, asalkan diskon di atas 100 ditolak:

`accepts_valid`, `rejects_invalid`, `zero_discount`, `full_discount`,
`never_exceeds_price`, dan `twenty_percent_of_100`.

Karena itu ada dua law lain:

- `rounds_down`: sisa pembagian harus kurang dari 100, jadi hanya ada satu
  potongan harga yang benar.
- `conserves_price`: harga akhir + potongan = harga awal.

Bersama `accepts_valid`, keduanya menentukan **tepat satu harga akhir** untuk
setiap harga dan diskon 0–100.

## Pelajaran 2: tarik saldo

Mulai dari [requirements.md](withdraw/requirements.md), lalu baca
[LAWS.bend](withdraw/fv/LAWS.bend) sebelum kodenya:

```mermaid
flowchart LR
  R["Requirements"] --> L["Law"]
  L --> M["Model Bend"]
  M --> P["Proof"]
  P --> J["Program JS"]
  J --> A["Tes lewat adapter"]
  A --> B["Tanam bug"]
```

Law di sini hanya melihat hasil `withdraw`, bukan rumus di dalamnya. Jadi, isi
fungsinya boleh diubah selama hasilnya tetap memenuhi aturan. Buktinya mungkin
perlu disesuaikan.

## Cara kerja adapter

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

Adapter hanya meneruskan input dan jawaban. Adapter **tidak boleh** menghitung
jawabannya sendiri. Kalau menghitung sendiri, yang dites adalah salinannya,
bukan `main.js`.

Adapter juga bisa dicoba langsung:

```bash
echo '{"id":"1","input":[999,10]}' | node tools/adapter.js discount
```

Setiap pelajaran dites dengan tiga kelompok input:

| Kelompok | `discount` | `withdraw` |
|---|---|---|
| `fixture` | 11 contoh | 11 contoh |
| `grid` | semua kombinasi harga 0–300 dan diskon 0–105 | semua kombinasi saldo dan penarikan 0–150 |
| `random` | 1.000 input, harga sampai 1 triliun | 1.000 input, masing-masing sampai 1 triliun |

Input acak berubah setiap kali dijalankan. Untuk mengulang input yang sama,
pakai seed yang ditampilkan:

```bash
SEED=123 npm run conformance
```

### Arti hasilnya

```mermaid
flowchart TD
  Q1{"Ada jawaban<br/>yang berbeda?"}
  Q1 -->|"Ya"| F["FAILED<br/>exit 1"]
  Q1 -->|"Tidak"| Q2{"Semua kasus<br/>selesai dicek?"}
  Q2 -->|"Ya"| P["PASSED<br/>exit 0"]
  Q2 -->|"Tidak"| I["INCONCLUSIVE<br/>exit 2"]
```

Diagram ini berlaku untuk `npm run conformance`. `INCONCLUSIVE` bukan berarti
lolos. Artinya, pengecekan tidak selesai dan belum ada perbedaan yang ditemukan,
misalnya karena program crash, timeout, Bend tidak ada, atau fixture berbeda
dengan model.

`npm run bugs` menanam bug di salinan sementara, jadi `main.js` tidak berubah.
Bug hanya dihitung `CAUGHT` kalau hasilnya `FAILED`.

## Latihan

Coba jawab dulu sebelum membuka [PEMBAHASAN.md](PEMBAHASAN.md). Setelah latihan
yang mengubah kode, kembalikan kodenya dan pastikan `npm test` lolos lagi.

### Tahap 1: pahami aturannya

1. Jelaskan setiap law di `discount/fv/LAWS.bend` dengan satu kalimat.
2. Kenapa `rounds_down` dan `conserves_price` harus dipakai bersama?
3. Kalau `PROOF.bend` lolos, kenapa `main.js` belum tentu benar?

### Tahap 2: rusak kodenya

Tebak hasilnya dulu, baru jalankan `npm run proof discount` dan
`npm run conformance discount`.

4. Di `discount/program/main.js`, ganti `Math.floor` menjadi `Math.ceil`.
5. Di `discount/fv/main.bend`, ganti `Nat.sub` menjadi `Nat.add` di
   `final_price`. Law mana yang benar-benar salah? Law mana yang tetap benar,
   tapi mungkin perlu bukti baru?
6. Di `discount/program/main.js`, buat bug yang hanya muncul di satu harga
   tertentu di atas 300. Jalankan beberapa kali. Apakah selalu ketahuan?

### Tahap 3: tulis buktinya

Di `discount/fv/PROOF.bend`, hapus isi `def`, tapi biarkan `law`-nya. Lalu tulis
ulang buktinya:

7. `sub_self`: induksi
8. `add_zero`: induksi dan rewrite
9. `sub_add`: gabungan beberapa lemma dan kasus yang mustahil
10. Tantangan: `bigger_discount_never_costs_more`

### Tahap 4: coba curangi `withdraw`

11. Kalau `accepts_enough_balance` dihapus, fungsi salah apa yang bisa lolos?
12. Kalau `conserves_balance` dihapus, fungsi salah apa yang bisa lolos?
13. Kalau `rejects_insufficient_balance` dihapus, apakah ada fungsi salah yang
    bisa lolos?

### Tahap 5: buat sendiri

14. Buat `deposit(balance, amount)` dengan tujuh langkah di Pelajaran 2. Untuk
    latihan ini, saldo tidak punya batas maksimal di model Bend. Tentukan sendiri
    apa yang harus dilakukan program JS kalau angkanya terlalu besar. Setelah itu,
    tambahkan `deposit` ke `LESSONS` di `tools/lessons.js`.

### Kamu sudah selesai kalau bisa

- [ ] menjelaskan setiap law tanpa melihat pembahasan
- [ ] menulis ulang bukti `sub_self` dan `add_zero`
- [ ] menemukan fungsi curang saat ada law penting yang dihapus
- [ ] membuat bug yang ketahuan test dan bug yang lolos dari test
- [ ] menjelaskan mana yang terbukti, dites, dan masih berupa asumsi

## Batasan

| Status | Bagian |
|---|---|
| **Terbukti** | Model Bend memenuhi 9 law `discount` dan 3 law `withdraw`, dicek dengan checker utama Bend |
| **Dites** | Jawaban `main.js` sama dengan model untuk input yang dicoba. Input yang tidak bisa diproses model dicek dengan `fixtures.json` |
| **Asumsi** | Law sesuai dengan yang kita mau, dan semua alat yang dipakai bekerja dengan benar: checker dan compiler Bend, Node.js, serta script di `tools/` |

- Buktinya belum dicek dengan `bend PROOF.bend --verdict`. Pengecekan kedua ini
  memakai kernel Bend yang sudah dibuktikan di Lean, dan butuh Lean 4.34.0.
- Di hasil compile ke JavaScript, `Nat` maksimal 2^48 − 1. Lewat dari itu,
  model error, jadi input acak dibatasi sampai 1 triliun.
- Bilangan negatif, desimal, dan string bukan `Nat`. Kasus itu hanya dicek
  dengan jawaban di `fixtures.json`. Begitu juga harga yang terlalu besar untuk
  model.
- Untuk input yang ditolak, test hanya membandingkan statusnya, bukan pesan
  error-nya.
- Proyek ini hanya menguji perhitungan. Database, akses bersamaan, dan
  keamanan tidak termasuk, jadi jangan dipakai untuk transaksi sungguhan.
