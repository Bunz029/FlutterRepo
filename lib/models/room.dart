class Room {
  final int id;
  final String name;
  final String? description;
  final int buildingId;
  final String? panoramaImagePath;
  final String? thumbnailPath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Room({
    required this.id,
    required this.name,
    this.description,
    required this.buildingId,
    this.panoramaImagePath,
    this.thumbnailPath,
    this.createdAt,
    this.updatedAt,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['room_name'] ?? 'Unknown Room',
      description: json['description'],
      buildingId: json['building_id'] ?? 0,
      panoramaImagePath: json['panorama_image_path'],
      thumbnailPath: json['thumbnail_path'],
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'].toString()) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.tryParse(json['updated_at'].toString()) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'building_id': buildingId,
      'panorama_image_path': panoramaImagePath,
      'thumbnail_path': thumbnailPath,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Helper method to get the full panorama image URL
  String getPanoramaImageUrl(String baseUrl) {
    if (panoramaImagePath == null || panoramaImagePath!.isEmpty) {
      return 'https://via.placeholder.com/800x400?text=No+360+Image';
    }
    return '$baseUrl/${panoramaImagePath!}';
  }

  // Helper method to get the full thumbnail URL
  String getThumbnailUrl(String baseUrl) {
    if (thumbnailPath == null || thumbnailPath!.isEmpty) {
      return 'https://via.placeholder.com/200x150?text=No+Thumbnail';
    }
    return '$baseUrl/${thumbnailPath!}';
  }
}
