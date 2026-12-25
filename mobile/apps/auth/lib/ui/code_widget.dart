import 'dart:async';
import 'dart:io';

import 'package:ente_auth/core/configuration.dart';
import 'package:ente_auth/events/multi_select_action_requested_event.dart';
import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/onboarding/view/setup_enter_secret_key_page.dart';
import 'package:ente_auth/services/local_backup_service.dart';
import 'package:ente_auth/services/preference_service.dart';
import 'package:ente_auth/store/code_display_store.dart';
import 'package:ente_auth/store/code_store.dart';
import 'package:ente_auth/ui/code_timer_progress.dart';
import 'package:ente_auth/ui/code_widget_layout_utils.dart';
import 'package:ente_auth/ui/components/auth_qr_dialog.dart';
import 'package:ente_auth/ui/components/note_dialog.dart';
import 'package:ente_auth/ui/home/shortcuts.dart';
import 'package:ente_auth/ui/share/code_share.dart';
import 'package:ente_auth/ui/utils/icon_utils.dart';
import 'package:ente_auth/utils/dialog_util.dart';
import 'package:ente_auth/utils/toast_util.dart';
import 'package:ente_auth/utils/totp_util.dart';
import 'package:ente_auth/yolo/code_clock.dart';
import 'package:ente_auth/yolo/hidden_codes.dart';
import 'package:ente_auth/yolo/ui/pressable.dart';
import 'package:ente_auth/yolo/yolo_device.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_events/event_bus.dart';
import 'package:ente_lock_screen/local_authentication_service.dart';
import 'package:ente_pure_utils/ente_pure_utils.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:logging/logging.dart';
import 'package:move_to_background/move_to_background.dart';

class CodeWidget extends StatefulWidget {
  final Code code;
  final bool isCompactMode;
  final CodeSortKey? sortKey;
  final bool isReordering;
  final bool enableDesktopContextActions;
  final List<Code> Function()? selectedCodesBuilder;
  final FocusNode? focusNode;

  const CodeWidget(
    this.code, {
    super.key,
    required this.isCompactMode,
    this.sortKey,
    this.isReordering = false,
    this.enableDesktopContextActions = false,
    this.selectedCodesBuilder,
    this.focusNode,
  });

  @override
  State<CodeWidget> createState() => _CodeWidgetState();
}

class _CodeWidgetState extends State<CodeWidget> {
  final ValueNotifier<String> _currentCode = ValueNotifier<String>("");
  final ValueNotifier<String> _nextCode = ValueNotifier<String>("");
  final ValueNotifier<bool> _isExpiring = ValueNotifier<bool>(false);
  final Logger logger = Logger("_CodeWidgetState");
  final _clock = CodeClock.instance;
  final _yolo = YoloSettings.instance;
  final bool hasConfiguredAccount = Configuration.instance
      .hasConfiguredAccount();
  bool _hideCode = false;
  bool isMaskingEnabled = false;
  int _codeTimeStep = -1;
  bool ignorePin = false;

  bool get _hasTimer => widget.code.type.isTOTPCompatible;

  bool get _isTile => !widget.isReordering && _yolo.layout == CodeLayout.tiles;

