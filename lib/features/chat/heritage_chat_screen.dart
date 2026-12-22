import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/heritage_theme.dart';
import '../../data/account_repository.dart';
import '../../data/heritage_chat_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/heritage_localizations.dart';
import '../shared/app_chrome.dart';
import '../workspace/workspace_widgets.dart';

class HeritageChatScreen extends ConsumerStatefulWidget {
  const HeritageChatScreen({super.key});

  @override
  ConsumerState<HeritageChatScreen> createState() => _HeritageChatScreenState();
}

class _HeritageChatScreenState extends ConsumerState<HeritageChatScreen> {
  static const _maxQuestionLength = 500;
  final _question = TextEditingController();
  final _conversation = ScrollController();
  final _turns = <({String question, ChatReply reply})>[];
  Completer<void>? _pending;
  ChatFailure? _failure;

  @override
  void dispose() {
    _pending?.complete();
    _question.dispose();
    _conversation.dispose();
    super.dispose();
  }

  KeyEventResult _composerKey(
    KeyEvent event,
    HeritageChatRepository repository,
  ) {
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    final value = _question.value;
    if ((key != LogicalKeyboardKey.enter &&
            key != LogicalKeyboardKey.numpadEnter) ||
        keyboard.isShiftPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        (value.isComposingRangeValid && !value.composing.isCollapsed) ||
        event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && _pending == null) {
      if (keyboard.isControlPressed) {
        final selection = value.selection;
        final start = selection.isValid ? selection.start : value.text.length;
        final end = selection.isValid ? selection.end : value.text.length;
        _question.value =
            LengthLimitingTextInputFormatter(
              _maxQuestionLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
            ).formatEditUpdate(
              value,
              TextEditingValue(
                text: value.text.replaceRange(start, end, '\n'),
                selection: TextSelection.collapsed(offset: start + 1),
              ),
            );
      } else {
        unawaited(_send(repository));
      }
    }
    return KeyEventResult.handled;
  }

