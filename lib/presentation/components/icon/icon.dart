import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Single source for every icon in Dayline.
///
/// Views and components must use [DaylineIcons] / [DaylineIcon] and never
/// import an icon package directly, so the icon set can be swapped in one
/// place. Glyphs are Lucide outlined, matching the Figma Global/Icon sets;
/// custom Figma SVG assets live in `assets/icons/` (chevron, calendar).
abstract final class DaylineIcons {
  static const IconData alertCircle = LucideIcons.alertCircle;
  static const IconData alertTriangle = LucideIcons.alertTriangle;
  static const IconData archive = LucideIcons.archive;
  static const IconData arrowLeft = LucideIcons.arrowLeft;
  static const IconData arrowRight = LucideIcons.arrowRight;
  static const IconData ban = LucideIcons.ban;
  static const IconData bell = LucideIcons.bell;
  static const IconData bookmark = LucideIcons.bookmark;
  static const IconData briefcase = LucideIcons.briefcase;
  static const IconData calendar = LucideIcons.calendar;
  static const IconData check = LucideIcons.check;
  static const IconData checkCircle = LucideIcons.checkCircle;
  static const IconData chevronLeft = LucideIcons.chevronLeft;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData circle = LucideIcons.circle;
  static const IconData clipboardCheck = LucideIcons.clipboardCheck;
  static const IconData clock = LucideIcons.clock;
  static const IconData download = LucideIcons.download;
  static const IconData eye = LucideIcons.eye;
  static const IconData eyeOff = LucideIcons.eyeOff;
  static const IconData flag = LucideIcons.flag;
  static const IconData folder = LucideIcons.folder;
  static const IconData gitBranch = LucideIcons.gitBranch;
  static const IconData inbox = LucideIcons.inbox;
  static const IconData info = LucideIcons.info;
  static const IconData languages = LucideIcons.languages;
  static const IconData link = LucideIcons.link;
  static const IconData list = LucideIcons.list;
  static const IconData lock = LucideIcons.lock;
  static const IconData logIn = LucideIcons.logIn;
  static const IconData logOut = LucideIcons.logOut;
  static const IconData mail = LucideIcons.mail;
  static const IconData messageSquare = LucideIcons.messageSquare;
  static const IconData moon = LucideIcons.moon;
  static const IconData moreVertical = LucideIcons.moreVertical;
  static const IconData palette = LucideIcons.palette;
  static const IconData paperclip = LucideIcons.paperclip;
  static const IconData plus = LucideIcons.plus;
  static const IconData refreshCw = LucideIcons.refreshCw;
  static const IconData repeat = LucideIcons.repeat;
  static const IconData search = LucideIcons.search;
  static const IconData settings = LucideIcons.settings;
  static const IconData share2 = LucideIcons.share2;
  static const IconData slidersHorizontal = LucideIcons.slidersHorizontal;
  static const IconData stickyNote = LucideIcons.stickyNote;
  static const IconData sun = LucideIcons.sun;
  static const IconData timer = LucideIcons.timer;
  static const IconData trash2 = LucideIcons.trash2;
  static const IconData trendingUp = LucideIcons.trendingUp;
  static const IconData user = LucideIcons.user;
  static const IconData userMinus = LucideIcons.userMinus;
  static const IconData userPlus = LucideIcons.userPlus;
  static const IconData users = LucideIcons.users;
  static const IconData wifiOff = LucideIcons.wifiOff;

  /// Custom Figma SVG assets, rendered with SvgPicture where needed.
  static const String chevronAsset = 'assets/icons/icon-chevron.svg';
  static const String calendarAsset = 'assets/icons/icon-calendar.svg';
}

/// Central icon widget; the only place Material [Icon] is constructed.
class DaylineIcon extends StatelessWidget {
  const DaylineIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.textDirection,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) => Icon(
        icon,
        size: size,
        color: color,
        semanticLabel: semanticLabel,
        textDirection: textDirection,
      );
}