  @override
  void initState() {
    super.initState();
    isMaskingEnabled = PreferenceService.instance.shouldHideCodes();
    _hideCode = isMaskingEnabled;
    if (_hasTimer && widget.code.period > 0) _clock.addListener(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshCode();
  }

  @override
  void dispose() {
    _clock.removeListener(_onTick);
    _currentCode.dispose();
    _nextCode.dispose();
    _isExpiring.dispose();
    super.dispose();
  }

  void _onTick() {
    final now = _clock.now;
    _isExpiring.value =
        CodeClock.remainingAt(now, widget.code.period) <=
        CodeTimerPainter.urgentMs;
    // A code changes once per period, so it is worked out only then.
    if (CodeClock.stepAt(now, widget.code.period) != _codeTimeStep) {
      _refreshCode();
    }
  }

  void _refreshCode() {
    if (_hasTimer && widget.code.period > 0) {
      final now = _clock.now;
      _codeTimeStep = CodeClock.stepAt(now, widget.code.period);
      _isExpiring.value =
          CodeClock.remainingAt(now, widget.code.period) <=
          CodeTimerPainter.urgentMs;
      _nextCode.value = _getNextTotp();
    }
    _currentCode.value = _getCurrentOTP();
  }

  @override
  Widget build(BuildContext context) {
    ignorePin = widget.sortKey != null && widget.sortKey == CodeSortKey.manual;
    if (isMaskingEnabled != PreferenceService.instance.shouldHideCodes()) {
      isMaskingEnabled = PreferenceService.instance.shouldHideCodes();
      _hideCode = isMaskingEnabled;
    }
    final l10n = context.strings;
    final Widget card = ValueListenableBuilder<Set<String>>(
      valueListenable: CodeDisplayStore.instance.selectedCodeIds,
      builder: (context, selectedIds, _) {
        final content = _buildCard(
          l10n,
          isSelected: selectedIds.contains(widget.code.selectionKey),
        );
        if (!PlatformDetector.isDesktop()) return content;
        return ContextMenuRegion(
          contextMenu: ContextMenu(
            entries: _buildContextMenuEntries(context, l10n, selectedIds),
            padding: const EdgeInsets.all(8.0),
          ),
          child: content,
        );
      },
    );

    Widget content = Padding(
      padding: _isTile
          ? const EdgeInsets.all(4)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: card,
    );
    if (!kIsWeb && Platform.isIOS) {
      final scale = capCodeWidgetTextScaleForIOS(
        MediaQuery.textScalerOf(context).scale(1.0),
      );
      content = MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: content,
      );
    }

    return Semantics(
      container: true,
      identifier: 'auth_code_item',
      label: [
        widget.code.issuer,
        widget.code.account,
      ].where((value) => value.isNotEmpty).join(', '),
      child: content,
    );
  }

  Color _cardColor(ColorScheme scheme, bool isSelected) {
    if (isSelected) {
      // The paint is bright in both themes, white text would vanish on it.
      return scheme.brightness == Brightness.dark && !YoloStyle.instance.material
          ? scheme.surfaceContainerHighest
          : scheme.primaryContainer;
    }
    final brand = _yolo.brandCards
        ? IconUtils.instance.brandColor(_iconName)
        : null;
    if (brand == null) return scheme.surfaceContainer;
    return Color.alphaBlend(
      brand.withValues(alpha: 0.13),
      scheme.surfaceContainer,
    );
  }

  Widget _buildCard(StringsLocalizations l10n, {required bool isSelected}) {
    final scheme = Theme.of(context).colorScheme;
    final radius = YoloStyle.radius(widget.isCompactMode ? 24 : 30);
    final fills = _hasTimer && _yolo.timerStyle == TimerStyle.fill;
    return Actions(
      actions: {
        CopyIntent: CallbackAction<CopyIntent>(
          onInvoke: (intent) => _copyCurrentOTPToClipboard(),
        ),
        CopyNextIntent: CallbackAction<CopyNextIntent>(
          onInvoke: (intent) {
            if (!_hasTimer) {
              showToast(context, context.strings.notSupportedForHOTP);
              return null;
            }
            _copyNextToClipboard();
            return null;
          },
        ),
      },
      child: Pressable(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: _cardColor(scheme, isSelected)),
          duration: const Duration(milliseconds: 180),
          builder: (context, color, child) => Material(
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: YoloStyle.line(scheme.brightness),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
          child: Stack(
            children: [
              if (fills)
                Positioned.fill(
                  child: CodeTimerProgress(
                    period: widget.code.period,
                    style: TimerStyle.fill,
                  ),
                ),
              InkWell(
                focusNode: widget.focusNode,
                onTap: _onTap,
                onDoubleTap: isMaskingEnabled
                    ? () => setState(() => _hideCode = !_hideCode)
                    : null,
                onLongPress: widget.isReordering
                    ? null
                    : () => CodeDisplayStore.instance.toggleSelection(
                        widget.code.selectionKey,
                      ),
                child: _isTile
                    ? _tileContents(isSelected)
                    : widget.isCompactMode
                    ? _compactContents(l10n, isSelected)
                    : _cardContents(l10n, isSelected),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onTap() {
    final store = CodeDisplayStore.instance;
    if (store.isSelectionModeActive.value) {
      store.toggleSelection(widget.code.selectionKey);
    } else {
      _copyCurrentOTPToClipboard();
    }
  }

  Widget _cardContents(StringsLocalizations l10n, bool isSelected) {
    final hasBar = _hasTimer && _yolo.timerStyle == TimerStyle.bar;
    final vertical = 7 + YoloStyle.rowPadding * 0.7;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, vertical, 16, vertical),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _iconTile(52, isSelected),
              const SizedBox(width: 14),
              Expanded(child: _names()),
              if (_hasTimer && _yolo.timerStyle == TimerStyle.ring) ...[
                const SizedBox(width: 12),
                CodeTimerProgress(period: widget.code.period, size: 46),
              ],
            ],
          ),
          SizedBox(height: vertical - 2),
          _digitsRow(l10n, 38),
          if (hasBar) ...[
            const SizedBox(height: 10),
            CodeTimerProgress(
              period: widget.code.period,
              style: TimerStyle.bar,
              size: 8,
            ),
          ],
        ],
      ),
    );
  }

