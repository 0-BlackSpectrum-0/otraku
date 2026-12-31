import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import 'package:otraku/extension/card_extension.dart';
import 'package:otraku/feature/activity/activity_model.dart';
import 'package:otraku/feature/activity/activity_provider.dart';
import 'package:otraku/feature/composition/model.dart';
import 'package:otraku/feature/composition/view.dart';
import 'package:otraku/feature/like/likes_sheet.dart';
import 'package:otraku/feature/persistence/provider.dart';
import 'package:otraku/localizations/gen.dart';
import 'package:otraku/util/routes.dart';
import 'package:otraku/util/theming.dart';
import 'package:otraku/extension/snack_bar_extension.dart';
import 'package:otraku/widget/cached_image.dart';
import 'package:otraku/widget/html_content.dart';
import 'package:otraku/widget/dialogs.dart';
import 'package:otraku/widget/raw_dialog_box.dart';
import 'package:otraku/widget/sheets.dart';
import 'package:otraku/widget/timestamp.dart';

class ReplyCard extends StatelessWidget {
  const ReplyCard({
    required this.activityId,
    required this.reply,
    required this.analogClock,
    required this.highContrast,
    required this.toggleLike,
  });

  final int activityId;
  final ActivityReply reply;
  final bool analogClock;
  final bool highContrast;
  final Future<Object?> Function() toggleLike;

