class Member {
  String id;
  String nama;
  String noHp;

  Member({required this.id, required this.nama, required this.noHp});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'noHp': noHp,
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'],
      nama: map['nama'],
      noHp: map['noHp'],
    );
  }
}
