# Penjelasan `Input.pde`

File ini menangani semua interaksi pengguna dari mouse dan keyboard. Prinsipnya sederhana: fungsi di sini **tidak menggambar apa-apa**, tugasnya hanya mengubah variabel di `State.pde` agar `draw()` merender tampilan baru.

## 1. Pelindung Area HUD & Deteksi Objek (Baris 1-24)
- `boolean dragAktif`: mencatat apakah klik mouse dimulai di area 3D (bukan di atas panel HUD).
- **`diDalamHUD(float mx, float my)` (Baris 3-7):**
  - Mengecek apakah koordinat pointer `(mx, my)` berada di dalam kotak panel kiri (`x: 20..430, y: 20..162`) atau kotak panel kanan (`x: width-350..width-20, y: 20..198`).
  - Gunanya supaya mengklik atau menggeser mouse di atas teks HUD tidak ikut memutar objek 3D di belakangnya.
- **`cariObjekDiKursor(float mx, float my)` (Baris 9-16):**
  - Menghitung jarak 2D dari pointer mouse ke titik pusat layar masing-masing objek (`layarX[i], layarY[i]`) memakai `dist(...)`.
  - Jika jaraknya kurang dari `85` piksel, fungsi mengembalikan indeks objek (`0`, `1`, atau `2`); jika tidak mengenai objek mana pun, mengembalikan `-1`.
- **`updateKursor()` (Baris 18-24):**
  - Dipanggil tiap frame di `draw()`. Jika mouse berada di atas salah satu objek (dan di luar HUD), kursor berubah menjadi tangan (`cursor(HAND)`) sebagai tanda bisa diklik; selain itu kembali ke panah normal (`cursor(ARROW)`).

## 2. Event Mouse (Baris 26-50)
- **`mousePressed()` (Baris 26-36):**
  - Jika klik di dalam HUD, matikan `dragAktif` dan keluar (`return`).
  - Jika klik di area 3D, nyalakan `dragAktif = true`, lalu cek `cariObjekDiKursor(...)`. Jika kena salah satu objek, ubah `objekTerpilih`.
- **`mouseReleased()` (Baris 38-40):** mematikan `dragAktif = false` saat tombol mouse dilepas.
- **`mouseDragged()` (Baris 42-46):**
  - Hanya jalan jika `dragAktif == true`.
  - Selisih gerak horizontal `(mouseX - pmouseX) * 0.012` memutar `rotY[objekTerpilih]` (kiri-kanan).
  - Selisih gerak vertikal `(mouseY - pmouseY) * 0.012` memutar `rotX[objekTerpilih]` (atas-bawah), dibatasi `constrain(..., -ROT_X_BATAS, ROT_X_BATAS)` agar objek tidak jungkir balik.
- **`mouseWheel(MouseEvent event)` (Baris 48-50):**
  - Mengubah `zoomZ` sebesar `25` per langkah guliran scroll, dibatasi antara `ZOOM_MIN` (`-250`) dan `ZOOM_MAX` (`180`).

## 3. Event Keyboard: `keyPressed()` (Baris 52-84)
Menangani seluruh tombol pintas:
- `1`, `2`, `3`: langsung memilih objek `0` (Kubus), `1` (Bola), atau `2` (Piramida).
- `Spasi` (`' '`): membalik nilai `autoRotasi = !autoRotasi` (jeda/lanjut seluruh animasi `dt`).
- `A`, `D`, `L`, `O`: menyalakan/mematikan Ambient Light, Directional Light, Point Light, dan Orbit lampu titik (huruf besar dan kecil keduanya diterima).
- `W`: mengganti warna lampu titik secara melingkar memakai modulo `(indexWarna + 1) % warnaLampu.length` sehingga setelah indeks terakhir otomatis kembali ke `0`.
- `+`/`=` dan `-`/`_`: menaikkan/menurunkan `kecerahan` per `0.1`, dibatasi `constrain(..., CERAH_MIN, CERAH_MAX)` (`20%` sampai `130%`).
- `R`: memanggil `resetState()` untuk mengembalikan seluruh pengaturan ke awal.
- **Tombol Panah (`key == CODED`, Baris 77-83):** di Processing, tombol non-karakter seperti panah dibaca lewat `keyCode` (`LEFT`, `RIGHT`, `UP`, `DOWN`). Ini menyediakan cara memutar objek terpilih lewat keyboard tanpa mouse.

## Contoh Modifikasi Cepat Saat UAS
- **Membuat drag mouse lebih sensitif:** ubah pengali `0.012` di baris 44-45 menjadi `0.025`.
- **Memperbesar radius area klik objek:** ubah angka `85` di baris 11 menjadi `100`.
- **Menambah tombol keyboard baru (misal `F` untuk meluruskan rotasi objek aktif):** tambah blok `else if (key == 'f' || key == 'F') { rotX[objekTerpilih] = ROT_X_AWAL[objekTerpilih]; rotY[objekTerpilih] = 0; }` di `keyPressed()`.

## Pertanyaan yang Sering Ditanya Dosen
- **Bagaimana cara kerja pemilihan objek 3D saat diklik mouse?** `Models.pde` memproyeksikan titik pusat 3D tiap objek ke koordinat layar 2D dengan `screenX()`/`screenY()`, lalu `Input.pde` mengecek apakah jarak mouse ke titik 2D itu `< 85` piksel via `dist()`.
- **Apa bedanya `key` dan `keyCode`?** `key` dipakai untuk huruf/angka/simbol biasa (`'1'`, `'a'`, `' '`), sedangkan `keyCode` dipakai untuk tombol khusus seperti panah (`LEFT`, `RIGHT`, `UP`, `DOWN`) saat `key == CODED`.
- **Kenapa kecerahan dan zoom memakai `constrain()`?** Untuk menjaga nilai tetap di batas aman (uji batas UAS), supaya angka tidak pernah menjadi negatif atau melebihi batas maksimum.
