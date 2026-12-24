import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/currencies.dart';
import '../../core/l10n/l10n_extensions.dart';
import '../../core/l10n/localize_error.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/data_providers.dart';
import '../../providers/database_provider.dart';
import '../../repositories/group_repository.dart';
import '../../repositories/user_repository.dart';
import '../../shared/widgets/currency_picker_sheet.dart';
import '../../shared/widgets/group_emoji_picker.dart';
import '../../shared/widgets/user_avatar.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _memberController = TextEditingController();
  String _emoji = '🧾';
  String _currencyCode = 'PKR';
  bool _showDecimals = false;
  bool _decimalsUserChanged = false;
  bool _saving = false;
  bool _currencyInitialized = false;

  /// Whether the current user is included in the group.
  bool _includeMe = true;

  /// Existing users toggled on.
  final _selectedUserIds = <String>{};

  /// Names typed for brand-new people.
  final _newNames = <String>[];

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
    final analytics = ref.read(analyticsServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      analytics.trackGroupFormOpened(mode: 'create');
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _memberController.dispose();
    super.dispose();
  }

  int get _memberCount =>
      (_includeMe ? 1 : 0) + _selectedUserIds.length + _newNames.length;

  bool get _canSave =>
      _nameController.text.trim().isNotEmpty && _memberCount >= 1 && !_saving;

  void _addTypedMember() {
    final name = _memberController.text.trim();
    if (name.isEmpty) return;
    final normalized = name.toLowerCase();
    final me = ref.read(currentUserProvider).value;
    final allUsers = ref.read(usersStreamProvider).value ?? [];

    final existing = allUsers.where(
      (u) => u.name.trim().toLowerCase() == normalized,
    );
    if (existing.isNotEmpty) {
      final user = existing.first;
      setState(() {
        if (user.isCurrentUser || user.id == me?.id) {
          _includeMe = true;
        } else {
          _selectedUserIds.add(user.id);
        }
        _memberController.clear();
      });
      return;
    }

    if (_newNames.any((n) => n.trim().toLowerCase() == normalized)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.commonNameAlreadyInList(name))),
      );
      return;
    }

    setState(() {
      _newNames.add(name);
      _memberController.clear();
    });
  }

  Future<void> _save() async {
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;

    setState(() => _saving = true);
    final db = ref.read(databaseProvider);

    try {
      final groupName = _nameController.text.trim();
      final groupId = await createGroup(
        db,
        name: groupName,
        emoji: _emoji,
        currencyCode: _currencyCode,
        showDecimals: _showDecimals,
        existingUserIds: [if (_includeMe) me.id, ..._selectedUserIds],
        newMemberNames: _newNames,
      );
      await ref
          .read(analyticsServiceProvider)
          .trackGroupCreated(
            groupId: groupId,
            groupName: groupName,
            currencyCode: _currencyCode,
            memberCount: _memberCount,
            showDecimals: _showDecimals,
          );

      for (var i = 0; i < _newNames.length; i++) {
        await ref
            .read(analyticsServiceProvider)
            .trackPersonCreated(source: 'group_create');
      }

      if (mounted) Navigator.of(context).pop();
    } on UserNameTakenException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(localizeError(context, e))));
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = ref.watch(currentUserProvider).value;
    final allUsers = ref.watch(usersStreamProvider).value ?? [];
    final otherUsers = allUsers.where((u) => !u.isCurrentUser).toList()
      ..sort(
        (a, b) =>
            a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase()),
      );
    final defaultCurrency = ref.watch(currencyCodeProvider).value ?? 'PKR';
    if (!_currencyInitialized) {
      _currencyCode = defaultCurrency;
      _showDecimals = defaultDecimalsForCurrency(defaultCurrency);
      _currencyInitialized = true;
    }
    final totalSelectedCount =
        (_includeMe ? 1 : 0) + _selectedUserIds.length + _newNames.length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.groupsNewGroup)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _sectionLabel(context, l10n.groupsGroupName),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(hintText: l10n.groupsNameHint),
          ),
          const SizedBox(height: 24),
          _sectionLabel(context, l10n.groupsIcon),
          const SizedBox(height: 12),
          GroupEmojiPicker(
            selectedEmoji: _emoji,
            onChanged: (emoji) => setState(() => _emoji = emoji),
          ),
          const SizedBox(height: 24),
          _sectionLabel(context, l10n.groupsCurrency),
          const SizedBox(height: 8),
          CurrencyPickerField(
            currencyCode: _currencyCode,
            onChanged: (code) => setState(() {
              _currencyCode = code;
              if (!_decimalsUserChanged) {
                _showDecimals = defaultDecimalsForCurrency(code);
              }
            }),
          ),
          SwitchListTile.adaptive(
            value: _showDecimals,
            onChanged: (value) => setState(() {
              _showDecimals = value;
              _decimalsUserChanged = true;
            }),
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.groupsShowDecimals,
              style: const TextStyle(fontSize: 15),
            ),
            subtitle: Text(
              l10n.groupsShowDecimalsSubtitle,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel(context, l10n.groupsMembers),
              if (totalSelectedCount > 0)
                Text(
                  l10n.groupsSelectedCount(totalSelectedCount),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (me != null)
            _MemberTile(
              name: me.name,
              label: l10n.commonYouSuffix(me.name),
              colorIndex: me.colorIndex,
              onTap: () => setState(() => _includeMe = !_includeMe),
              trailing: Checkbox(
                value: _includeMe,
                onChanged: (checked) =>
                    setState(() => _includeMe = checked ?? false),
              ),
            ),
          // Existing people from other groups
          for (final user in otherUsers)
            _MemberTile(
              name: user.name,
              colorIndex: user.colorIndex,
              onTap: () => setState(() {
                if (_selectedUserIds.contains(user.id)) {
                  _selectedUserIds.remove(user.id);
                } else {
                  _selectedUserIds.add(user.id);
                }
              }),
              trailing: Checkbox(
                value: _selectedUserIds.contains(user.id),
                onChanged: (checked) => setState(() {
                  if (checked == true) {
                    _selectedUserIds.add(user.id);
                  } else {
                    _selectedUserIds.remove(user.id);
                  }
                }),
              ),
            ),
          // Newly typed people
          for (var i = 0; i < _newNames.length; i++)
            _MemberTile(
              name: _newNames[i],
              colorIndex: (otherUsers.length + 1 + i) % 8,
              onTap: () => setState(() => _newNames.removeAt(i)),
              trailing: Checkbox(
                value: true,
                onChanged: (_) => setState(() => _newNames.removeAt(i)),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _memberController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: l10n.groupsAddMemberHint,
                    prefixIcon: const Icon(Icons.person_add_alt_outlined),
                  ),
                  onSubmitted: (_) => _addTypedMember(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 54,
                height: 54,
                child: IconButton.filledTonal(
                  onPressed: _addTypedMember,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primarySoft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.add_rounded,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),
          FilledButton(
            onPressed: _canSave ? _save : null,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(l10n.groupsCreateGroup),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.name,
    required this.colorIndex,
    required this.trailing,
    this.label,
    this.onTap,
  });

  final String name;
  final String? label;
  final int colorIndex;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              UserAvatar(name: name, colorIndex: colorIndex, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label ?? name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