  @override
  Widget build(BuildContext context) {
    const avatarSize = 50.0;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      spacing: 5,
      children: [
        GestureDetector(
          behavior: .opaque,
          onTap: () => context.push(Routes.user(reply.authorId, reply.authorAvatarUrl)),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              mainAxisSize: .min,
              spacing: Theming.offset,
              children: [
                ClipRRect(
                  borderRadius: Theming.borderRadiusSmall,
                  child: CachedImage(reply.authorAvatarUrl, height: avatarSize, width: avatarSize),
                ),
                Flexible(
                  child: Row(
                    mainAxisSize: .min,
                    spacing: 2,
                    children: [
                      Flexible(
                        child: Text(
                          reply.authorName,
                          overflow: .ellipsis,
                          maxLines: 1,
                          style: TextStyle(fontWeight: .bold),
                        ),
                      ),
                      if (reply.isAuthorMod)
                        Icon(Icons.verified, size: 15, color: ColorScheme.of(context).primary),
                    ],
                  ),
                ),
                if (reply.donatorBadge != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth),
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorScheme.of(context).primaryContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const .all(5),
                      child: Text(
                        reply.donatorBadge!,
                        overflow: .ellipsis,
                        maxLines: 1,
                        style: TextTheme.of(
                          context,
                        ).labelSmall?.copyWith(color: ColorScheme.of(context).primary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        CardExtension.highContrast(highContrast)(
          margin: const .only(bottom: Theming.offset),
          child: Padding(
            padding: const .only(top: Theming.offset, left: Theming.offset, right: Theming.offset),
            child: Column(
              mainAxisSize: .min,
              children: [
                UnconstrainedBox(
                  constrainedAxis: .horizontal,
                  alignment: .topLeft,
                  child: SelectionArea(child: HtmlContent(reply.text)),
                ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  spacing: 5,
                  children: [
                    Expanded(child: Timestamp(reply.createdAt, analogClock)),
                    Consumer(
                      builder: (context, ref, _) => SizedBox(
                        height: 40,
                        child: reply.authorId == ref.watch(viewerIdProvider)
                            ? Tooltip(
                                preferBelow: false,
                                message: l10n.actionMore,
                                child: InkResponse(
                                  radius: Theming.radiusSmall.x,
                                  onTap: () => _showMoreSheet(context, ref, l10n),
                                  child: const Icon(
                                    Ionicons.ellipsis_horizontal,
                                    size: Theming.iconSmall,
                                  ),
                                ),
                              )
                            : _ReplyMentionButton(
                                ref,
                                l10n,
                                activityId,
                                reply.authorName,
                                reply.rawText,
                              ),
                      ),
                    ),
                    _ReplyLikeButton(reply: reply, toggleLike: toggleLike),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Show a sheet with additional options.
  void _showMoreSheet(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    showSheet(
      context,
      SimpleSheet.list([
        ListTile(
          title: Text(l10n.actionEdit),
          leading: const Icon(Icons.edit_outlined),
          onTap: () => showSheet(
            context,
            CompositionView(
              tag: ActivityReplyCompositionTag(
                id: reply.id,
                activityId: ref.read(activityProvider(activityId).notifier).activityId,
              ),
              onSaved: (map) {
                ref.read(activityProvider(activityId).notifier).replaceReply(map);
                Navigator.pop(context);
              },
            ),
          ),
        ),
        ListTile(
          title: Text(l10n.actionRemove),
          leading: const Icon(Ionicons.trash_outline),
          onTap: () => ConfirmationDialog.show(
            context,
            title: l10n.actionRemoveQuestion,
            primaryAction: l10n.actionYes,
            secondaryAction: l10n.actionNo,
            onConfirm: () async {
              final err = await ref
                  .read(activityProvider(activityId).notifier)
                  .removeReply(reply.id);

              if (err == null) {
                if (context.mounted) Navigator.pop(context);
                return;
              }

              if (context.mounted) {
                SnackBarExtension.show(context, err.toString());
                Navigator.pop(context);
              }
            },
          ),
        ),
        ListTile(
          title: const Text('View Raw'),
          leading: const Icon(Icons.code_rounded),
          onTap: () {
            Navigator.pop(context);
            showRawMarkdown(context, reply.rawText);
          },
        ),
      ]),
    );
  }
}

class _ReplyMentionButton extends StatelessWidget {
  const _ReplyMentionButton(this.ref, this.l10n, this.activityId, this.username, this.rawText);

  final WidgetRef ref;
  final AppLocalizations l10n;
  final int activityId;
  final String username;
  final String rawText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Tooltip(
            preferBelow: false,
            message: 'View Raw',
            child: InkResponse(
              radius: Theming.radiusSmall.x,
              onTap: () => showRawMarkdown(context, rawText),
              child: const Icon(Icons.code_rounded, size: Theming.iconSmall),
            ),
          ),
          Tooltip(
            preferBelow: false,
            message: l10n.postsRepliesAdd,
            child: InkResponse(
              radius: Theming.radiusSmall.x,
              onTap: () => showSheet(
                context,
                CompositionView(
                  defaultText: '@$username ',
                  tag: ActivityReplyCompositionTag(
                    id: null,
                    activityId: ref.read(activityProvider(activityId).notifier).activityId,
                  ),
                  onSaved: (map) =>
                      ref.read(activityProvider(activityId).notifier).appendReply(map),
                ),
              ),
              child: const Icon(Icons.reply_rounded, size: Theming.iconSmall),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplyLikeButton extends StatefulWidget {
  const _ReplyLikeButton({required this.reply, required this.toggleLike});

  final ActivityReply reply;
  final Future<Object?> Function() toggleLike;

  @override
  _ReplyLikeButtonState createState() => _ReplyLikeButtonState();
}

class _ReplyLikeButtonState extends State<_ReplyLikeButton> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 40,
      child: Tooltip(
        preferBelow: false,
        triggerMode: .manual,
        message: !widget.reply.isLiked ? l10n.likesAdd : l10n.likesRemove,
        child: InkResponse(
          radius: Theming.radiusSmall.x,
          onTap: _toggleLike,
          onLongPress: () => showLikesSheet(context, widget.reply.id, .reply),
          child: Row(
            children: [
              Text(
                widget.reply.likeCount.toString(),
                style: !widget.reply.isLiked
                    ? TextTheme.of(context).labelSmall
                    : TextTheme.of(
                        context,
                      ).labelSmall!.copyWith(color: ColorScheme.of(context).primary),
              ),
              const SizedBox(width: 5),
              Icon(
                !widget.reply.isLiked ? Icons.favorite_outline_rounded : Icons.favorite_rounded,
                size: Theming.iconSmall,
                color: widget.reply.isLiked ? ColorScheme.of(context).primary : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleLike() async {
    final reply = widget.reply;
    final isLiked = reply.isLiked;

    setState(() {
      reply.isLiked = !isLiked;
      reply.likeCount += isLiked ? -1 : 1;
    });

    final err = await widget.toggleLike();
    if (err == null) return;

    setState(() {
      reply.isLiked = isLiked;
      reply.likeCount += isLiked ? 1 : -1;
    });

    if (mounted) SnackBarExtension.show(context, err.toString());
  }
}
