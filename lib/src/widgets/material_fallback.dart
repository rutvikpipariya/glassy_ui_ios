import 'package:material_ui/material_ui.dart';

import '../config.dart';

const _icons = <String, IconData>{
  'house': Icons.home_outlined,
  'person': Icons.person_outline,
  'person.crop.circle': Icons.account_circle_outlined,
  'person.2': Icons.people_outline,
  'gear': Icons.settings_outlined,
  'gearshape': Icons.settings_outlined,
  'magnifyingglass': Icons.search,
  'plus': Icons.add,
  'minus': Icons.remove,
  'xmark': Icons.close,
  'checkmark': Icons.check,
  'chevron.backward': Icons.arrow_back,
  'chevron.left': Icons.chevron_left,
  'chevron.right': Icons.chevron_right,
  'chevron.forward': Icons.chevron_right,
  'chevron.down': Icons.expand_more,
  'chevron.up': Icons.expand_less,
  'arrow.right': Icons.arrow_forward,
  'arrow.left': Icons.arrow_back,
  'arrow.up': Icons.arrow_upward,
  'arrow.down': Icons.arrow_downward,
  'arrow.clockwise': Icons.refresh,
  'ellipsis': Icons.more_horiz,
  'heart': Icons.favorite_border,
  'star': Icons.star_border,
  'bookmark': Icons.bookmark_border,
  'trash': Icons.delete_outline,
  'pencil': Icons.edit_outlined,
  'square.and.pencil': Icons.edit_note,
  'square.and.arrow.up': Icons.ios_share,
  'square.and.arrow.down': Icons.download,
  'doc': Icons.description_outlined,
  'doc.on.doc': Icons.copy,
  'folder': Icons.folder_outlined,
  'paperplane': Icons.send_outlined,
  'envelope': Icons.mail_outline,
  'message': Icons.chat_bubble_outline,
  'bubble.left': Icons.chat_bubble_outline,
  'phone': Icons.phone_outlined,
  'video': Icons.videocam_outlined,
  'camera': Icons.photo_camera_outlined,
  'photo': Icons.image_outlined,
  'photo.on.rectangle': Icons.photo_library_outlined,
  'mic': Icons.mic_none,
  'bell': Icons.notifications_none,
  'calendar': Icons.calendar_today_outlined,
  'clock': Icons.schedule,
  'map': Icons.map_outlined,
  'location': Icons.near_me_outlined,
  'mappin': Icons.place_outlined,
  'cart': Icons.shopping_cart_outlined,
  'bag': Icons.shopping_bag_outlined,
  'creditcard': Icons.credit_card,
  'lock': Icons.lock_outline,
  'lock.open': Icons.lock_open,
  'key': Icons.key,
  'eye': Icons.visibility_outlined,
  'eye.slash': Icons.visibility_off_outlined,
  'info': Icons.info_outline,
  'info.circle': Icons.info_outline,
  'questionmark.circle': Icons.help_outline,
  'exclamationmark.triangle': Icons.warning_amber,
  'flag': Icons.flag_outlined,
  'tag': Icons.sell_outlined,
  'link': Icons.link,
  'globe': Icons.public,
  'wifi': Icons.wifi,
  'bolt': Icons.bolt,
  'flame': Icons.local_fire_department_outlined,
  'leaf': Icons.eco_outlined,
  'sun.max': Icons.light_mode_outlined,
  'moon': Icons.dark_mode_outlined,
  'cloud': Icons.cloud_outlined,
  'play': Icons.play_arrow,
  'pause': Icons.pause,
  'stop': Icons.stop,
  'backward': Icons.fast_rewind,
  'forward': Icons.fast_forward,
  'shuffle': Icons.shuffle,
  'repeat': Icons.repeat,
  'speaker.wave.2': Icons.volume_up,
  'music.note': Icons.music_note,
  'line.3.horizontal': Icons.menu,
  'line.3.horizontal.decrease': Icons.filter_list,
  'slider.horizontal.3': Icons.tune,
  'list.bullet': Icons.list,
  'square.grid.2x2': Icons.grid_view,
  'note.text': Icons.notes,
  'book': Icons.menu_book_outlined,
  'gift': Icons.card_giftcard,
  'hand.thumbsup': Icons.thumb_up_outlined,
  'rectangle.portrait.and.arrow.right': Icons.logout,
  'qrcode': Icons.qr_code,
  'printer': Icons.print_outlined,
  'paintpalette': Icons.palette_outlined,
};

/// A Material icon that looks like the SF Symbol [image], for fallbacks on
/// platforms other than iOS. Unknown symbols become [orElse].
///
/// Variants map to their base symbol, so `heart.fill` and
/// `heart.circle.fill` both give a heart.
IconData materialIcon(NativeImage? image, {IconData orElse = Icons.circle}) {
  var name = image?.symbolName;
  while (name != null && name.isNotEmpty) {
    final icon = _icons[name];
    if (icon != null) return icon;
    final dot = name.lastIndexOf('.');
    name = dot < 0 ? null : name.substring(0, dot);
  }
  return orElse;
}

/// [image] as a Flutter widget for fallbacks: the asset or bytes as an
/// image, a symbol as its Material look-alike icon.
Widget materialImage(
  NativeImage? image, {
  double size = 24,
  BoxFit fit = .cover,
  IconData orElse = Icons.circle,
}) {
  if (image?.assetPath case final path?) {
    return Image.asset(path, width: size, height: size, fit: fit);
  }
  if (image?.bytes case final bytes?) {
    return Image.memory(bytes, width: size, height: size, fit: fit);
  }
  return Icon(materialIcon(image, orElse: orElse), size: size);
}

/// [items] as Material menu entries; nested `children` follow their title.
List<PopupMenuEntry<String>> materialMenuEntries(List<NativeItem> items) => [
  for (final item in items)
    if (item.children.isNotEmpty) ...[
      PopupMenuItem(enabled: false, child: Text(item.title)),
      ...materialMenuEntries(item.children),
    ] else
      PopupMenuItem(
        value: item.id ?? item.title,
        enabled: item.enabled,
        child: Row(
          children: [
            if (item.icon != null) ...[
              materialImage(item.icon, size: 20),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(item.title)),
          ],
        ),
      ),
];
