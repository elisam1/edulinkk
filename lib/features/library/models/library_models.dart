import 'package:flutter/material.dart';

/// Book category model for store organization
class BookCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int bookCount;

  const BookCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.bookCount = 0,
  });
}

/// Book review model
class BookReview {
  final String id;
  final String bookId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final int helpfulCount;

  const BookReview({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.helpfulCount = 0,
  });
}

/// User's book ownership/subscription
class UserBook {
  final String id;
  final String bookId;
  final String userId;
  final DateTime acquiredAt;
  final DateTime? expiresAt;
  final bool isPermanent;
  final double? purchasePrice;
  final int readProgress;
  final DateTime? lastReadAt;

  const UserBook({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.acquiredAt,
    this.expiresAt,
    this.isPermanent = false,
    this.purchasePrice,
    this.readProgress = 0,
    this.lastReadAt,
  });

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isActive => isPermanent || !isExpired;
}

/// Store categories constant
const List<BookCategory> storeCategories = [
  BookCategory(
    id: 'all',
    name: 'All Books',
    icon: Icons.library_books,
    color: Color(0xFF6366F1),
  ),
  BookCategory(
    id: 'mathematics',
    name: 'Mathematics',
    icon: Icons.calculate,
    color: Color(0xFF3B82F6),
  ),
  BookCategory(
    id: 'science',
    name: 'Science',
    icon: Icons.science,
    color: Color(0xFF10B981),
  ),
  BookCategory(
    id: 'english',
    name: 'English',
    icon: Icons.translate,
    color: Color(0xFFF59E0B),
  ),
  BookCategory(
    id: 'history',
    name: 'History',
    icon: Icons.history_edu,
    color: Color(0xFFEF4444),
  ),
  BookCategory(
    id: 'geography',
    name: 'Geography',
    icon: Icons.public,
    color: Color(0xFF06B6D4),
  ),
  BookCategory(
    id: 'literature',
    name: 'Literature',
    icon: Icons.menu_book,
    color: Color(0xFF8B5CF6),
  ),
  BookCategory(
    id: 'technology',
    name: 'Technology',
    icon: Icons.computer,
    color: Color(0xFF64748B),
  ),
  BookCategory(
    id: 'free',
    name: 'Free Books',
    icon: Icons.card_giftcard,
    color: Color(0xFF22C55E),
  ),
];
