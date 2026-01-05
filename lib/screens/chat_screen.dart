import 'package:flutter/material.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:tuc/constants/api_constants.dart';
import 'package:tuc/constants/app_theme.dart';
import 'package:tuc/services/intent_service.dart';
import 'package:tuc/services/response_generator.dart';
import 'package:tuc/services/chat_storage_service.dart';
import 'package:tuc/services/auth_service.dart';
import 'package:tuc/services/jadwal_cache_service.dart';
import 'package:tuc/models/user_profile.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late InMemoryChatController _chatController;
  final IntentService _intentService = IntentService();
  final ResponseGenerator _responseGenerator = ResponseGenerator();
  final ChatStorageService _storageService = ChatStorageService();
  
  bool _isLoading = false;
  bool _isInitialized = false;
  List<Message> _messages = [];
  
  // User profile state
  UserProfile? _userProfile;
  bool _profileLoaded = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
    _loadUserProfile();
    _warmupCache();
  }
  
  /// Warmup jadwal cache in background
  /// Pre-fetch today and tomorrow's schedule if expired
  Future<void> _warmupCache() async {
    try {
      final cacheService = JadwalCacheService();
      await cacheService.warmup();
    } catch (e) {
      // Silently fail - cache warmup is not critical
      // User will still get data on first query
    }
  }
  
  /// Load user profile
  Future<void> _loadUserProfile() async {
    try {
      final authService = AuthService();
      final profile = await authService.ensureAuthenticated();
      setState(() {
        _userProfile = profile;
        _profileLoaded = true;
      });
    } catch (e) {
      print('Error loading user profile: $e');
      // Don't block UI, just log error
      setState(() {
        _profileLoaded = true; // Still mark as loaded to unblock UI
      });
    }
  }

  /// Initialize chat with welcome message and load history
  Future<void> _initializeChat() async {
    try {
      // Load chat history from storage
      final savedMessages = await _storageService.loadMessages();

      // If no saved messages, add welcome message
      if (savedMessages.isEmpty) {
        // Try to load profile for personalized welcome
        final authService = AuthService();
        UserProfile? profile;
        try {
          profile = await authService.getCachedProfile();
        } catch (e) {
          // Ignore profile loading error for welcome message
        }
        
        final userName = profile?.displayName ?? 'Mahasiswa';
        final welcomeText = 'Halo $userName! 👋\n\n${ApiConstants.welcomeMessage}';
        
        _messages = [
          Message.text(
            id: const Uuid().v4(),
            authorId: ApiConstants.botUserId,
            createdAt: DateTime.now(),
            text: welcomeText,
          ),
        ];
      } else {
        // Remove duplicate IDs if any
        final Set<String> seenIds = {};
        final List<Message> uniqueMessages = [];
        
        for (final message in savedMessages) {
          final messageId = (message as dynamic).id.toString();
          if (!seenIds.contains(messageId)) {
            seenIds.add(messageId);
            uniqueMessages.add(message);
          }
        }
        
        _messages = uniqueMessages;
      }
      
      _chatController = InMemoryChatController(messages: _messages);

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing chat: $e');
      // Clear corrupted storage and start fresh
      await _storageService.clearMessages();
      
      // Initialize with welcome message on error
      _messages = [
        Message.text(
          id: const Uuid().v4(),
          authorId: ApiConstants.botUserId,
          createdAt: DateTime.now(),
          text: ApiConstants.welcomeMessage,
        ),
      ];
      _chatController = InMemoryChatController(messages: _messages);
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  /// Handle message send
  Future<void> _handleMessageSend(String text) async {
    if (text.trim().isEmpty) return;

    // Create and insert user message
    final userMessage = Message.text(
      id: const Uuid().v4(),
      authorId: ApiConstants.currentUserId,
      createdAt: DateTime.now(),
      text: text.trim(),
    );
    
    await _chatController.insertMessage(userMessage);
    
    // Update local list for storage
    _messages = [userMessage, ..._messages];
    
    // Save messages after user message
    _saveMessagesDebounced();

    // Show loading indicator
    setState(() {
      _isLoading = true;
    });

    try {
      // Call intent service
      final intentResponse = await _intentService.predictIntent(text.trim());
      
      // Generate bot response
      final botResponseText = await _responseGenerator.generateResponse(intentResponse);
      
      // Wait a bit to simulate more natural conversation
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Create and insert bot message
      final botMessage = Message.text(
        id: const Uuid().v4(),
        authorId: ApiConstants.botUserId,
        createdAt: DateTime.now(),
        text: botResponseText,
      );
      
      await _chatController.insertMessage(botMessage);
      
      // Update local list for storage
      _messages = [botMessage, ..._messages];
      
      // Save messages after bot response
      _saveMessagesDebounced();
      
    } catch (e) {
      print('Error processing message: $e');
      
      // Show error message to user
      final errorMessage = Message.text(
        id: const Uuid().v4(),
        authorId: ApiConstants.botUserId,
        createdAt: DateTime.now(),
        text: _responseGenerator.generateErrorResponse(e.toString()),
      );
      
      await _chatController.insertMessage(errorMessage);
      
      // Update local list for storage
      _messages = [errorMessage, ..._messages];
      
      // Save messages after error message
      _saveMessagesDebounced();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  /// Debounced save to avoid too many writes
  void _saveMessagesDebounced() {
    Future.delayed(const Duration(milliseconds: 500), () {
      _storageService.saveMessages(_messages);
    });
  }

  /// Resolve user information
  Future<User?> _resolveUser(String userId) async {
    if (userId == ApiConstants.botUserId) {
      return User(
        id: ApiConstants.botUserId,
        name: ApiConstants.botName,
        imageSource: null,
      );
    } else {
      return User(
        id: userId,
        name: 'You',
        imageSource: null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.support_agent,
                color: AppTheme.telkomRed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    ApiConstants.botName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_profileLoaded && _userProfile != null)
                    Text(
                      _userProfile!.displayName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    )
                  else if (!_profileLoaded)
                    const Text(
                      'Memuat...',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                      ),
                    )
                  else
                    Text(
                      _isLoading ? 'Mengetik...' : 'Online',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_profileLoaded && _userProfile != null)
            IconButton(
              icon: const Icon(Icons.account_circle),
              onPressed: _showProfileDialog,
              tooltip: 'Profil',
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') {
                _showClearChatDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline),
                    SizedBox(width: 8),
                    Text('Hapus Riwayat Chat'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isInitialized
          ? Chat(
              chatController: _chatController,
              currentUserId: ApiConstants.currentUserId,
              onMessageSend: _handleMessageSend,
              resolveUser: _resolveUser,
              builders: Builders(
                textMessageBuilder: (context, message, index, {
                  required bool isSentByMe,
                  MessageGroupStatus? groupStatus,
                }) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSentByMe
                          ? AppTheme.userMessageColor
                          : AppTheme.botMessageColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: isSentByMe
                            ? AppTheme.userMessageTextColor
                            : AppTheme.botMessageTextColor,
                        fontSize: 16,
                      ),
                    ),
                  );
                },
              ),
            )
          : const Center(
              child: CircularProgressIndicator(),
      ),
    );
  }
  
  /// Show user profile dialog
  void _showProfileDialog() {
    if (_userProfile == null) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil Saya'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_userProfile!.fullname?.isNotEmpty == true) ...[
                const Text('Nama:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_userProfile!.fullname!),
                const SizedBox(height: 12),
              ],
              const Text('NIM:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(_userProfile!.numberid),
              const SizedBox(height: 12),
              if (_userProfile!.studyprogram?.isNotEmpty == true) ...[
                const Text('Program Studi:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_userProfile!.studyprogram!),
                const SizedBox(height: 12),
              ],
              if (_userProfile!.faculty?.isNotEmpty == true) ...[
                const Text('Fakultas:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_userProfile!.faculty!),
                const SizedBox(height: 12),
              ],
              if (_userProfile!.email?.isNotEmpty == true) ...[
                const Text('Email:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_userProfile!.email!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showLogoutConfirmation();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  /// Show logout confirmation
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService().clearSession();
              setState(() {
                _userProfile = null;
              });
              // Show confirmation
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logout berhasil. Login otomatis saat query berikutnya.'),
                  ),
                );
              }
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Show dialog to confirm clearing chat history
  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat Chat'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua riwayat chat? '
          'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              await _storageService.clearMessages();
              
              // Dispose old controller
              _chatController.dispose();
              
              // Clear current messages
              _messages.clear();
              
              // Add welcome message
              final welcomeMessage = Message.text(
                id: const Uuid().v4(),
                authorId: ApiConstants.botUserId,
                createdAt: DateTime.now(),
                text: ApiConstants.welcomeMessage,
              );
              
              _messages = [welcomeMessage];
              
              // Recreate controller with welcome message
              setState(() {
                _chatController = InMemoryChatController(messages: _messages);
                _isInitialized = true;
              });
              
              await _storageService.saveMessages(_messages);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
