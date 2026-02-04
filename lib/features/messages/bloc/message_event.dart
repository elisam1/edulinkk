import 'package:equatable/equatable.dart';
import '../../../data/models/message_model.dart';

/// Events for MessageBloc
abstract class MessageEvent extends Equatable {
  const MessageEvent();

  @override
  List<Object?> get props => [];
}

/// Load all conversations
class LoadConversations extends MessageEvent {
  final String userId;

  const LoadConversations(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Load messages in a conversation
class LoadConversation extends MessageEvent {
  final String userId;
  final String otherUserId;

  const LoadConversation({
    required this.userId,
    required this.otherUserId,
  });

  @override
  List<Object?> get props => [userId, otherUserId];
}

/// Send a new message
class SendMessage extends MessageEvent {
  final MessageModel message;

  const SendMessage(this.message);

  @override
  List<Object?> get props => [message];
}

/// Mark message as read
class MarkMessageRead extends MessageEvent {
  final String messageId;

  const MarkMessageRead(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// Mark conversation as read
class MarkConversationRead extends MessageEvent {
  final String userId;
  final String senderId;

  const MarkConversationRead({
    required this.userId,
    required this.senderId,
  });

  @override
  List<Object?> get props => [userId, senderId];
}

/// Delete a message
class DeleteMessage extends MessageEvent {
  final String messageId;

  const DeleteMessage(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// Search messages
class SearchMessages extends MessageEvent {
  final String userId;
  final String query;

  const SearchMessages({
    required this.userId,
    required this.query,
  });

  @override
  List<Object?> get props => [userId, query];
}

/// Clear search
class ClearSearch extends MessageEvent {
  const ClearSearch();
}

/// Load contacts
class LoadContacts extends MessageEvent {
  final String userId;
  final String userRole;

  const LoadContacts({
    required this.userId,
    required this.userRole,
  });

  @override
  List<Object?> get props => [userId, userRole];
}

/// Select a conversation
class SelectConversation extends MessageEvent {
  final ConversationModel conversation;

  const SelectConversation(this.conversation);

  @override
  List<Object?> get props => [conversation];
}

/// Start new conversation
class StartNewConversation extends MessageEvent {
  final Map<String, dynamic> contact;

  const StartNewConversation(this.contact);

  @override
  List<Object?> get props => [contact];
}

/// Sync messages
class SyncMessages extends MessageEvent {
  final String userId;

  const SyncMessages(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Subscribe to realtime messages
class SubscribeToMessages extends MessageEvent {
  final String userId;

  const SubscribeToMessages(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Unsubscribe from realtime messages
class UnsubscribeFromMessages extends MessageEvent {
  const UnsubscribeFromMessages();
}

/// New message received (internal event)
class NewMessageReceived extends MessageEvent {
  final MessageModel message;

  const NewMessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}
