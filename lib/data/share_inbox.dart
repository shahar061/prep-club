import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/household/household_controller.dart';

/// Something another app sent us through the share sheet.
class SharedItem {
  const SharedItem.text(String this.text) : videoPath = null;
  const SharedItem.video(String this.videoPath) : text = null;

  final String? text;

  /// A copy of the video in our cache folder.
  final String? videoPath;
}

/// The last thing shared to the app, until it is dealt with. MainActivity.kt
/// is the other end; on iOS nothing ever arrives (it needs a share extension).
class ShareInbox extends Notifier<SharedItem?> {
  static const channel = MethodChannel('prep_club/share');

  @override
  SharedItem? build() {
    channel.setMethodCallHandler((_) => _take());
    _take();
    return null;
  }

  Future<void> _take() async {
    final Map<String, String>? item;
    try {
      item = await channel.invokeMapMethod<String, String>('take');
    } on MissingPluginException {
      return;
    }
    if (!ref.mounted) return;
    if (item case {'video': final path}) {
      state = SharedItem.video(path);
    } else if (item case {'text': final text}) {
      state = SharedItem.text(text);
    }
  }

  void clear() => state = null;
}

final shareInboxProvider = NotifierProvider<ShareInbox, SharedItem?>(ShareInbox.new);

/// The shared item once we are signed in and have a kitchen to import into.
final readyShareProvider = Provider<SharedItem?>((ref) {
  final item = ref.watch(shareInboxProvider);
  final inKitchen = ref.watch(householdProvider.select((h) => h.value != null));
  return inKitchen ? item : null;
});
