class ApiException implements Exception {
  const ApiException(this.message, {this.scenario, this.requestId});

  final String message;
  final String? scenario;
  final String? requestId;

  @override
  String toString() {
    final details = <String>[];
    if (scenario != null && scenario!.isNotEmpty) {
      details.add('Scenario: $scenario');
    }
    if (requestId != null && requestId!.isNotEmpty) {
      details.add('Request-ID: $requestId');
    }
    return details.isEmpty ? message : '$message\n(${details.join(' · ')})';
  }
}

class TreeItem {
  const TreeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.commonName,
    required this.healthStatus,
    required this.heightM,
    required this.wateringIntervalDays,
    required this.communityName,
    required this.address,
    required this.contactName,
    required this.speciesId,
    required this.volunteerId,
    this.imageUrl,
    this.imageAlt,
    this.imageCredit,
    this.imageSourceUrl,
    this.imageLicense,
    this.imageLicenseUrl,
  });

  final String id;
  final String title;
  final String description;
  final String status;
  final String commonName;
  final String healthStatus;
  final double heightM;
  final int wateringIntervalDays;
  final String communityName;
  final String address;
  final String contactName;
  final String speciesId;
  final String volunteerId;
  final String? imageUrl;
  final String? imageAlt;
  final String? imageCredit;
  final String? imageSourceUrl;
  final String? imageLicense;
  final String? imageLicenseUrl;

  factory TreeItem.fromJson(Map<String, dynamic> json) {
    if (json['id'] is! String || json['title'] is! String) {
      throw const FormatException('ข้อมูลต้นไม้ขาดฟิลด์ id หรือ title');
    }

    final location = json['location'] is Map<String, dynamic>
        ? json['location'] as Map<String, dynamic>
        : <String, dynamic>{};
    final contact = json['contact'] is Map<String, dynamic>
        ? json['contact'] as Map<String, dynamic>
        : <String, dynamic>{};
    final related = json['related'] is Map<String, dynamic>
        ? json['related'] as Map<String, dynamic>
        : <String, dynamic>{};

    return TreeItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] is String
          ? json['description'] as String
          : 'ไม่มีคำอธิบายเพิ่มเติม',
      status: json['status'] is String ? json['status'] as String : 'active',
      commonName: json['common_name'] is String
          ? json['common_name'] as String
          : 'ไม่ระบุชนิดไม้',
      healthStatus: json['health_status'] is String
          ? json['health_status'] as String
          : 'healthy',
      heightM: json['height_m'] is num ? (json['height_m'] as num).toDouble() : 0.0,
      wateringIntervalDays: json['watering_interval_days'] is num
          ? (json['watering_interval_days'] as num).toInt()
          : 3,
      communityName: location['name'] is String
          ? location['name'] as String
          : 'ไม่ระบุชุมชน',
      address: location['address'] is String ? location['address'] as String : '',
      contactName: contact['name'] is String ? contact['name'] as String : '-',
      speciesId: json['species_id'] is String
          ? json['species_id'] as String
          : (related['species_id'] is String ? related['species_id'] as String : ''),
      volunteerId: json['caretaker_id'] is String
          ? json['caretaker_id'] as String
          : (related['volunteers_id'] is String
              ? related['volunteers_id'] as String
              : ''),
      imageUrl: json['image_url'] is String ? json['image_url'] as String : null,
      imageAlt: json['image_alt'] is String ? json['image_alt'] as String : null,
      imageCredit:
          json['image_credit'] is String ? json['image_credit'] as String : null,
      imageSourceUrl: json['image_source_url'] is String
          ? json['image_source_url'] as String
          : null,
      imageLicense:
          json['image_license'] is String ? json['image_license'] as String : null,
      imageLicenseUrl: json['image_license_url'] is String
          ? json['image_license_url'] as String
          : null,
    );
  }
}

class SpeciesItem {
  const SpeciesItem({
    required this.id,
    required this.title,
    required this.scientificName,
    required this.sunlight,
    required this.waterNeed,
    required this.matureHeightM,
    required this.floweringMonths,
  });

  final String id;
  final String title;
  final String scientificName;
  final String sunlight;
  final String waterNeed;
  final double matureHeightM;
  final List<String> floweringMonths;

  factory SpeciesItem.fromJson(Map<String, dynamic> json) {
    if (json['id'] is! String || json['title'] is! String) {
      throw const FormatException('ข้อมูลสายพันธุ์ขาดฟิลด์ id หรือ title');
    }
    final months = json['flowering_months'] is List
        ? (json['flowering_months'] as List).whereType<String>().toList()
        : <String>[];

    return SpeciesItem(
      id: json['id'] as String,
      title: json['title'] as String,
      scientificName: json['scientific_name'] is String
          ? json['scientific_name'] as String
          : '-',
      sunlight: json['sunlight'] is String ? json['sunlight'] as String : '-',
      waterNeed: json['water_need'] is String ? json['water_need'] as String : '-',
      matureHeightM: json['mature_height_m'] is num
          ? (json['mature_height_m'] as num).toDouble()
          : 0.0,
      floweringMonths: months,
    );
  }
}

class VolunteerItem {
  const VolunteerItem({
    required this.id,
    required this.title,
    required this.communityName,
    required this.contactName,
    required this.skills,
    required this.availableDays,
    required this.treesCaredFor,
  });

  final String id;
  final String title;
  final String communityName;
  final String contactName;
  final List<String> skills;
  final List<String> availableDays;
  final int treesCaredFor;

  factory VolunteerItem.fromJson(Map<String, dynamic> json) {
    if (json['id'] is! String || json['title'] is! String) {
      throw const FormatException('ข้อมูลอาสาสมัครขาดฟิลด์ id หรือ title');
    }
    final location = json['location'] is Map<String, dynamic>
        ? json['location'] as Map<String, dynamic>
        : <String, dynamic>{};
    final contact = json['contact'] is Map<String, dynamic>
        ? json['contact'] as Map<String, dynamic>
        : <String, dynamic>{};

    return VolunteerItem(
      id: json['id'] as String,
      title: json['title'] as String,
      communityName: location['name'] is String
          ? location['name'] as String
          : 'ไม่ระบุชุมชน',
      contactName: contact['name'] is String ? contact['name'] as String : '-',
      skills: json['skills'] is List
          ? (json['skills'] as List).whereType<String>().toList()
          : <String>[],
      availableDays: json['available_days'] is List
          ? (json['available_days'] as List).whereType<String>().toList()
          : <String>[],
      treesCaredFor:
          json['trees_cared_for'] is num ? (json['trees_cared_for'] as num).toInt() : 0,
    );
  }
}