  Widget _composer(BuildContext context, HeritageChatRepository repository) {
    final messages = AppLocalizations.of(context);
    final pending = _pending != null;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: context.heritage.line),
    );
    return Focus(
      canRequestFocus: false,
      onKeyEvent: (_, event) => _composerKey(event, repository),
      child: TextField(
        controller: _question,
        enabled: !pending,
        minLines: 1,
        maxLines: 4,
        maxLength: _maxQuestionLength,
        textInputAction: TextInputAction.send,
        onSubmitted: (_) => _send(repository),
        decoration: InputDecoration(
          labelText: messages.chatQuestion,
          alignLabelWithHint: true,
          filled: true,
          fillColor: Colors.white,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(
              color: context.heritage.heritage,
              width: 1.5,
            ),
          ),
          suffixIcon: Padding(
            padding: const EdgeInsets.all(6),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _question,
              builder: (context, value, _) => IconButton.filled(
                tooltip: messages.chatSend,
                onPressed: pending || value.text.trim().isEmpty
                    ? null
                    : () => _send(repository),
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: context.heritage.heritage,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.send_rounded, size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _clear() {
    _pending?.complete();
    setState(() {
      _pending = null;
      _turns.clear();
      _question.clear();
      _failure = null;
    });
  }

  bool get _isNearLatest =>
      !_conversation.hasClients || _conversation.position.extentAfter < 72;

  void _showLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_conversation.hasClients) return;
      _conversation.jumpTo(_conversation.position.maxScrollExtent);
    });
  }

  Future<void> _send(
    HeritageChatRepository repository, [
    String? suggestion,
  ]) async {
    final question = (suggestion ?? _question.text).trim();
    if (_pending != null || question.isEmpty) return;
    final locale = Localizations.localeOf(context).languageCode;
    final previous = _turns.isEmpty
        ? <String>[]
        : _turns.last.reply.sources.map((source) => source.id).toList();
    final pending = Completer<void>();
    setState(() {
      _pending = pending;
      _question.text = question;
      _failure = null;
    });
    FocusScope.of(context).unfocus();
    _showLatest();
    try {
      final reply = await repository.ask(
        question: question,
        locale: locale,
        previous: previous,
        canceled: pending.future,
      );
      if (!mounted || _pending != pending) return;
      final followReply = _isNearLatest;
      setState(() {
        if (_turns.length == 8) _turns.removeAt(0);
        _turns.add((question: question, reply: reply));
        _question.clear();
        _pending = null;
      });
      if (followReply) _showLatest();
    } on ChatException catch (error) {
      if (!mounted || _pending != pending) return;
      final followError = _isNearLatest;
      setState(() {
        _pending = null;
        _failure = error.failure;
      });
      if (followError) _showLatest();
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = AppLocalizations.of(context);
    final repository = ref.watch(heritageChatProvider);
    ref.listen(accountIdentityProvider, (old, next) {
      if (old != null && !next.isLoading && old.value?.id != next.value?.id) {
        _clear();
      }
    });
    final pending = _pending != null;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CompactHeader(
        title: messages.chatTitle,
        onBack: () => context.canPop() ? context.pop() : context.go('/'),
        navigationPath: repository == null ? null : '/chat',
      ),
      bottomNavigationBar: repository == null
          ? null
          : const HeritageBottomNavigation(activePath: '/chat'),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: _conversation,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        WorkspaceCard(
                          title: messages.chatTitle,
                          description: messages.chatIntro,
                          tinted: true,
                          children: [
                            if (repository == null)
                              Text(messages.chatUnavailable)
                            else if (_turns.isEmpty)
                              WorkspaceButton(
                                messages.chatTravelSuggestion,
                                onPressed: pending
                                    ? null
                                    : () => _send(
                                        repository,
                                        messages.chatTravelSuggestion,
                                      ),
                              )
                            else
                              WorkspaceButton(
                                messages.chatClear,
                                onPressed: _clear,
                              ),
                          ],
                        ),
                        if (repository != null) ...[
                          for (final turn in _turns) ...[
                            const SizedBox(height: 16),
                            _ChatExchange(
                              question: turn.question,
                              reply: turn.reply,
                            ),
                          ],
                          const SizedBox(height: 16),
                          if (pending) ...[
                            _QuestionBubble(question: _question.text),
                            const SizedBox(height: 8),
                            Semantics(
                              liveRegion: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const LinearProgressIndicator(),
                                  const SizedBox(height: 8),
                                  Text(messages.chatSearching),
                                  TextButton(
                                    onPressed: () {
                                      _pending?.complete();
                                      setState(() => _pending = null);
                                    },
                                    child: Text(localize(context, 'Cancel')),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_failure case final failure?) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(switch (failure) {
                                ChatFailure.signIn =>
                                  messages.chatSessionChanged,
                                ChatFailure.denied => messages.chatDenied,
                                ChatFailure.busy => messages.chatBusy,
                                ChatFailure.unavailable =>
                                  messages.chatUnavailable,
                              }),
                            ),
                            WorkspaceButton(
                              messages.chatRetry,
                              onPressed: () => _send(repository),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                if (repository != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: _composer(context, repository),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatExchange extends StatelessWidget {
  const _ChatExchange({required this.question, required this.reply});

  final String question;
  final ChatReply reply;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      spacing: 8,
      children: [
        _QuestionBubble(question: question),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * .88),
            child: _ReplyCard(reply: reply),
          ),
        ),
      ],
    ),
  );
}

class _QuestionBubble extends StatelessWidget {
  const _QuestionBubble({required this.question});

  final String question;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraints.maxWidth * .84),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.heritage.heritageSoft,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SelectableText(question),
          ),
        ),
      ),
    ),
  );
}

class _ReplyCard extends StatelessWidget {
  const _ReplyCard({required this.reply});

  final ChatReply reply;

  @override
  Widget build(BuildContext context) {
    final messages = AppLocalizations.of(context);
    final bangla = messages.localeName == 'bn';
    return WorkspaceCard(
      children: [
        Semantics(liveRegion: true, child: SelectableText(reply.answer)),
        if (reply.sources.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            messages.chatSources,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final source in reply.sources)
            _SourceCard(source: source, bangla: bangla),
        ],
        if (reply.followUp case final next?) ...[
          const SizedBox(height: 8),
          Text(next),
        ],
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source, required this.bangla});

  final ChatSource source;
  final bool bangla;

  @override
  Widget build(BuildContext context) {
    final messages = AppLocalizations.of(context);
    final title = bangla && source.titleBangla.isNotEmpty
        ? source.titleBangla
        : source.title;
    final suffix = bangla ? 'Bn' : 'En';
    final area = ['upazila', 'district', 'division']
        .map((level) => source.location[level + suffix] ?? '')
        .where((name) => name.isNotEmpty)
        .join(', ');
    final passage = translated(source.passage, messages);
    final englishSource =
        bangla &&
        passage == source.passage &&
        !RegExp(r'[\u0980-\u09ff]').hasMatch(passage);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton(
            onPressed: () => context.push(source.path),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            child: Text(title),
          ),
          Text(area),
          Text(messages.catalogRegistered),
          if (passage.isNotEmpty) ...[
            const SizedBox(height: 6),
            if (englishSource) Text(messages.chatSourceEnglish),
            SelectableText(passage),
          ],
        ],
      ),
    );
  }
}
