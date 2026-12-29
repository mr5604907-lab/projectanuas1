import 'package:projectanuas1/models/barang_atk.dart';
import 'package:projectanuas1/repositories/barang_repository.dart';

class TokoAtkService {
  TokoAtkService(this._repository);

  final BarangRepository _repository;

  Future<void> tambahBarang(BarangAtk barang) async {
    await _repository.tambah(barang);
  }

  Future<List<BarangAtk>> daftarBarang() async {
    return _repository.semua();
  }

  Future<double> hitungTotalNilaiStok() async {
    final items = await _repository.semua();
    var total = 0.0;
    for (final item in items) {
      total += item.hargaSatuan * item.stok;
    }
    return total;
  }

  Future<void> catatTransaksi({
    required int barangId,
    required JenisMutasi jenis,
    required int jumlah,
    String? keterangan,
  }) async {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah transaksi harus lebih dari 0.');
    }

    final barang = await _repository.cariById(barangId);
    if (barang == null) {
      throw StateError('Barang dengan ID $barangId tidak ditemukan.');
    }

    final stokBaru = jenis == JenisMutasi.masuk
        ? barang.stok + jumlah
        : barang.stok - jumlah;

    if (stokBaru < 0) {
      throw StateError(
        'Stok ${barang.namaBarang} tidak mencukupi (tersisa ${barang.stok}).',
      );
    }

    await _repository.perbaruiStok(barangId, stokBaru);
    await _repository.catatMutasi(
      barangId: barangId,
      jenis: jenis,
      jumlah: jumlah,
      hargaSatuan: barang.hargaSatuan,
      keterangan: keterangan?.trim().isEmpty == true ? null : keterangan?.trim(),
    );
  }

  Future<void> hapusBarang(int id) async {
    await _repository.hapus(id);
  }
}