class Target {
  final String id;
  final String judul;
  final bool selesai;
  final DateTime tenggat;

  Target({
    String? id,
    required this.judul,
    this.selesai = false,
    required this.tenggat,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': selesai,
      'selesai': selesai,
      'tenggat': tenggat.toIso8601String(),
    };
  }

  factory Target.fromJson(Map<String, dynamic> json) {
    return Target(
      id: json['id'] as String,
      judul: json['judul'] as String,
      selesai: json['selesai'] as bool? ?? false,
      tenggat: DateTime.parse(json['tenggat'] as String),
    );
  }

  Target copyWith({String? judul, bool? selesai, DateTime? tenggat}) {
    return Target(
      id: id,
      judul: judul ?? this.judul,
      selesai: selesai ?? this.selesai,
      tenggat: tenggat ?? this.tenggat,
    );
  }
}
