import 'package:login_firebase/widgets/glass_controls.dart';
import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../models/chat.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_widgets.dart';

class GroupSettingsResult {
  final GroupDetails? details;
  final bool disbanded;
  const GroupSettingsResult({this.details, this.disbanded = false});
}

class GroupSettingsScreen extends StatefulWidget {
  final int chatId;
  final Future<GroupDetails> Function(int)? loader;
  const GroupSettingsScreen({super.key, required this.chatId, this.loader});
  @override
  State<GroupSettingsScreen> createState() => _GroupSettingsScreenState();
}

class _GroupSettingsScreenState extends State<GroupSettingsScreen> {
  GroupDetails? _group;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _notice(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error is ApiException ? error.message : 'Gagal memproses. Coba lagi.',
        ),
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final group = await (widget.loader ?? ApiService.getGroupDetails)(
        widget.chatId,
      );
      if (mounted) setState(() => _group = group);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is ApiException ? e.message : 'Gagal memuat anggota',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _update(Future<GroupDetails> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final next = await change();
      if (mounted) setState(() => _group = next);
    } catch (e) {
      _notice(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename() async {
    final ctrl = TextEditingController(text: _group!.title);
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah nama grup'),
        content: AppGlassTextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Nama grup'),
        ),
        actions: [
          AppGlassAction.text(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          AppGlassAction.filled(
            onPressed: () {
              final value = ctrl.text.trim();
              if (value.isNotEmpty) Navigator.pop(ctx, value);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (!mounted || next == null || next == _group!.title) return;
    await _update(() => ApiService.renameGroup(widget.chatId, next));
  }

  Future<bool> _confirm(String title, String detail, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(detail),
          actions: [
            AppGlassAction.text(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            AppGlassAction.filled(
              style: FilledButton.styleFrom(
                backgroundColor: context.dc.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _action(GroupMember member, String action) async {
    if (_busy) return;
    if (action == 'kick') {
      if (await _confirm(
            'Keluarkan anggota?',
            '${member.name} tidak akan bisa membuka grup ini lagi.',
            'Keluarkan',
          ) &&
          mounted) {
        await _update(
          () => ApiService.kickGroupMember(widget.chatId, member.id),
        );
      }
    } else {
      final admin = action == 'admin';
      if (await _confirm(
            admin ? 'Jadikan admin?' : 'Cabut admin?',
            admin
                ? '${member.name} akan bisa mengubah nama grup dan mengeluarkan anggota biasa.'
                : '${member.name} kembali menjadi anggota biasa.',
            admin ? 'Jadikan admin' : 'Cabut admin',
          ) &&
          mounted) {
        await _update(
          () => ApiService.setGroupAdmin(widget.chatId, member.id, admin),
        );
      }
    }
  }

  Future<void> _disband() async {
    if (_busy ||
        !await _confirm(
          'Bubarkan grup?',
          'Grup akan hilang dari daftar percakapan seluruh anggota. Riwayat diarsipkan dan tidak dapat dibuka dari aplikasi.',
          'Bubarkan grup',
        ) ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ApiService.disbandGroup(widget.chatId);
      if (mounted) {
        Navigator.pop(context, const GroupSettingsResult(disbanded: true));
      }
    } catch (e) {
      _notice(e);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final group = _group;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Info grup'),
        leading: BackButton(
          onPressed: () =>
              Navigator.pop(context, GroupSettingsResult(details: group)),
        ),
      ),
      body: group == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : AppGlassAction.text(
                      onPressed: _load,
                      child: Text('$_error · Coba lagi'),
                    ),
            )
          : Column(
              children: [
                if (_busy) const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: ListView(
                    children: [
                      const SizedBox(height: 24),
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: c.accentSoft,
                        child: Icon(
                          Icons.group_rounded,
                          size: 40,
                          color: c.accent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          group.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: c.ink,
                          ),
                        ),
                      ),
                      Text(
                        '${group.members.length} anggota',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.muted, fontSize: 13),
                      ),
                      if (group.canRename)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 7),
                          child: AppGlassAction.outlinedIcon(
                            onPressed: _busy ? null : _rename,
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Ubah nama grup'),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 5),
                        child: Text(
                          'ANGGOTA',
                          style: TextStyle(
                            color: c.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: .7,
                          ),
                        ),
                      ),
                      for (final member in group.members)
                        ListTile(
                          leading: ChatAvatar(
                            name: member.name,
                            photoUrl: member.photoUrl,
                          ),
                          title: Text(
                            member.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            member.role == 'owner'
                                ? 'Pembuat grup'
                                : member.role == 'admin'
                                ? 'Admin'
                                : 'Anggota',
                            style: TextStyle(
                              color: member.role == 'member'
                                  ? c.muted
                                  : c.accent,
                              fontSize: 12,
                            ),
                          ),
                          trailing: member.canKick || member.canSetAdmin
                              ? PopupMenuButton<String>(
                                  enabled: !_busy,
                                  tooltip: 'Kelola ${member.name}',
                                  onSelected: (action) =>
                                      _action(member, action),
                                  itemBuilder: (_) => [
                                    if (member.canSetAdmin)
                                      PopupMenuItem(
                                        value: member.role == 'admin'
                                            ? 'demote'
                                            : 'admin',
                                        child: Text(
                                          member.role == 'admin'
                                              ? 'Cabut admin'
                                              : 'Jadikan admin',
                                        ),
                                      ),
                                    if (member.canKick)
                                      PopupMenuItem(
                                        value: 'kick',
                                        child: Text(
                                          'Keluarkan anggota',
                                          style: TextStyle(color: c.danger),
                                        ),
                                      ),
                                  ],
                                )
                              : null,
                        ),
                      if (group.canDisband)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                          child: AppGlassAction.outlinedIcon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: c.danger,
                              side: BorderSide(
                                color: c.danger.withValues(alpha: .6),
                              ),
                            ),
                            onPressed: _busy ? null : _disband,
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Bubarkan grup'),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