  Widget _compactContents(StringsLocalizations l10n, bool isSelected) {
    final hasBar = _hasTimer && _yolo.timerStyle == TimerStyle.bar;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        YoloStyle.rowPadding - 1,
        14,
        YoloStyle.rowPadding - 1,
      ),
      child: Row(
        children: [
          _iconTile(46, isSelected),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _names(oneLine: true),
                _digitsRow(l10n, 26),
                if (hasBar) ...[
                  const SizedBox(height: 4),
                  CodeTimerProgress(
                    period: widget.code.period,
                    style: TimerStyle.bar,
                    size: 5,
                  ),
                ],
              ],
            ),
          ),
          if (_hasTimer && _yolo.timerStyle == TimerStyle.ring) ...[
            const SizedBox(width: 12),
            CodeTimerProgress(period: widget.code.period, size: 38),
          ],
        ],
      ),
    );
  }

  Widget _tileContents(bool isSelected) {
    final hasBar = _hasTimer && _yolo.timerStyle == TimerStyle.bar;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _iconTile(48, isSelected),
              if (!_hasTimer)
                _nextHotpButton()
              else if (_yolo.timerStyle == TimerStyle.ring)
                CodeTimerProgress(period: widget.code.period, size: 42),
            ],
          ),
          const SizedBox(height: 12),
          _names(),
          const SizedBox(height: 6),
          _digits(32),
          if (hasBar) ...[
            const SizedBox(height: 8),
            CodeTimerProgress(
              period: widget.code.period,
              style: TimerStyle.bar,
              size: 6,
            ),
          ],
        ],
      ),
    );
  }

  Widget _iconTile(double size, bool isSelected) {
    final scheme = Theme.of(context).colorScheme;
    final name = _iconName;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: YoloStyle.radius(size * 0.36),
      ),
      child: isSelected
          ? Icon(
              Icons.check_rounded,
              color: scheme.onPrimary,
              size: size * 0.55,
            )
          : name.isEmpty
          ? Icon(Icons.key_rounded, color: scheme.primary, size: size * 0.5)
          : IconUtils.instance.getIcon(context, name, width: size * 0.54),
    );
  }

  Widget _names({bool oneLine = false}) {
    final scheme = Theme.of(context).colorScheme;
    final issuer = safeDecode(widget.code.issuer).trim();
    final account = safeDecode(widget.code.account).trim();
    final title = issuer.isEmpty ? account : issuer;
    final subtitle = issuer.isEmpty ? '' : account;
    final subtitleStyle = TextStyles.mini.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final titleRow = Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: TextStyles.large.copyWith(
              color: scheme.onSurface,
              fontSize: oneLine ? 15 : 18,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!ignorePin && widget.code.isPinned)
          _badge(Icons.push_pin_rounded, scheme.primary),
        if (HiddenCodes.instance.isHidden(widget.code))
          _badge(Icons.visibility_off_rounded, scheme.primary),
        if (hasConfiguredAccount && widget.code.hasSynced != true)
          _badge(Icons.cloud_off_rounded, scheme.tertiary),
        if (oneLine && subtitle.isNotEmpty) ...[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              subtitle,
              style: subtitleStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
    if (oneLine || subtitle.isEmpty) return titleRow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleRow,
        const SizedBox(height: 1),
        Text(
          subtitle,
          style: subtitleStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _badge(IconData icon, Color color) => Padding(
    padding: const EdgeInsets.only(left: 5),
    child: Icon(icon, size: 16, color: color),
  );

  Widget _digitsRow(StringsLocalizations l10n, double size) {
    final showsNext = !_hasTimer || _yolo.showNextCode;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(child: _digits(size)),
          if (showsNext) ...[
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: _hasTimer
                  ? FittedBox(fit: BoxFit.scaleDown, child: _nextCodePill(l10n))
                  : _nextHotp(l10n),
            ),
          ],
        ],
      ),
    );
  }

  Widget _digits(double size) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge([_currentCode, _isExpiring]),
      builder: (context, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.35),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            _getFormattedCode(_currentCode.value),
            key: ValueKey(_currentCode.value),
            maxLines: 1,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: size * _yolo.digitScale,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: _hasTimer && _isExpiring.value
                  ? scheme.error
                  : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nextCodePill(StringsLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      ignoring: CodeDisplayStore.instance.isSelectionModeActive.value,
      child: Semantics(
        button: true,
        label: l10n.nextTotpTitle,
        child: Material(
          color: scheme.onSurface.withValues(alpha: 0.07),
          borderRadius: YoloStyle.radius(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _copyNextToClipboard,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.east_rounded,
                    size: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  ValueListenableBuilder<String>(
                    valueListenable: _nextCode,
                    builder: (context, value, _) => Text(
                      _getFormattedCode(value),
                      maxLines: 1,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: widget.isCompactMode ? 13 : 16,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nextHotp(StringsLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            l10n.nextTotpTitle,
            style: TextStyles.mini.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        _nextHotpButton(),
      ],
    );
  }

  Widget _nextHotpButton() => IgnorePointer(
    ignoring: CodeDisplayStore.instance.isSelectionModeActive.value,
    child: InkWell(
      onTap: _onNextHotpTapped,
      customBorder: const CircleBorder(),
      child: Icon(
        Icons.forward_outlined,
        size: 32,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );

  String get _iconName => safeDecode(
    widget.code.display.isCustomIcon
        ? widget.code.display.iconID
        : widget.code.issuer,
  ).trim();

  List<ContextMenuEntry> _buildContextMenuEntries(
    BuildContext context,
    StringsLocalizations l10n,
    Set<String> selectedIds,
  ) {
    if (!widget.enableDesktopContextActions) {
      return _buildSingleSelectionMenu(l10n);
    }

    final multiEntries = _buildMultiSelectionContextMenu(l10n, selectedIds);
    if (multiEntries != null) {
      return multiEntries;
    }

    return _buildSingleSelectionMenu(l10n);
  }

  List<ContextMenuEntry> _buildSingleSelectionMenu(StringsLocalizations l10n) {
    final entries = <ContextMenuEntry>[];

    _addNonTrashedMenuItems(entries, l10n);
    _addEditOrRestoreMenuItem(entries, l10n);
    entries.add(const MenuDivider());
    _addDeleteOrTrashMenuItem(entries, l10n);

    return entries;
  }

  void _addNonTrashedMenuItems(
    List<ContextMenuEntry> entries,
    StringsLocalizations l10n,
  ) {
    if (widget.code.isTrashed) return;

    if (widget.code.type.canShareCodes) {
      entries.add(
        MenuItem(
          label: l10n.share,
          icon: Icons.adaptive.share_outlined,
          onSelected: () => _onSharePressed(null),
        ),
      );
    }

    entries.add(
      MenuItem(
        label: l10n.qr,
        icon: Icons.qr_code_2_outlined,
        onSelected: () => _onShowQrPressed(null),
      ),
    );

    entries.add(
      MenuItem(
        label: l10n.addTag,
        icon: Icons.local_offer_outlined,
        onSelected: () {
          CodeDisplayStore.instance.selectedCodeIds.value = {
            widget.code.selectionKey,
          };
          _triggerMultiAction(MultiSelectAction.addTag);
        },
      ),
    );

    if (widget.code.note.isNotEmpty) {
      entries.add(
        MenuItem(
          label: l10n.notes,
          icon: Icons.notes_outlined,
          onSelected: () => _onShowNotesPressed(null),
        ),
      );
    }

    if (!ignorePin) {
      entries.add(
        MenuItem(
          label: widget.code.isPinned ? l10n.unpinText : l10n.pinText,
          icon: widget.code.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
          onSelected: () => _onPinPressed(null),
        ),
      );
    }
  }

  void _addEditOrRestoreMenuItem(
    List<ContextMenuEntry> entries,
    StringsLocalizations l10n,
  ) {
    if (!widget.code.isTrashed) {
      entries.add(
        MenuItem(
          label: l10n.edit,
          icon: Icons.edit,
          onSelected: () => _onEditPressed(null),
        ),
      );
    } else {
      entries.add(
        MenuItem(
          label: l10n.restore,
          icon: Icons.restore_outlined,
          onSelected: () => _onRestoreClicked(null),
        ),
      );
    }
  }

  void _addDeleteOrTrashMenuItem(
    List<ContextMenuEntry> entries,
    StringsLocalizations l10n,
  ) {
    entries.add(
      MenuItem(
        label: widget.code.isTrashed ? l10n.delete : l10n.trash,
        value: l10n.delete,
        icon: widget.code.isTrashed ? Icons.delete_forever : Icons.delete,
        onSelected: () => widget.code.isTrashed
            ? _onDeletePressed(null)
            : _onTrashPressed(null),
      ),
    );
  }

  List<ContextMenuEntry>? _buildMultiSelectionContextMenu(
    StringsLocalizations l10n,
    Set<String> selectedIds,
  ) {
    if (selectedIds.length <= 1 ||
        !selectedIds.contains(widget.code.selectionKey)) {
      return null;
    }

    final selectedCodes = widget.selectedCodesBuilder?.call() ?? const <Code>[];
    if (selectedCodes.isEmpty) {
      return null;
    }

    final entries = <ContextMenuEntry>[];
    final bool allTrashed = selectedCodes.every((code) => code.isTrashed);

    if (allTrashed) {
      _addTrashedMultiSelectMenuItems(entries, l10n);
      return entries.isEmpty ? null : entries;
    }

    _addPinMenuItems(entries, l10n, selectedCodes);
    _addTagAndTrashMenuItems(entries, l10n);

    return entries.isEmpty ? null : entries;
  }

  void _addTrashedMultiSelectMenuItems(
    List<ContextMenuEntry> entries,
    StringsLocalizations l10n,
  ) {
    entries.add(
      MenuItem(
        label: l10n.restore,
        icon: Icons.restore_outlined,
        onSelected: () => _triggerMultiAction(MultiSelectAction.restore),
      ),
    );
    entries.add(
      MenuItem(
        label: l10n.delete,
        icon: Icons.delete_forever,
        onSelected: () => _triggerMultiAction(MultiSelectAction.deleteForever),
      ),
    );
  }

  void _addPinMenuItems(
    List<ContextMenuEntry> entries,
    StringsLocalizations l10n,
    List<Code> selectedCodes,
  ) {
    final bool allPinned = selectedCodes.every((code) => code.isPinned);
    final bool anyPinned = selectedCodes.any((code) => code.isPinned);
    final bool isMixedPinned = anyPinned && !allPinned;

    if (isMixedPinned) {
      entries.add(
        MenuItem(
          label: l10n.pinText,
          icon: Icons.push_pin_outlined,
          onSelected: () => _triggerMultiAction(MultiSelectAction.pinToggle),
        ),
      );
      entries.add(
        MenuItem(
          label: l10n.unpinText,
          icon: Icons.push_pin,
          onSelected: () => _triggerMultiAction(MultiSelectAction.unpin),
        ),
      );
    } else {
      entries.add(
        MenuItem(
          label: allPinned ? l10n.unpinText : l10n.pinText,
          icon: allPinned ? Icons.push_pin : Icons.push_pin_outlined,
          onSelected: () => _triggerMultiAction(MultiSelectAction.pinToggle),
        ),
      );
    }
  }

  void _addTagAndTrashMenuItems(
    List<ContextMenuEntry> entries,
    StringsLocalizations l10n,
  ) {
    entries.add(
      MenuItem(
        label: l10n.addTag,
        icon: Icons.local_offer_outlined,
        onSelected: () => _triggerMultiAction(MultiSelectAction.addTag),
      ),
    );

    entries.add(
      MenuItem(
        label: l10n.trash,
        icon: Icons.delete_outline,
        onSelected: () => _triggerMultiAction(MultiSelectAction.trash),
      ),
    );
  }

  void _triggerMultiAction(MultiSelectAction action) {
    Bus.instance.fire(MultiSelectActionRequestedEvent(action));
  }

  /// Too little time to switch apps and paste the current code.
  static const _smartCopyMs = 3000;

  void _copyCurrentOTPToClipboard() {
    final expiresNow =
        _hasTimer &&
        _yolo.smartCopy &&
        CodeClock.remainingAt(_clock.now, widget.code.period) <= _smartCopyMs;
    if (expiresNow) {
      _copyToClipboard(
        _getNextTotp(),
        confirmationMessage: yolo(
          context,
          'Код истекает — скопирован следующий',
          'Code is expiring — copied the next one',
        ),
      );
    } else {
      _copyToClipboard(
        _getCurrentOTP(),
        confirmationMessage: context.strings.copiedToClipboard,
      );
    }
    _updateCodeMetadata().ignore();
  }

  void _copyNextToClipboard() {
    _copyToClipboard(
      _getNextTotp(),
      confirmationMessage: context.strings.copiedNextToClipboard,
    );
    _updateCodeMetadata().ignore();
  }

  void _onNextHotpTapped() {
    if (widget.code.type == Type.hotp) {
      CodeStore.instance
          .addCode(
            widget.code.copyWith(counter: widget.code.counter + 1),
            shouldSync: true,
          )
          .ignore();
    }
  }

  Future<void> _updateCodeMetadata() async {
    if (widget.sortKey == null) return;
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        if (widget.sortKey == CodeSortKey.mostFrequentlyUsed ||
            widget.sortKey == CodeSortKey.recentlyUsed) {
          final display = widget.code.display;
          final Code code = widget.code.copyWith(
            display: display.copyWith(
              tapCount: display.tapCount + 1,
              lastUsedAt: DateTime.now().microsecondsSinceEpoch,
            ),
          );
          unawaited(CodeStore.instance.addCode(code));
        }
      }
    });
  }

  void _copyToClipboard(
    String content, {
    required String confirmationMessage,
  }) async {
    final shouldMinimizeOnCopy = PreferenceService.instance
        .shouldMinimizeOnCopy();

    HapticFeedback.lightImpact().ignore();
    await YoloDevice.instance.copyCode(content);
    if (!mounted) return;
    showToast(context, confirmationMessage);
    if (Platform.isAndroid && shouldMinimizeOnCopy) {
      // ignore: unawaited_futures
      MoveToBackground.moveTaskToBack();
    }
  }

  Future<void> _onShowNotesPressed([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    await showNotesDialog(context, widget.code.note);
  }

  Future<void> _onEditPressed([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    bool isAuthSuccessful = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.editCodeAuthMessage,
        );
    if (!isAuthSuccessful) {
      return;
    }
    if (!mounted) return;
    final Code? code = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) {
          return SetupEnterSecretKeyPage(code: widget.code);
        },
      ),
    );
    if (code != null) {
      await CodeStore.instance.addCode(code);
    }
  }

  Future<void> _onShowQrPressed([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    bool isAuthSuccessful = await LocalAuthenticationService.instance
        .requestLocalAuthentication(context, context.strings.showQRAuthMessage);
    if (!isAuthSuccessful) {
      return;
    }
    final qrData = widget.code.rawData
        .replaceAll('algorithm=Algorithm.', 'algorithm=')
        .replaceAll('algorithm=sha1', 'algorithm=SHA1')
        .replaceAll('algorithm=sha256', 'algorithm=SHA256')
        .replaceAll('algorithm=sha512', 'algorithm=SHA512');

    if (!mounted) return;
    await showBottomSheetComponent<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return AuthQrDialog(
          data: qrData,
          title: widget.code.issuer,
          subtitle: widget.code.account,
          shareFileName: 'yoloauth_qr_${widget.code.account}.png',
          shareText: 'QR code for ${widget.code.account}',
          dialogTitle: dialogContext.strings.qrCode,
          shareButtonText: dialogContext.strings.share,
        );
      },
    );
  }

  Future<void> _onSharePressed([bool? pop]) async {
    if (!widget.code.type.canShareCodes) {
      return;
    }
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    bool isAuthSuccessful = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.authenticateGeneric,
        );
    if (!isAuthSuccessful) {
      return;
    }
    if (!mounted) return;
    showShareDialog(context, widget.code);
  }

  Future<void> _onPinPressed([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    bool currentlyPinned = widget.code.isPinned;
    final display = widget.code.display;
    final Code code = widget.code.copyWith(
      display: display.copyWith(pinned: !currentlyPinned),
    );
    if (!mounted) return;
    unawaited(
      CodeStore.instance.addCode(code).then((value) {
        if (!mounted) return;
        showToast(
          context,
          !currentlyPinned
              ? context.strings.pinnedCodeMessage(code: widget.code.issuer)
              : context.strings.unpinnedCodeMessage(code: widget.code.issuer),
        );
      }),
    );
  }

  void _onDeletePressed([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    if (!widget.code.isTrashed) {
      showToast(context, 'Code can only be deleted from trash');
      return;
    }
    bool isAuthSuccessful = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.deleteCodeAuthMessage,
        );
    if (!isAuthSuccessful) {
      return;
    }
    if (!mounted) return;
    FocusScope.of(context).requestFocus();
    final l10n = context.strings;
    if (!mounted) return;
    await showChoiceActionSheet(
      context,
      title: l10n.deleteCodeTitle,
      body: l10n.deleteCodeMessage,
      firstButtonLabel: l10n.delete,
      isCritical: true,
      firstButtonOnTap: () async {
        try {
          await CodeStore.instance.removeCode(widget.code);
          LocalBackupService.instance.triggerDailyBackupIfNeeded().ignore();
        } catch (e, s) {
          logger.severe('Failed to delete code', e, s);
          if (!mounted) return;
          showGenericErrorDialog(context: context, error: e).ignore();
        }
      },
    );
  }

  void _onTrashPressed([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    if (widget.code.isTrashed) {
      showToast(context, 'Code is already trashed');
      return;
    }
    bool isAuthSuccessful = await LocalAuthenticationService.instance
        .requestLocalAuthentication(
          context,
          context.strings.deleteCodeAuthMessage,
        );
    if (!isAuthSuccessful) {
      return;
    }
    if (!mounted) return;
    FocusScope.of(context).requestFocus();
    final l10n = context.strings;
    final String issuerAccount = widget.code.account.isNotEmpty
        ? '${widget.code.issuer} (${widget.code.account})'
        : widget.code.issuer;
    if (!mounted) return;
    await showChoiceActionSheet(
      context,
      title: l10n.trashCode,
      body: l10n.trashCodeMessage(account: issuerAccount),
      firstButtonLabel: l10n.trash,
      isCritical: true,
      firstButtonOnTap: () async {
        try {
          final display = widget.code.display;
          final Code code = widget.code.copyWith(
            display: display.copyWith(trashed: true),
          );
          await CodeStore.instance.addCode(code);
        } catch (e) {
          logger.severe('Failed to trash code: ${e.toString()}');
          if (!mounted) return;
          showGenericErrorDialog(context: context, error: e).ignore();
        }
      },
    );
  }

  void _onRestoreClicked([bool? pop]) async {
    if (mounted && pop == true) {
      Navigator.of(context).pop();
    }
    if (!widget.code.isTrashed) {
      showToast(context, 'Code is already restored');
      return;
    }
    FocusScope.of(context).requestFocus();

    try {
      final display = widget.code.display;
      final Code code = widget.code.copyWith(
        display: display.copyWith(trashed: false),
      );
      await CodeStore.instance.addCode(code);
    } catch (e) {
      logger.severe('Failed to restore code: ${e.toString()}');
      if (mounted) {
        showGenericErrorDialog(context: context, error: e).ignore();
      }
    }
  }

  String _getCurrentOTP() {
    try {
      return getOTP(widget.code);
    } catch (e) {
      return context.strings.error;
    }
  }

  String _getNextTotp() {
    try {
      assert(widget.code.type.isTOTPCompatible);
      return getNextTotp(widget.code);
    } catch (e) {
      return context.strings.error;
    }
  }

  String _getFormattedCode(String code) {
    if (_hideCode) {
      code = code.replaceAll(RegExp(r'\S'), '•');
    }
    switch (code.length) {
      case 6:
        return "${code.substring(0, 3)} ${code.substring(3, 6)}";
      case 7:
        return "${code.substring(0, 3)} ${code.substring(3, 4)} ${code.substring(4, 7)}";
      case 8:
        return "${code.substring(0, 3)} ${code.substring(3, 5)} ${code.substring(5, 8)}";
      case 9:
        return "${code.substring(0, 3)} ${code.substring(3, 6)} ${code.substring(6, 9)}";
      default:
        return code;
    }
  }
}
