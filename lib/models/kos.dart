class Kos {
  final String id;
  final String ownerId;
  final String name;
  final double price;
  final String facilities;
  final String photoPath;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int availableRooms;
  final String status;
  final String? rejectionReason;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.price,
    required this.facilities,
    required this.photoPath,
    this.address,
    this.latitude,
    this.longitude,
    this.availableRooms = 0,
    required this.status,
    this.rejectionReason,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Kos.fromJson(Map<String, dynamic> json) {
    return Kos(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      facilities: json['facilities'] as String,
      photoPath: json['photo_path'] as String,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      availableRooms: (json['available_rooms'] as num?)?.toInt() ?? 0,
      status: json['status'] as String,
      rejectionReason: json['rejection_reason'] as String?,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: json['reviewed_at'] == null
          ? null
          : DateTime.parse(json['reviewed_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'price': price,
      'facilities': facilities,
      'photo_path': photoPath,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'available_rooms': availableRooms,
      'status': status,
      'rejection_reason': rejectionReason,
      'reviewed_by': reviewedBy,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
