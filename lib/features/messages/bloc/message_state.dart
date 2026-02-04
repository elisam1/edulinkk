import 'package:equatable/equatable.dart';
import '../../../data/models/message_model.dart';

/// States for MessageBloc
abstract class MessageState extends Equatable {
  const MessageState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class MessageInitial extends MessageState {
  const MessageInitial();
}

/// Loading state
class MessageLoading extends MessageState {
  const MessageLoading();
}

/// Loaded state with conversations
class MessageLoaded extends MessageState {
  final String userId;
  final List<ConversationModel> conversations;
  final List<MessageModel> currentMessages;
  final List<Map<String, dynamic>> contacts;
  final ConversationModel? selectedConversation;
  final int unreadCount;
  final int pendingSyncCount;
  final String? searchQuery;
  final bool isSearching;
  final bool isOffline;
  final bool isSending;

  const MessageLoaded({
    required this.userId,
    this.conversations = const [],
    this.currentMessages = const [],
    this.contacts = const [],
    this.selectedConversation,
    this.unreadCount = 0,
    this.pendingSyncCount = 0,
    this.searchQuery,
    this.isSearching = false,
    this.isOffline = false,
    this.isSending = false,
  });

  MessageLoaded copyWith({
    String? userId,
    List<ConversationModel>? conversations,
    List<MessageModel>? currentMessages,
    List<Map<String, dynamic>>? contacts,
    ConversationModel? selectedConversation,
    int? unreadCount,
    int? pendingSyncCount,
    String? searchQuery,
    bool? isSearching,
    bool? isOffline,
    bool? isSending,
    bool clearSelectedConversation = false,
    bool clearSearchQuery = false,
  }) {
    return MessageLoaded(
      userId: userId ?? this.userId,
      conversations: conversations ?? this.conversations,
      currentMessages: currentMessages ?? this.currentMessages,
      contacts: contacts ?? this.contacts,
      selectedConversation: clearSelectedConversation
          ? null
          : (selectedConversation ?? this.selectedConversation),
      unreadCount: unreadCount ?? this.unreadCount,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      searchQuery: clearSearchQuery ? null : (searchQuery ?? this.searchQuery),
      isSearching: isSearching ?? this.isSearching,
      isOffline: isOffline ?? this.isOffline,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        conversations,
        currentMessages,
        contacts,
        selectedConversation,
        unreadCount,
        pendingSyncCount,
        searchQuery,
        isSearching,
        isOffline,
        isSending,
      ];
}

/// Sending message state
class MessageSending extends MessageState {
  final MessageLoaded previousState;

  const MessageSending(this.previousState);

  @override
  List<Object?> get props => [previousState];
}

/// Message sent successfully
class MessageSent extends MessageState {
  final MessageLoaded updatedState;

  const MessageSent(this.updatedState);

  @override
  List<Object?> get props => [updatedState];
}

/// Error state
class MessageError extends MessageState {
  final String message;
  final MessageLoaded? previousState;

  const MessageError(this.message, {this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}
