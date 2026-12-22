import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  final _question = TextEditingController();
  final _turns = <({String question, ChatReply reply})>[];
  Completer<void>? _pending;
  ChatFailure? _failure;

  @override
  void dispose() {
    _pending?.complete();
    _question.dispose();
    super.dispose();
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
    try {
      final reply = await repository.ask(
        question: question,
        locale: locale,
        previous: previous,
        canceled: pending.future,
      );
      if (!mounted || _pending != pending) return;
      setState(() {
        if (_turns.length == 8) _turns.removeAt(0);
        _turns.add((question: question, reply: reply));
        _question.clear();
        _pending = null;
      });
    } on ChatException catch (error) {
      if (!mounted || _pending != pending) return;
      setState(() {
        _pending = null;
        _failure = error.failure;
      });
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      WorkspaceButton(messages.chatClear, onPressed: _clear),
                  ],
                ),
                if (repository != null) ...[
                  for (final turn in _turns) ...[
                    const SizedBox(height: 16),
                    Text(
                      turn.question,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    _ReplyCard(reply: turn.reply),
                  ],
                  const SizedBox(height: 16),
                  if (pending)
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
                  if (_failure case final failure?) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(switch (failure) {
                        ChatFailure.signIn => messages.chatSessionChanged,
                        ChatFailure.denied => messages.chatDenied,
                        ChatFailure.busy => messages.chatBusy,
                        ChatFailure.unavailable => messages.chatUnavailable,
                      }),
                    ),
                    WorkspaceButton(
                      messages.chatRetry,
                      onPressed: () => _send(repository),
                    ),
                  ],
                  TextField(
                    controller: _question,
                    enabled: !pending,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: InputDecoration(
                      labelText: messages.chatQuestion,
                    ),
                  ),
                  WorkspaceButton(
                    messages.chatSend,
                    primary: true,
                    onPressed: pending ? null : () => _send(repository),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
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
        TextButton(
          onPressed: () async {
            final text = [
              reply.answer,
              for (final source in reply.sources) ...[
                if (bangla && source.titleBangla.isNotEmpty)
                  source.titleBangla
                else
                  source.title,
                translated(source.passage, messages),
                source.path,
              ],
              ?reply.followUp,
            ].where((line) => line.isNotEmpty).join('\n');
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(messages.chatCopied)));
            }
          },
          child: Text(messages.chatCopy),
        ),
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
