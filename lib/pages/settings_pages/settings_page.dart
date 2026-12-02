/*
Copyright (C) <2026>  <Balint Maroti>

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.

*/

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:overmorrow/services/preferences_service.dart';
import 'package:overmorrow/pages/settings_pages/settings_screens.dart';
import '../../../l10n/app_localizations.dart';
import 'about_page.dart';
import 'push_page.dart';
import 'bg_updates_page.dart';

class MainSettingEntry extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Widget? pushTo;

  const MainSettingEntry({super.key, required this.title, required this.desc, required this.icon, this.pushTo});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // iPhone-Einstellungszeile: farbiges Quadrat-Symbol, Titel, Pfeil rechts
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        if (pushTo != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => pushTo!));
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: scheme.onPrimary, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 17, height: 1.2, color: scheme.onSurface)),
                  const SizedBox(height: 2),
                  Text(desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13, height: 1.2)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.outline, size: 24),
          ],
        ),
      ),
    );
  }
}

Widget dropdown(Color bgcolor, String name, Function updatePage, String unit, settings, textcolor,
    Color primary, rawName) {
  List<String> Items = settingSwitches[rawName] ?? ['˚C', '˚F'];

  return DropdownButton(
    elevation: 0,
    underline: Container(),
    dropdownColor: bgcolor,
    borderRadius: BorderRadius.circular(18),
    icon: Padding(
      padding: const EdgeInsets.only(left:10),
      child: Icon(Icons.arrow_drop_down_circle_rounded, color: primary,),
    ),
    style: GoogleFonts.inter(
      color: textcolor,
      fontSize: 19,
      fontWeight: FontWeight.w300,
    ),
    alignment: Alignment.centerRight,
    value: unit,
    items: Items.map((item) {
      return DropdownMenuItem(
        value: item,
        child: Text(item),
      );
    }).toList(),
    onChanged: (Object? value) {
      HapticFeedback.mediumImpact();
      settings[rawName] = value;
      updatePage(rawName, value);
    }
  );
}

Widget circleBorderIcon(IconData icon, context) {
  return Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(30),
    ),
    width: 50,
    height: 50,
    child: Center(child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24,)),
  );
}

class SettingsEntry extends StatelessWidget {
  final IconData icon;
  final String text;
  final String rawText;
  final String selected;
  final Function update;

  const SettingsEntry({super.key, required this.icon, required this.text, required this.rawText,
  required this.selected, required this.update});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        HapticFeedback.lightImpact();
        final List<String> options = settingSwitches[rawText] ?? [""];
        // iPhone-Auswahlblatt statt Android-Dialog
        showCupertinoModalPopup<void>(
          context: context,
          builder: (BuildContext sheetContext) => CupertinoActionSheet(
            title: Text(text),
            actions: [
              for (final option in options)
                CupertinoActionSheetAction(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    Navigator.pop(sheetContext);
                    update(option);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(option),
                      if (option == selected) ...[
                        const SizedBox(width: 8),
                        const Icon(CupertinoIcons.checkmark_alt, size: 20),
                      ],
                    ],
                  ),
                ),
            ],
            cancelButton: CupertinoActionSheetAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Abbrechen'),
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 14),
        child: Row(
          children: [
            circleBorderIcon(icon, context),
            const SizedBox(width: 20,),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: const TextStyle(fontSize: 20, height: 1.2),),
                  Text(selected, style: TextStyle(color: Theme.of(context).colorScheme.outline,
                      fontSize: 15, height: 1.2),)
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class SwitchSettingEntry extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool selected;
  final Function update;

  const SwitchSettingEntry({super.key, required this.icon, required this.text,
    required this.selected, required this.update});

  static const WidgetStateProperty<Icon> thumbIcon = WidgetStateProperty<Icon>.fromMap(
    <WidgetStatesConstraint, Icon>{
      WidgetState.selected: Icon(Icons.check),
      WidgetState.any: Icon(Icons.close),
    },
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 14),
      child: Row(
        children: [
          circleBorderIcon(icon, context),
          const SizedBox(width: 20,),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 20, height: 1.2),),),
          Switch.adaptive(
            value: selected,
            onChanged: (bool value) {
              HapticFeedback.mediumImpact();
              update(value);
            },
            thumbIcon: thumbIcon,
          ),
        ],
      ),
    );
  }

}

class SettingsPage extends StatefulWidget {

  const SettingsPage({Key? key}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  void goBack() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return  Material(
      color: Theme.of(context).colorScheme.surface,
      child: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            leading:
            IconButton(icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).colorScheme.primary,),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  goBack();
                }),
            title: Text(AppLocalizations.of(context)!.settings, style: const TextStyle(fontSize: 30),),
            pinned: false,
          ),

          const SliverToBoxAdapter(
            child: NewSettings(),
          ),

        ],
      ),
    );
  }
}


class NewSettings extends StatelessWidget {
  const NewSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Gruppierte Karte wie in den iPhone-Einstellungen
    return AnimationLimiter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
        children: AnimationConfiguration.toStaggeredList(
          duration: const Duration(milliseconds: 375),
          childAnimationBuilder: (widget) => SlideAnimation(
            horizontalOffset: 50.0,
            child: FadeInAnimation(
              child: widget,
            ),
          ),
          children: [
            MainSettingEntry(
              title: AppLocalizations.of(context)!.appearance,
              desc: AppLocalizations.of(context)!.appearanceSettingDesc,
              icon: Icons.palette_outlined,
              pushTo: const AppearancePage(),
            ),
            const MainSettingEntry(
              title: 'Unwetter-Benachrichtigungen',
              desc: 'Mitteilung bei neuen DWD-Warnungen',
              icon: Icons.notifications_outlined,
              pushTo: PushPage(),
            ),
            MainSettingEntry(
              title: AppLocalizations.of(context)!.general,
              desc: AppLocalizations.of(context)!.generalSettingDesc,
              icon: Icons.tune,
              pushTo: const GeneralSettingsPage(),
            ),
            MainSettingEntry(
              title: AppLocalizations.of(context)!.backgroundUpdates,
              desc: AppLocalizations.of(context)!.backgroundUpdatesSettingsDesc,
              icon: Icons.sync,
              pushTo: const BackgroundUpdatesPage(),
            ),
            MainSettingEntry(
              title: AppLocalizations.of(context)!.language,
              desc: AppLocalizations.of(context)!.languageSettingDesc,
              icon: Icons.language,
              pushTo: const LanguagePage(),
            ),
            MainSettingEntry(
              title: AppLocalizations.of(context)!.units,
              desc: AppLocalizations.of(context)!.unitsSettingdesc,
              icon: Icons.straighten,
              pushTo: const UnitsPage(),
            ),
            MainSettingEntry(
              title: AppLocalizations.of(context)!.layout,
              desc: AppLocalizations.of(context)!.layoutSettingDesc,
              icon: Icons.widgets_outlined,
              pushTo: const LayoutPage(),
            ),
            MainSettingEntry(
              title: AppLocalizations.of(context)!.about,
              desc: AppLocalizations.of(context)!.aboutSettingsDesc,
              icon: Icons.info_outline,
              pushTo: const AboutPage(),
            ),
          ],
        ),
      ),
      ),
    );
  }
}