import 'package:mysql1/mysql1.dart';
import 'package:projectanuas1/models/barang_atk.dart';

abstract interface class BarangRepository {
  Future<void> tambah(BarangAtk barang);
  Future<List<BarangAtk>> semua();
  Future<BarangAtk?> cariById(int id);
  Future<void> perbaruiStok(int barangId, int stokBaru);
  Future<void> catatMutasi({
    required int barangId,
    required JenisMutasi jenis,
    required int jumlah,
    required double hargaSatuan,
    String? keterangan,
  });
  Future<void> hapus(int id);
}

class MysqlBarangRepository implements BarangRepository {
  MysqlBarangRepository(this._connection);

  final MySqlConnection _connection;

  @override
  Future<void> tambah(BarangAtk barang) async {
    await _connection.query(
      'INSERT INTO barang_atk (kode_sku, nama_barang, kategori, satuan, harga_satuan, stok) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [
        barang.kodeSku,
        barang.namaBarang,
        barang.kategori,
        barang.satuan,
        barang.hargaSatuan,
        barang.stok,
      ],
    );
  }

  @override
  Future<List<BarangAtk>> semua() async {
    final results = await _connection.query(
      'SELECT id, kode_sku, nama_barang, kategori, satuan, harga_satuan, stok '
      'FROM barang_atk ORDER BY id ASC',
    );

    return results.map(_mapRow).toList();
  }

  @override
  Future<BarangAtk?> cariById(int id) async {
    final results = await _connection.query(
      'SELECT id, kode_sku, nama_barang, kategori, satuan, harga_satuan, stok '
      'FROM barang_atk WHERE id = ? LIMIT 1',
      [id],
    );

    if (results.isEmpty) {
      return null;
    }
    return _mapRow(results.first);
  }

  @override
  Future<void> perbaruiStok(int barangId, int stokBaru) async {
    await _connection.query(
      'UPDATE barang_atk SET stok = ? WHERE id = ?',
      [stokBaru, barangId],
    );
  }

  @override
  Future<void> catatMutasi({
    required int barangId,
    required JenisMutasi jenis,
    required int jumlah,
    required double hargaSatuan,
    String? keterangan,
  }) async {
    final jenisStr = jenis == JenisMutasi.masuk ? 'masuk' : 'keluar';
    final totalHarga = hargaSatuan * jumlah;

    await _connection.query(
      'INSERT INTO transaksi_atk (barang_id, jenis_mutasi, jumlah, harga_satuan, total_harga, keterangan) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [barangId, jenisStr, jumlah, hargaSatuan, totalHarga, keterangan],
    );
  }

  @override
  Future<void> hapus(int id) async {
    await _connection.query(
      'DELETE FROM barang_atk WHERE id = ?',
      [id],
    );
  }

  BarangAtk _mapRow(ResultRow row) {
    final rawHarga = row['harga_satuan'];
    final harga = rawHarga is num
        ? rawHarga.toDouble()
        : double.parse(rawHarga.toString());

    final rawStok = row['stok'];
    final stok = rawStok is int ? rawStok : int.parse(rawStok.toString());

    final rawId = row['id'];
    final id = rawId is int ? rawId : int.parse(rawId.toString());

    return BarangAtk(
      id: id,
      kodeSku: row['kode_sku'].toString(),
      namaBarang: row['nama_barang'].toString(),
      kategori: row['kategori'].toString(),
      satuan: row['satuan'].toString(),
      hargaSatuan: harga,
      stok: stok,
    );
  }
}