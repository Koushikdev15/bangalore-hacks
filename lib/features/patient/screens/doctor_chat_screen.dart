import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/auth_service.dart';
import 'package:provider/provider.dart';

class DoctorChatScreen extends StatefulWidget {
  final String patientId;
  final String doctorId;

  const DoctorChatScreen({super.key, required this.patientId, required this.doctorId});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
  }

  void _pickAndSendMedia() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() => _isSending = true);

    try {
      final storageService = StorageService();
      final url = await storageService.uploadFile(File(image.path), 'chat_media');
      if (url != null) {
        _sendMessage(mediaUrl: url);
      } else {
        // Fallback for demo: if Supabase fails (e.g., missing bucket config), map it to local storage path
        _sendMessage(mediaUrl: image.path);
      }
    } catch (e) {
      // Fallback for demo on exception
      _sendMessage(mediaUrl: image.path);
    }
  }

  void _sendMessage({String? mediaUrl}) async {
    final text = _messageController.text.trim();
    if (text.isEmpty && mediaUrl == null) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final isPatient = authService.currentUserRole == 'patient';

    // Use actual logged-in user ID as sender for correctness
    final currentId = authService.currentUserId ?? '';
    final senderId = currentId.isNotEmpty ? currentId : (isPatient ? widget.patientId : widget.doctorId);
    final receiverId = isPatient ? widget.doctorId : widget.patientId;

    setState(() => _isSending = true);
    if (text.isNotEmpty) _messageController.clear();

    final msg = ChatMessage(
      messageId: '',
      senderId: senderId,
      senderType: isPatient ? 'patient' : 'doctor',
      receiverId: receiverId,
      messageText: text,
      timestamp: DateTime.now(),
      isRead: false,
      mediaUrl: mediaUrl,
    );

    try {
      await authService.sendMessage(msg);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send message: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    if (mounted) {
      setState(() => _isSending = false);
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Chat header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Consumer<AuthService>(
            builder: (context, auth, _) {
              final isPatient = auth.currentUserRole == 'patient';
              final otherName = isPatient ? 'Dr. Koushik P' : 'S Akash'; // User specification
              final initials = isPatient ? 'KP' : 'SA';

              return Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF7B2FFF), Color(0xFFFF3B5C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(otherName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                        if (isPatient)
                          const Text('+91 9876543210 • 9:00 AM - 5:00 PM', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary))
                        else
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(color: AppTheme.accentColor, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 5),
                              const Text('Online', style: TextStyle(fontSize: 12, color: AppTheme.accentColor)),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (isPatient)
                    IconButton(
                      icon: const Icon(Icons.call_outlined, color: AppTheme.textPrimary),
                      onPressed: () async {
                        final Uri url = Uri.parse('tel:+919876543210');
                        if (!await launchUrl(url)) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Could not launch phone call')),
                            );
                          }
                        }
                      },
                    ),
                ],
              );
            },
          ),
        ),

        // Messages
        Expanded(
          child: StreamBuilder<List<ChatMessage>>(
            stream: Provider.of<AuthService>(context, listen: false).getChatMessages(widget.patientId, widget.doctorId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final messages = snapshot.data ?? [];
              
              if (messages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, size: 48, color: AppTheme.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      Text('No messages yet', style: TextStyle(color: AppTheme.textSecondary)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                reverse: true, // Newest at bottom
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (ctx, i) => _buildMessageBubble(messages[i]),
              );
            },
          ),
        ),

        // Input area
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            border: const Border(top: BorderSide(color: AppTheme.borderColor, width: 0.5)),
          ),
          child: Row(
            children: [
              IconButton(icon: const Icon(Icons.attach_file_rounded, color: AppTheme.textMuted, size: 20), onPressed: _pickAndSendMedia),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCardLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Message your doctor...',
                      hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                    maxLines: 3,
                    minLines: 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _sendMessage(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 8, spreadRadius: 1)],
                  ),
                  child: _isSending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final currentUserIsPatient = Provider.of<AuthService>(context, listen: false).currentUserRole == 'patient';
    final isFromPatient = message.senderType == 'patient';
    final time = DateFormat('h:mm a').format(message.timestamp);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isFromPatient ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isFromPatient) ...[
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7B2FFF), Color(0xFFFF3B5C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Center(child: Text('KR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9))),
            ),
            const SizedBox(width: 8),
          ],

          Flexible(
            child: Column(
              crossAxisAlignment: isFromPatient ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                  decoration: BoxDecoration(
                    gradient: isFromPatient ? AppTheme.primaryGradient : null,
                    color: isFromPatient ? null : AppTheme.bgCard,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isFromPatient ? 16 : 4),
                      bottomRight: Radius.circular(isFromPatient ? 4 : 16),
                    ),
                    border: isFromPatient ? null : Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: isFromPatient ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      if (message.mediaUrl != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: message.mediaUrl!.startsWith('http')
                              ? Image.network(
                                  message.mediaUrl!,
                                  width: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => 
                                      Container(width: 200, height: 150, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
                                )
                              : Image.file(
                                  File(message.mediaUrl!),
                                  width: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => 
                                      Container(width: 200, height: 150, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
                                ),
                        ),
                        if (message.messageText.isNotEmpty) const SizedBox(height: 8),
                      ],
                      if (message.messageText.isNotEmpty)
                        Text(
                          message.messageText,
                          style: TextStyle(
                            fontSize: 14,
                            color: isFromPatient ? Colors.white : AppTheme.textPrimary,
                          ),
                        ),
                      if (message.isProof) ...[
                        const SizedBox(height: 12),
                        _buildProofActions(message, isFromPatient, currentUserIsPatient),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(time, style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                    if (isFromPatient) ...[
                      const SizedBox(width: 4),
                      Icon(
                        message.isRead ? Icons.done_all_rounded : Icons.check_rounded,
                        size: 13,
                        color: message.isRead ? AppTheme.primaryColor : AppTheme.textMuted,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          if (isFromPatient) ...[
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Center(child: Text('SA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9))),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildProofActions(ChatMessage message, bool sentByPatient, bool currentUserIsPatient) {
    if (message.approvalStatus != null) {
      final isApproved = message.approvalStatus == 'approved';
      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: (isApproved ? AppTheme.successColor : AppTheme.dangerColor).withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: (isApproved ? AppTheme.successColor : AppTheme.dangerColor).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isApproved ? Icons.check_circle_rounded : Icons.cancel_rounded, 
                 color: isApproved ? AppTheme.successColor : AppTheme.dangerColor, size: 16),
            const SizedBox(width: 6),
            Text(isApproved ? 'Approved by Doctor' : 'Rejected by Doctor', 
                 style: TextStyle(color: isApproved ? AppTheme.successColor : AppTheme.dangerColor, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }

    if (currentUserIsPatient) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.warningColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.access_time_filled_rounded, color: AppTheme.warningColor, size: 16),
            SizedBox(width: 6),
            Text('Pending Doctor Review', style: TextStyle(color: AppTheme.warningColor, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }

    // Current user is Doctor, and status is null (pending)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text('Review Proof:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => _handleProofAction(message, 'approved'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Approve', style: TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _showRejectDialog(message),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.dangerColor,
                side: const BorderSide(color: AppTheme.dangerColor),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Reject', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ],
    );
  }

  void _handleProofAction(ChatMessage message, String action, {String? suggestion}) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    // 1. Update message approval status
    await authService.updateMessageApproval(message.messageId, action);
    
    // 2. Update task status if taskId exists
    if (message.taskId != null && message.taskId!.isNotEmpty) {
      await authService.updateTaskStatus(message.taskId!, action);
    }

    // 3. Send an automated doctor message if rejected
    if (action == 'rejected') {
      final taskTitle = message.messageText.replaceFirst('Proof submitted for: ', '');
      final suggestionText = suggestion ?? 'Please re-do the task and upload a clearer proof or follow the correct procedure.';
      final rejectMsg = ChatMessage(
        messageId: '',
        senderId: authService.currentUserId ?? 'doc001',
        senderType: 'doctor',
        receiverId: widget.patientId,
        messageText: 'I have reviewed your proof for "$taskTitle". $suggestionText',
        timestamp: DateTime.now(),
      );
      await authService.sendMessage(rejectMsg);
    }
  }

  void _showRejectDialog(ChatMessage message) {
    final TextEditingController suggestionController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Reject Proof', style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Provide a suggestion or reason for rejection:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: suggestionController,
              style: const TextStyle(color: AppTheme.textPrimary),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g. Photo is blurry, please use better lighting...',
                hintStyle: const TextStyle(color: AppTheme.textMuted),
                filled: true,
                fillColor: AppTheme.bgDark,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
          ElevatedButton(
            onPressed: () {
              final suggestion = suggestionController.text.trim();
              _handleProofAction(message, 'rejected', suggestion: suggestion.isNotEmpty ? suggestion : null);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerColor),
            child: const Text('Reject & Send', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
