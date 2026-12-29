enum JenisMutasi { masuk, keluar }

class BarangAtk {
  BarangAtk({
    this.id,
    required this.kodeSku,
    required this.namaBarang,
    required this.kategori,
    this.satuan = 'pcs',
    required this.hargaSatuan,
    required this.stok,
  });

  final int? id;
  final String kodeSku;
  final String namaBarang;
  final String kategori;
  final String satuan;
  final double hargaSatuan;
  final int stok;

  BarangAtk copyWith({
    int? id,
    String? kodeSku,
    String? namaBarang,
    String? kategori,
    String? satuan,
    double? hargaSatuan,
    int? stok,
  }) {
    return BarangAtk(
      id: id ?? this.id,
      kodeSku: kodeSku ?? this.kodeSku,
      namaBarang: namaBarang ?? this.namaBarang,
      kategori: kategori ?? this.kategori,
      satuan: satuan ?? this.satuan,
      hargaSatuan: hargaSatuan ?? this.hargaSatuan,
      stok: stok ?? this.stok,
    );
  }
}