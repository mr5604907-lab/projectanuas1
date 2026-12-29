import 'dart:io';

import 'package:projectanuas1/models/barang_atk.dart';
import 'package:projectanuas1/repositories/barang_repository.dart';
import 'package:projectanuas1/services/toko_atk_service.dart';
import 'package:projectanuas1/src/database/mysql_connection.dart';

Future<void> main() async {
  DatabaseHandle? db;
  try {
    db = await openDatabase();
    final repo = MysqlBarangRepository(db.connection);
    final service = TokoAtkService(repo);

    while (true) {
      print('\n=== MANAJEMEN TOKO ATK ===');
      print('1. Tambah barang');
      print('2. Lihat daftar barang');
      print('3. Catat transaksi masuk/keluar');
      print('4. Lihat total nilai stok');
      print('5. Hapus barang');
      print('0. Keluar');
      stdout.write('Pilih menu: ');

      final pilihan = stdin.readLineSync()?.trim();
      switch (pilihan) {
        case '1':
          await _tambahBarang(service);
          break;
        case '2':
          await _lihatBarang(service);
          break;
        case '3':
          await _catatTransaksi(service);
          break;
        case '4':
          await _lihatTotalNilaiStok(service);
          break;
        case '5':
          await _hapusBarang(service);
          break;
        case '0':
          print('Keluar dari aplikasi.');
          return;
        default:
          print('Pilihan tidak valid.');
      }
    }
  } catch (e) {
    print('Terjadi kesalahan: $e');
  } finally {
    await db?.close();
  }
}

Future<void> _tambahBarang(TokoAtkService service) async {
  stdout.write('Kode SKU: ');
  final kodeSku = stdin.readLineSync()?.trim() ?? '';

  stdout.write('Nama barang: ');
  final namaBarang = stdin.readLineSync()?.trim() ?? '';

  stdout.write('Kategori: ');
  final kategori = stdin.readLineSync()?.trim() ?? '';

  stdout.write('Satuan (default pcs): ');
  final satuanInput = stdin.readLineSync()?.trim() ?? '';
  final satuan = satuanInput.isEmpty ? 'pcs' : satuanInput;

  stdout.write('Harga satuan: ');
  final harga = double.tryParse(stdin.readLineSync()?.trim() ?? '');

  stdout.write('Stok awal: ');
  final stok = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  if (kodeSku.isEmpty ||
      namaBarang.isEmpty ||
      kategori.isEmpty ||
      harga == null ||
      harga < 0 ||
      stok == null ||
      stok < 0) {
    print('Input tidak valid. Pastikan semua data terisi dengan benar.');
    return;
  }

  final barang = BarangAtk(
    kodeSku: kodeSku,
    namaBarang: namaBarang,
    kategori: kategori,
    satuan: satuan,
    hargaSatuan: harga,
    stok: stok,
  );

  await service.tambahBarang(barang);
  print('Barang berhasil ditambahkan.');
}

Future<void> _lihatBarang(TokoAtkService service) async {
  final daftar = await service.daftarBarang();
  if (daftar.isEmpty) {
    print('Belum ada data barang.');
    return;
  }

  print('\n--- Daftar Barang ---');
  for (final b in daftar) {
    print(
      'ID: ${b.id} | SKU: ${b.kodeSku} | ${b.namaBarang} (${b.kategori}) '
      '| Rp${b.hargaSatuan.toStringAsFixed(0)}/${b.satuan} | Stok: ${b.stok}',
    );
  }
}

Future<void> _catatTransaksi(TokoAtkService service) async {
  stdout.write('ID Barang: ');
  final barangId = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  stdout.write('Jenis mutasi (masuk/keluar): ');
  final jenisInput = stdin.readLineSync()?.trim().toLowerCase() ?? '';

  stdout.write('Jumlah: ');
  final jumlah = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  stdout.write('Keterangan (opsional): ');
  final keterangan = stdin.readLineSync();

  if (barangId == null || jumlah == null) {
    print('ID barang dan jumlah harus berupa angka.');
    return;
  }

  final JenisMutasi jenis;
  if (jenisInput == 'masuk') {
    jenis = JenisMutasi.masuk;
  } else if (jenisInput == 'keluar') {
    jenis = JenisMutasi.keluar;
  } else {
    print('Jenis mutasi harus "masuk" atau "keluar".');
    return;
  }

  try {
    await service.catatTransaksi(
      barangId: barangId,
      jenis: jenis,
      jumlah: jumlah,
      keterangan: keterangan,
    );
    print('Transaksi berhasil dicatat.');
  } catch (e) {
    print('Gagal mencatat transaksi: $e');
  }
}

Future<void> _lihatTotalNilaiStok(TokoAtkService service) async {
  final total = await service.hitungTotalNilaiStok();
  print('Total nilai stok saat ini: Rp${total.toStringAsFixed(0)}');
}

Future<void> _hapusBarang(TokoAtkService service) async {
  stdout.write('ID barang yang akan dihapus: ');
  final id = int.tryParse(stdin.readLineSync()?.trim() ?? '');
  if (id == null) {
    print('ID harus berupa angka.');
    return;
  }

  await service.hapusBarang(id);
  print('Barang dengan ID $id berhasil dihapus.');
}