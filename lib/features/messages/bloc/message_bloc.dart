import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/message_repository.dart';
import '../../../data/models/message_model.dart';
import '../../../core/services/connectivity_service.dart';
import 'message_event.dart';
import 'message_state.dart';

/// BLoC for managing message state
class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final MessageRepository _repository;
  StreamSubscription<bool>? _connectivitySubscription;
  StreamSubscription<MessageModel>? _messageSubscription;

  MessageBloc({required MessageRepository repository})
      : _repository = repository,
        super(const MessageInitial()) {
    on<LoadConversations>(_onLoadConversations);
    on<LoadConversation>(_onLoadConversation);
    on<SendMessage>(_onSendMessage);
    on<MarkMessageRead>(_onMarkMessageRead);
    on<MarkConversationRead>(_onMarkConversationRead);
    on<DeleteMessage>(_onDeleteMessage);
    on<SearchMessages>(_onSearchMessages);
    on<ClearSearch>(_onClearSearch);
    on<LoadContacts>(_onLoadContacts);
    on<SelectConversation>(_onSelectConversation);
    on<StartNewConversation>(_onStartNewConversation);
    on<SyncMessages>(_onSyncMessages);
    on<SubscribeToMessages>(_onSubscribeToMessages);
    on<UnsubscribeFromMessages>(_onUnsubscribeFromMessages);
    on<NewMessageReceived>(_onNewMessageReceived);

    // Listen for connectivity changes
    _connectivitySubscription =
        ConnectivityService.onlineStream.listen((isOnline) {
      final currentState = state;
      if (isOnline && currentState is MessageLoaded) {
        // Re-sync when back online
        _repository.syncPendingMessages();
      }
    });
  }

  Future<void> _onLoadConversations(
    LoadConversations event,
    Emitter<MessageState> emit,
  ) async {
    emit(const MessageLoading());

    try {
      final conversations = await _repository.getConversations(event.userId);
      final unreadCount = await _repository.getUnreadCount(event.userId);
      final pendingCount = await _repository.getPendingSyncCount();

      emit(MessageLoaded(
        userId: event.userId,
        conversations: conversations,
        unreadCount: unreadCount,
        pendingSyncCount: pendingCount,
        isOffline: !ConnectivityService.isOnline,
      ));
    } catch (e) {
      emit(MessageError('Failed to load conversations: $e'));
    }
  }

  Future<void> _onLoadConversation(
    LoadConversation event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;

    try {
      final messages =
          await _repository.getConversation(event.userId, event.otherUserId);

      if (currentState is MessageLoaded) {
        emit(currentState.copyWith(currentMessages: messages));
      } else {
        emit(MessageLoaded(userId: event.userId, currentMessages: messages));
      }
    } catch (e) {
      emit(MessageError('Failed to load conversation: $e',
          previousState: currentState is MessageLoaded ? currentState : null));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded) return;

    emit(MessageSending(currentState));

    try {
      final sent = await _repository.sendMessage(event.message);

      // Add to current messages
      final updatedMessages = [...currentState.currentMessages, sent];

      // Update conversations
      final conversations =
          await _repository.getConversations(event.message.senderId);
      final pendingCount = await _repository.getPendingSyncCount();

      emit(MessageSent(currentState.copyWith(
        currentMessages: updatedMessages,
        conversations: conversations,
        pendingSyncCount: pendingCount,
        isSending: false,
      )));

      emit(currentState.copyWith(
        currentMessages: updatedMessages,
        conversations: conversations,
        pendingSyncCount: pendingCount,
      ));
    } catch (e) {
      emit(MessageError('Failed to send message: $e',
          previousState: currentState));
    }
  }

  Future<void> _onMarkMessageRead(
    MarkMessageRead event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await _repository.markAsRead(event.messageId);

      final currentState = state;
      if (currentState is MessageLoaded) {
        // Update message in list
        final updatedMessages = currentState.currentMessages.map((m) {
          if (m.id == event.messageId) {
            return m.copyWith(isRead: true, readAt: DateTime.now());
          }
          return m;
        }).toList();

        emit(currentState.copyWith(
          currentMessages: updatedMessages,
          unreadCount:
              currentState.unreadCount > 0 ? currentState.unreadCount - 1 : 0,
        ));
      }
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _onMarkConversationRead(
    MarkConversationRead event,
    Emitter<MessageState> emit,
  ) async {
    try {
      await _repository.markConversationAsRead(event.userId, event.senderId);

      final currentState = state;
      if (currentState is MessageLoaded) {
        // Update unread count
        final unreadCount = await _repository.getUnreadCount(event.userId);

        // Update conversations
        final updatedConversations = currentState.conversations.map((c) {
          if (c.otherUserId == event.senderId) {
            return c.copyWith(unreadCount: 0);
          }
          return c;
        }).toList();

        emit(currentState.copyWith(
          conversations: updatedConversations,
          unreadCount: unreadCount,
        ));
      }
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _onDeleteMessage(
    DeleteMessage event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded) return;

    try {
      await _repository.deleteMessage(event.messageId);

      final updatedMessages = currentState.currentMessages
          .where((m) => m.id != event.messageId)
          .toList();

      emit(currentState.copyWith(currentMessages: updatedMessages));
    } catch (e) {
      emit(MessageError('Failed to delete message: $e',
          previousState: currentState));
    }
  }

  Future<void> _onSearchMessages(
    SearchMessages event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded) return;

    emit(currentState.copyWith(isSearching: true, searchQuery: event.query));

    try {
      final results =
          await _repository.searchMessages(event.userId, event.query);
      emit(currentState.copyWith(
        currentMessages: results,
        isSearching: false,
        searchQuery: event.query,
      ));
    } catch (e) {
      emit(currentState.copyWith(isSearching: false));
    }
  }

  void _onClearSearch(ClearSearch event, Emitter<MessageState> emit) {
    final currentState = state;
    if (currentState is MessageLoaded) {
      emit(currentState.copyWith(
        currentMessages: [],
        clearSearchQuery: true,
        isSearching: false,
      ));
    }
  }

  Future<void> _onLoadContacts(
    LoadContacts event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;

    try {
      final contacts =
          await _repository.getContacts(event.userId, event.userRole);

      if (currentState is MessageLoaded) {
        emit(currentState.copyWith(contacts: contacts));
      } else {
        emit(MessageLoaded(userId: event.userId, contacts: contacts));
      }
    } catch (e) {
      // Silently fail
    }
  }

  void _onSelectConversation(
    SelectConversation event,
    Emitter<MessageState> emit,
  ) {
    final currentState = state;
    if (currentState is MessageLoaded) {
      emit(currentState.copyWith(selectedConversation: event.conversation));
    }
  }

  void _onStartNewConversation(
    StartNewConversation event,
    Emitter<MessageState> emit,
  ) {
    final currentState = state;
    if (currentState is MessageLoaded) {
      final otherUserId = event.contact['id'] as String;
      final userId = currentState.userId;
      final conversation = ConversationModel(
        id: '${userId}_$otherUserId',
        otherUserId: otherUserId,
        otherUserName: event.contact['full_name'] as String,
        otherUserRole: event.contact['role'] as String?,
        otherUserAvatar: event.contact['avatar_url'] as String?,
        unreadCount: 0,
      );
      emit(currentState.copyWith(
        selectedConversation: conversation,
        currentMessages: [],
      ));
    }
  }

  Future<void> _onSyncMessages(
    SyncMessages event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded) return;

    try {
      await _repository.syncPendingMessages();
      await _repository.syncFromServer(event.userId);

      final conversations = await _repository.getConversations(event.userId);
      final unreadCount = await _repository.getUnreadCount(event.userId);
      final pendingCount = await _repository.getPendingSyncCount();

      emit(currentState.copyWith(
        conversations: conversations,
        unreadCount: unreadCount,
        pendingSyncCount: pendingCount,
        isOffline: false,
      ));
    } catch (e) {
      // Silently fail
    }
  }

  void _onSubscribeToMessages(
    SubscribeToMessages event,
    Emitter<MessageState> emit,
  ) {
    _messageSubscription?.cancel();
    _messageSubscription = _repository.newMessageStream.listen((message) {
      add(NewMessageReceived(message));
    });
    _repository.subscribeToMessages(event.userId);
  }

  void _onUnsubscribeFromMessages(
    UnsubscribeFromMessages event,
    Emitter<MessageState> emit,
  ) {
    _messageSubscription?.cancel();
    _messageSubscription = null;
    _repository.unsubscribeFromMessages();
  }

  void _onNewMessageReceived(
    NewMessageReceived event,
    Emitter<MessageState> emit,
  ) {
    final currentState = state;
    if (currentState is MessageLoaded) {
      // Add to current messages if in the same conversation
      List<MessageModel> updatedMessages = currentState.currentMessages;
      if (currentState.selectedConversation?.otherUserId ==
          event.message.senderId) {
        updatedMessages = [...currentState.currentMessages, event.message];
      }

      // Update unread count
      final newUnreadCount = currentState.unreadCount + 1;

      // Update conversations
      final updatedConversations = currentState.conversations.map((c) {
        if (c.otherUserId == event.message.senderId) {
          return c.copyWith(
            lastMessage: event.message,
            unreadCount: c.unreadCount + 1,
          );
        }
        return c;
      }).toList();

      emit(currentState.copyWith(
        currentMessages: updatedMessages,
        conversations: updatedConversations,
        unreadCount: newUnreadCount,
      ));
    }
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    _messageSubscription?.cancel();
    _repository.dispose();
    return super.close();
  }
}
