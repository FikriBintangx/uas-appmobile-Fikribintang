import 'package:login_firebase/widgets/glass_controls.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../models/chat.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_widgets.dart';

typedef ChatSearchLoader = Future<MessagePage> Function(
  int chatId, {
  required String search,
  int? beforeId,
});

class ChatSearch extends StatefulWidget {
  final int chatId;
  final ChatSearchLoader? loader;
  const ChatSearch(this.chatId, {super.key, this.loader});
  @override
  State<ChatSearch> createState() => _ChatSearchState();
}

class _ChatSearchState extends State<ChatSearch> {
  static const debounceDuration = Duration(milliseconds: 260);
  final input = TextEditingController();
  final results = <ChatMessage>[];
  Timer? _debounce;
  int _generation = 0;
  String query = '';
  bool busy = false, more = false, failed = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _generation++;
    input.dispose();
    super.dispose();
  }

  void _changed(String value) {
    final next = value.trim();
    if (next == query) {
      setState(() {}); // Keep the clear button in sync with whitespace edits.
      return;
    }
    _debounce?.cancel();
    _debounce = null;
    final generation = ++_generation;
    setState(() {
      query = next;
      results.clear();
      more = false;
      failed = false;
      busy = next.isNotEmpty;
    });
    if (next.isEmpty) return;
    _debounce = Timer(debounceDuration, () {
      _debounce = null;
      _fetch(next, generation);
    });
  }

  void _submit() {
    final next = input.text.trim();
    if (next != query) _changed(input.text);
    if (next.isEmpty) return;
    if (_debounce == null && busy) return;
    _debounce?.cancel();
    _debounce = null;
    final generation = ++_generation;
    setState(() {
      query = next;
      results.clear();
      more = false;
      failed = false;
      busy = true;
    });
    _fetch(next, generation);
  }

  void _clear() {
    input.clear();
    _changed('');
  }

  void _older() {
    if (busy || !more || results.isEmpty) return;
    final before = results.last.id;
    if (before == null) return;
    setState(() {
      busy = true;
      failed = false;
    });
    _fetch(query, _generation, beforeId: before);
  }

  Future<void> _fetch(String term, int generation, {int? beforeId}) async {
    try {
      final page = await (widget.loader ?? _defaultLoader)(
        widget.chatId,
        search: term,
        beforeId: beforeId,
      );
      // A slow response from an earlier keystroke or pagination request may
      // finish after the user changes or clears the search. Never show it.
      if (!mounted || generation != _generation || term != query) return;
      final ids = results.map((message) => message.id).toSet();
      final newer = page.messages.reversed
          .where((message) => message.id == null || ids.add(message.id))
          .toList();
      setState(() {
        results.addAll(newer);
        more = page.hasMore && newer.isNotEmpty && results.last.id != null;
        failed = false;
        busy = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation || term != query) return;
      setState(() {
        failed = true;
        busy = false;
      });
    }
  }

  static Future<MessagePage> _defaultLoader(
    int chatId, {
    required String search,
    int? beforeId,
  }) => ApiService.getMessages(chatId, search: search, beforeId: beforeId);

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    return Scaffold(
      appBar: AppBar(
        title: GlassFieldSurface(
          child: TextField(
            controller: input,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _changed,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Cari pesan atau nama file',
              suffixIcon: input.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: _clear,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Cari sekarang',
            onPressed: query.isEmpty ? null : _submit,
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: Column(
        children: [
          if (busy) LinearProgressIndicator(color: c.accent, minHeight: 2),
          if (query.isNotEmpty && results.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 11, 16, 5),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${results.length} hasil${more ? ' dimuat' : ''}',
                  style: TextStyle(color: c.muted, fontSize: 12),
                ),
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: failed
                          ? TextButton(
                              onPressed: _submit,
                              child: const Text('Gagal mencari. Coba lagi'),
                            )
                          : Text(
                              busy
                                  ? 'Mencari…'
                                  : query.isEmpty
                                  ? 'Ketik untuk mencari pesan'
                                  : 'Pesan tidak ditemukan',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: c.muted),
                            ),
                    ),
                  )
                : ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: results.length + 1,
                    itemBuilder: (_, i) {
                      if (i == results.length) {
                        return Center(
                          child: failed
                              ? TextButton(
                                  onPressed: _older,
                                  child: const Text('Gagal mencari. Coba lagi'),
                                )
                              : more && !busy
                              ? TextButton(
                                  onPressed: _older,
                                  child: const Text('Hasil sebelumnya'),
                                )
                              : const SizedBox(height: 12),
                        );
                      }
                      final m = results[i];
                      return Column(
                        key: ValueKey(m.id),
                        children: [
                          DateChip(date: m.createdAt),
                          MessageBubble(message: m),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
