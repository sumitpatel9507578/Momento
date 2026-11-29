import 'package:flutter/material.dart';
import 'package:momento/models/story_model.dart';

import '../utils/api_constants.dart';
import '../utils/app_colors.dart';

class StoryItem extends StatefulWidget {
  final StoryModel? story;
  final UserStories? userStories;
  final bool isCurrentUser;
  final String? profileImage;
  final VoidCallback onTap;
  final VoidCallback? onAddTap;

  const StoryItem({
    super.key,
    this.story,
    this.userStories,
    this.isCurrentUser = false,
    this.profileImage,
    required this.onTap,
    this.onAddTap,
  });

  @override
  State<StoryItem> createState() => _StoryItemState();
}

class _StoryItemState extends State<StoryItem> {
  bool _hasError = false;

  @override
  void didUpdateWidget(covariant StoryItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profileImage != widget.profileImage ||
        oldWidget.userStories?.profileImage !=
            widget.userStories?.profileImage ||
        oldWidget.story?.profileImage != widget.story?.profileImage) {
      setState(() {
        _hasError = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    final bool hasStories = widget.isCurrentUser
        ? (widget.userStories != null && widget.userStories!.stories.isNotEmpty)
        : (widget.userStories != null &&
              widget.userStories!.stories.isNotEmpty);

    final bool allViewed = widget.isCurrentUser
        ? (widget.userStories?.allViewed ?? true)
        : (widget.userStories?.allViewed ?? widget.story?.viewed ?? true);

    final String imgUrl = widget.isCurrentUser
        ? (widget.profileImage ?? widget.userStories?.profileImage ?? '')
        : (widget.userStories?.profileImage ??
              widget.story?.profileImage ??
              '');

    final String displayName = widget.isCurrentUser
        ? 'Your Story'
        : (widget.userStories?.username ?? widget.story?.username ?? 'User');

    final imageProvider = _hasError
        ? null
        : ApiConstants.getImageProvider(imgUrl);

    return GestureDetector(
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Column(
          key: ValueKey(
            widget.isCurrentUser
                ? 'current_user_story'
                : (widget.userStories?.userId ??
                      widget.story?.userId ??
                      'story'),
          ),
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: (widget.isCurrentUser && !hasStories) || allViewed
                        ? null
                        : AppColors.primaryGradient,
                    border: (widget.isCurrentUser && !hasStories) || allViewed
                        ? Border.all(color: Colors.white24, width: 2)
                        : null,
                  ),
                  child: CircleAvatar(
                    radius: size.width * 0.08,
                    backgroundColor: AppColors.surface,
                    backgroundImage: imageProvider,
                    onBackgroundImageError: imageProvider != null
                        ? (exception, stackTrace) {
                            if (mounted && !_hasError) {
                              setState(() {
                                _hasError = true;
                              });
                            }
                          }
                        : null,
                    child: imageProvider == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.white54,
                            size: 28,
                          )
                        : null,
                  ),
                ),
                if (widget.isCurrentUser)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () {
                        if (widget.onAddTap != null) {
                          widget.onAddTap!();
                        } else {
                          widget.onTap();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: AppColors.purple,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              displayName,
              style: TextStyle(
                color: widget.isCurrentUser ? Colors.white70 : Colors.white,
                fontSize: 11,
                fontWeight: widget.isCurrentUser
                    ? FontWeight.normal
                    : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
