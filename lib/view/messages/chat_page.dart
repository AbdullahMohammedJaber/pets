import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/chat/chat_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/state_views.dart';

/// One conversation: opened from Messages ([conversationId]) or from a
/// clinic's profile ([providerProfileId]), where it continues an earlier chat
/// with the clinic or starts one with the first message.
class ChatPage extends StatelessWidget {
  final String title;
  final String? conversationId;
  final String? providerProfileId;

  const ChatPage({
    super.key,
    required this.title,
    this.conversationId,
    this.providerProfileId,
  }) : assert(conversationId != null || providerProfileId != null);

  ChatPage.conversation(ConversationModel conversation, {Key? key})
    : this(key: key, title: conversation.name, conversationId: conversation.id);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) => ChatCubit(
            conversationId: conversationId,
            providerProfileId: providerProfileId,
          )..load(),
      child: _ChatView(title: title),
    );
  }
}

class _ChatView extends StatefulWidget {
  final String title;

  const _ChatView({required this.title});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The list is reversed: its end is the top, where older pages load.
  void _onScroll() {
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<ChatCubit>().loadOlder();
    }
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(0, duration: AppMotion.medium, curve: AppMotion.enter);
    }
    final sent = await context.read<ChatCubit>().send(text);
    if (sent || !mounted) return;
    showMessage('messages.send_failed'.tr(), value: false);
    // Gives the text back so it can be sent again.
    if (_text.text.isEmpty) _text.text = text;
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: widget.title,
      scrollable: false,
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatCubit, DataState<List<MessageModel>>>(
              builder: (context, state) {
                final messages = state.data;
                if (messages == null) {
                  return state.isFailure
                      ? ErrorView(
                        message: state.message,
                        onRetry: context.read<ChatCubit>().load,
                        statusCode: state.statusCode,
                        loginMessage: 'guest.required.messages'.tr(),
                      )
                      : const LoadingView();
                }
                final count = messages.length;
                // Reversed so the newest message sits at the bottom and new
                // ones stay in view without scrolling.
                return ListView.separated(
                  controller: _scroll,
                  reverse: true,
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 22.h),
                  itemCount: count,
                  // Tighter between consecutive messages of the same side.
                  separatorBuilder: (_, i) {
                    final same =
                        messages[count - 1 - i].isMine ==
                        messages[count - 2 - i].isMine;
                    return SizedBox(height: same ? 4.h : 14.h);
                  },
                  itemBuilder: (context, i) {
                    final message = messages[count - 1 - i];
                    return FadeSlideIn(
                      key: ValueKey(message.id),
                      offsetY: 12,
                      duration: AppMotion.medium,
                      child: _Bubble(message: message),
                    );
                  },
                );
              },
            ),
          ),
          _Composer(controller: _text, onSend: _send),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final MessageModel message;

  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final r = Radius.circular(18.w);
    // The tail corner, on the sender's side at the bottom.
    final tail = Radius.circular(4.w);
    final time = DateFormat.Hm(
      context.locale.languageCode,
    ).format(message.sentAt);
    final pending = message.isPending;
    final metaColor =
        mine ? AppColors.white.withValues(alpha: 0.8) : AppColors.statValue;
    return Align(
      alignment:
          mine
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: AnimatedOpacity(
          duration: AppMotion.fast,
          opacity: pending ? 0.7 : 1,
          child: Container(
            padding: EdgeInsets.fromLTRB(14.w, 10.w, 14.w, 8.w),
            decoration: BoxDecoration(
              color: mine ? null : AppColors.white,
              gradient:
                  mine
                      ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF12B5D1), AppColors.primary],
                      )
                      : null,
              border: mine ? null : Border.all(color: AppColors.fieldBorder),
              borderRadius: BorderRadiusDirectional.only(
                topStart: r,
                topEnd: r,
                bottomStart: mine ? r : tail,
                bottomEnd: mine ? tail : r,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      mine
                          ? AppColors.primary.withValues(alpha: 0.22)
                          : const Color(0x0F000000),
                  offset: const Offset(0, 3),
                  blurRadius: 8,
                ),
              ],
            ),
            // Sized to the text: short messages get a short bubble.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  widthFactor: 1,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    message.text,
                    style: AppTextStyles.roboto(
                      14,
                      color: mine ? AppColors.white : AppColors.secondary,
                      lineHeight: 20,
                    ),
                  ),
                ),
                SizedBox(height: 4.w),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      time,
                      style: AppTextStyles.inter(
                        10,
                        color: metaColor,
                        lineHeight: 14,
                      ),
                    ),
                    if (mine) ...[
                      SizedBox(width: 4.w),
                      pending
                          ? Icon(Icons.schedule, size: 13.w, color: metaColor)
                          : AppIcon(
                            message.isRead
                                ? AppAssets.doubleCheck
                                : AppAssets.check,
                            size: 14,
                            color: message.isRead ? AppColors.white : metaColor,
                          ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The white message box with attach and microphone (send while typing).
class _Composer extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _Composer({required this.controller, required this.onSend});

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final typing = widget.controller.text.trim().isNotEmpty;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 12.h),
        child: Container(
          constraints: BoxConstraints(minHeight: 56.w),
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 8.w, 8.w, 8.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(28.w),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                offset: Offset(0, 3),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  minLines: 1,
                  maxLines: 4,
                  // Plain text keyboard so Enter sends instead of a new line.
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => widget.onSend(),
                  cursorColor: AppColors.primary,
                  style: AppTextStyles.roboto(14),
                  decoration: InputDecoration.collapsed(
                    hintText: 'messages.hint'.tr(),
                    hintStyle: AppTextStyles.roboto(
                      12,
                      color: AppColors.grey500,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // Lights up once there's something to send.
              Pressable(
                onTap: typing ? widget.onSend : null,
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  width: 40.w,
                  height: 40.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: typing ? AppColors.primary : AppColors.iconCircle,
                  ),
                  child: Icon(
                    Icons.send_rounded,
                    size: 20.w,
                    color: typing ? AppColors.white : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
