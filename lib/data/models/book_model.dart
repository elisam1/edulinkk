import 'package:equatable/equatable.dart';

/// Book model for library resources
class BookModel extends Equatable {
  final String id;
  final String? schoolId;
  final String title;
  final String? author;
  final String? isbn;
  final String? category;
  final String? description;
  final String? coverUrl;
  final String? fileUrl;
  final double? fileSizeMb;
  final bool isDigital;
  final bool isAvailableOffline;
  final int totalCopies;
  final int availableCopies;
  final List<int>? gradeLevels;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Pricing fields
  final bool isFree;
  final double? priceWeekly; // Price for weekly access (e.g., 5 GHS)
  final double? priceMonthly; // Price for monthly access
  final String? currency; // Currency code (e.g., 'GHS')

  // Local-only fields
  final bool isDownloaded;
  final String? localFilePath;

  const BookModel({
    required this.id,
    this.schoolId,
    required this.title,
    this.author,
    this.isbn,
    this.category,
    this.description,
    this.coverUrl,
    this.fileUrl,
    this.fileSizeMb,
    this.isDigital = false,
    this.isAvailableOffline = false,
    this.totalCopies = 1,
    this.availableCopies = 1,
    this.gradeLevels,
    required this.createdAt,
    this.updatedAt,
    this.isFree = true,
    this.priceWeekly,
    this.priceMonthly,
    this.currency = 'GHS',
    this.isDownloaded = false,
    this.localFilePath,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as String,
      schoolId: json['school_id'] as String?,
      title: json['title'] as String,
      author: json['author'] as String?,
      isbn: json['isbn'] as String?,
      category: json['category'] as String?,
      description: json['description'] as String?,
      coverUrl: json['cover_url'] as String?,
      fileUrl: json['file_url'] as String?,
      fileSizeMb: (json['file_size_mb'] as num?)?.toDouble(),
      isDigital: json['is_digital'] as bool? ?? false,
      isAvailableOffline: json['is_available_offline'] as bool? ?? false,
      totalCopies: json['total_copies'] as int? ?? 1,
      availableCopies: json['available_copies'] as int? ?? 1,
      gradeLevels: (json['grade_levels'] as List<dynamic>?)?.cast<int>(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      isFree: json['is_free'] as bool? ?? true,
      priceWeekly: (json['price_weekly'] as num?)?.toDouble(),
      priceMonthly: (json['price_monthly'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'GHS',
      isDownloaded: json['is_downloaded'] as bool? ?? false,
      localFilePath: json['local_file_path'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'description': description,
      'cover_url': coverUrl,
      'file_url': fileUrl,
      'file_size_mb': fileSizeMb,
      'is_digital': isDigital,
      'is_available_offline': isAvailableOffline,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
      'grade_levels': gradeLevels,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_free': isFree,
      'price_weekly': priceWeekly,
      'price_monthly': priceMonthly,
      'currency': currency,
      'is_downloaded': isDownloaded,
      'local_file_path': localFilePath,
    };
  }

  BookModel copyWith({
    String? id,
    String? schoolId,
    String? title,
    String? author,
    String? isbn,
    String? category,
    String? description,
    String? coverUrl,
    String? fileUrl,
    double? fileSizeMb,
    bool? isDigital,
    bool? isAvailableOffline,
    int? totalCopies,
    int? availableCopies,
    List<int>? gradeLevels,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFree,
    double? priceWeekly,
    double? priceMonthly,
    String? currency,
    bool? isDownloaded,
    String? localFilePath,
  }) {
    return BookModel(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      category: category ?? this.category,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      fileUrl: fileUrl ?? this.fileUrl,
      fileSizeMb: fileSizeMb ?? this.fileSizeMb,
      isDigital: isDigital ?? this.isDigital,
      isAvailableOffline: isAvailableOffline ?? this.isAvailableOffline,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      gradeLevels: gradeLevels ?? this.gradeLevels,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFree: isFree ?? this.isFree,
      priceWeekly: priceWeekly ?? this.priceWeekly,
      priceMonthly: priceMonthly ?? this.priceMonthly,
      currency: currency ?? this.currency,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      localFilePath: localFilePath ?? this.localFilePath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        schoolId,
        title,
        author,
        isbn,
        category,
        description,
        coverUrl,
        fileUrl,
        fileSizeMb,
        isDigital,
        isAvailableOffline,
        totalCopies,
        availableCopies,
        gradeLevels,
        createdAt,
        updatedAt,
        isFree,
        priceWeekly,
        priceMonthly,
        currency,
        isDownloaded,
        localFilePath,
      ];
}
