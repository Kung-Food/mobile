import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_checkbox.dart';
import 'package:kung_food/ui/app_chip.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_notice.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_person_dot.dart';
import 'package:kung_food/ui/app_photo.dart';
import 'package:kung_food/ui/app_picture_row.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_search_field.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_link.dart';
import 'package:kung_food/ui/app_linked_text.dart';
import 'package:kung_food/ui/app_stepper.dart';
import 'package:kung_food/ui/app_tabs.dart';
import 'package:kung_food/ui/app_tag.dart';
import 'package:kung_food/ui/app_tappable.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_text_field.dart';
import 'package:kung_food/ui/app_toasts.dart';
import 'package:kung_food/ui/app_verdict.dart';
import 'package:kung_food/ui/app_verdict_mark.dart';
import 'package:kung_food/ui/cover/app_cover.dart';

/// All the shared controls on one page, to look at and try.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  static const _coverTitles = [
    'Lemon tart',
    'Mushroom risotto',
    'Fish cakes',
    'Tomato soup',
    'Rye loaf',
    'Almond cake',
    'Chicken traybake',
    'Beef skewers',
    'Spinach salad',
    'Tomato pasta',
    'Egg fried rice',
    'Roast carrots',
    'Iced tea',
    'Friday surprise',
    'Sunday supper',
  ];

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Gallery',
    children: [
      ..._buildType(context),
      ..._buildColours(context),
      ..._buildButtons(context),
      ..._buildListControls(context),
      ..._buildRows(context),
      ..._buildAccounts(context),
      ..._buildRecipeControls(context),
      ..._buildSheet(context),
      ..._buildToasts(context),
      ..._buildCovers(context),
    ],
  );

  /// Builds the heading of a section.
  Widget _buildHeading(BuildContext context, String words) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(words, style: AppText.read(context).section),
    ),
  );

  /// Builds one line of each text style.
  List<Widget> _buildType(BuildContext context) {
    final text = AppText.read(context);
    return [
      _buildHeading(context, 'Type'),
      Text('Title', style: text.title),
      Text('Section', style: text.section),
      Text('Sheet title', style: text.sheetTitle),
      Text('Body', style: text.body),
      Text('Strong body', style: text.strongBody),
      Text('Small muted', style: text.muted),
    ];
  }

  /// Builds a swatch with its name for each colour.
  List<Widget> _buildColours(BuildContext context) {
    final colors = AppLook.readColors(context);
    return [
      _buildHeading(context, 'Colours'),
      for (final MapEntry(key: name, value: color)
          in colors.listByName().entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          // With large text the name goes under its swatch.
          child: Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(color: colors.lineStrong),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const SizedBox(width: 40, height: 24),
              ),
              Text(name, style: AppText.read(context).body),
            ],
          ),
        ),
    ];
  }

  /// Builds each kind of button, with slow and failing work among them.
  List<Widget> _buildButtons(BuildContext context) {
    Future<void> doNothing() async {}
    return [
      _buildHeading(context, 'Buttons'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AppButton(label: 'Primary', onTap: doNothing),
          AppButton(
            label: 'Secondary',
            variant: AppButtonVariant.secondary,
            onTap: doNothing,
          ),
          AppButton(
            label: 'Quiet',
            variant: AppButtonVariant.quiet,
            onTap: doNothing,
          ),
          AppButton(
            label: 'Danger',
            variant: AppButtonVariant.danger,
            onTap: doNothing,
          ),
          AppButton(
            label: 'Start cooking',
            variant: AppButtonVariant.cook,
            icon: AppIcon.tonight,
            onTap: doNothing,
          ),
          AppButton(
            label: 'Takes 2 seconds',
            onTap: () => Future<void>.delayed(const Duration(seconds: 2)),
          ),
          AppButton(
            label: 'Fails',
            onTap: () async => throw StateError('This button always fails.'),
          ),
          const AppButton(label: 'Disabled', onTap: null),
          AppButton(label: 'With icon', icon: AppIcon.add, onTap: doNothing),
          AppIconButton(icon: AppIcon.add, label: 'Add', onTap: doNothing),
        ],
      ),
    ];
  }

  /// Builds the controls of a list: search, chips, a box to tick, and a row
  /// with a picture and what people thought.
  List<Widget> _buildListControls(BuildContext context) => [
    _buildHeading(context, 'Search and filters'),
    const _SearchAndFilters(),
    AppPictureRow(
      title: 'Lentil soup with lemon',
      picture: const AppPhoto(title: 'Lentil soup'),
      lines: const ['45 min · cooked yesterday', 'Ingredient: 2 lemons'],
      marks: [
        for (final (tone, verdict) in AppVerdict.values.indexed)
          AppVerdictMark(
            name: 'Robin',
            tone: tone,
            verdict: verdict,
            readAs: 'Robin ${verdict.name} it',
          ),
      ],
      onOpen: () => AppToasts.of(context).say('Lentil soup'),
    ),
  ];

  /// Builds rows of foods with a cover before each.
  List<Widget> _buildRows(BuildContext context) => [
    _buildHeading(context, 'Rows'),
    for (final (title, subtitle) in const [
      ('Lemon curd', 'Fridge'),
      ('Rye loaf', 'Cupboard'),
      ('Spinach', 'Freezer'),
    ])
      AppRow(
        title: title,
        subtitle: subtitle,
        leading: _buildSmallCover(title),
        onOpen: () => AppToasts.of(context).say(title),
      ),
  ];

  /// Builds a field, a notice, a chosen row and the round button.
  List<Widget> _buildAccounts(BuildContext context) => [
    _buildHeading(context, 'Accounts'),
    const _AddressField(),
    const SizedBox(height: 12),
    AppNotice(
      'You are signed out of kitchen.example.com.',
      actionLabel: 'Sign in',
      onAction: () async {},
    ),
    AppRow(title: 'Flat', isChosen: true, onOpen: () {}),
    const AppRow(title: 'Shed', trailing: Text('Suspended')),
    const SizedBox(height: 8),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppAvatarButton(name: 'Flat', label: 'Kitchens', onOpen: () {}),
    ),
  ];

  /// Builds a cover as small as a row has it.
  Widget _buildSmallCover(String title) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(width: 56, height: 42, child: AppCover(title: title)),
  );

  /// Builds the controls of a recipe: tabs, a stepper, a link, tags, a button
  /// that opens choices and a notice said with care.
  List<Widget> _buildRecipeControls(BuildContext context) => [
    _buildHeading(context, 'Recipe'),
    const _TabsAndStepper(),
    AppLink(label: 'kitchen.example.com', onTap: () async {}),
    AppLinkedText(
      pieces: [
        ('Rinse ', null),
        ('the beans', () => AppToasts.of(context).say('2 cups beans')),
        ('.', null),
      ],
    ),
    const Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [AppTag('Baking'), AppTag('Freezes well')],
    ),
    const SizedBox(height: 8),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppButton(
        label: 'Metric',
        variant: AppButtonVariant.secondary,
        trailingIcon: AppIcon.expand,
        onTap: () async {},
      ),
    ),
    const SizedBox(height: 8),
    const AppNotice('Contains okra: Robin does not eat it.', isCaution: true),
    AppTappable(
      onTap: () => AppToasts.of(context).say('Pizza dough'),
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Text('Recipe: Pizza dough, at ½×'),
      ),
    ),
  ];

  /// Builds the button that opens a long sheet.
  List<Widget> _buildSheet(BuildContext context) => [
    _buildHeading(context, 'Sheet'),
    AppButton(
      label: 'Open a long sheet',
      variant: AppButtonVariant.secondary,
      onTap: () async => _openLongSheet(context),
    ),
  ];

  /// Opens a sheet that has to scroll, with a field and a foot.
  void _openLongSheet(BuildContext context) => openAppSheet(
    context,
    title: 'Plain yogurt',
    description: 'Use by tomorrow',
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _NoteField(),
        const SizedBox(height: 12),
        for (var shelf = 1; shelf <= 20; shelf++) AppRow(title: 'Shelf $shelf'),
      ],
    ),
    foot: (context) => AppButton(
      label: 'Done',
      fullWidth: true,
      onTap: () => Navigator.of(context).maybePop(),
    ),
  );

  /// Builds a button for each way a message is shown.
  List<Widget> _buildToasts(BuildContext context) {
    AppButton buildToastButton(String label, void Function(AppToasts) show) =>
        AppButton(
          label: label,
          variant: AppButtonVariant.secondary,
          onTap: () async => show(AppToasts.of(context)),
        );
    return [
      _buildHeading(context, 'Toasts'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          buildToastButton('Say something', (toasts) => toasts.say('Saved.')),
          buildToastButton('Fail', (toasts) => toasts.fail('Not saved.')),
          buildToastButton(
            'Offer undo',
            (toasts) => toasts.offerUndo('Removed rice.', () async => null),
          ),
          buildToastButton(
            'Undo that fails',
            (toasts) => toasts.offerUndo(
              'Removed flour.',
              () async => 'Flour is already back on the list.',
            ),
          ),
          AppButton(
            label: 'Say over a sheet',
            variant: AppButtonVariant.secondary,
            onTap: () async => openAppSheet(
              context,
              title: 'A sheet',
              builder: (context) => AppButton(
                label: 'Say something',
                onTap: () async => AppToasts.of(context).say('Saved.'),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  /// Builds every drawing of a cover with its title.
  List<Widget> _buildCovers(BuildContext context) {
    final isLarge = MediaQuery.textScalerOf(context).scale(10) >= 15;
    final width = isLarge ? double.infinity : 140.0;
    return [
      _buildHeading(context, 'Covers'),
      Wrap(
        spacing: 8,
        runSpacing: 12,
        children: [
          for (final title in _coverTitles)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: AppCover(title: title),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(title, style: AppText.read(context).muted),
                ],
              ),
            ),
        ],
      ),
    ];
  }
}

/// A field to type in, so the gallery's sheet can be tried with a keyboard.
class _NoteField extends StatefulWidget {
  const _NoteField();

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    return MergeSemantics(
      child: Semantics(
        label: 'Note',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focus.requestFocus,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: colors.lineStrong),
              borderRadius: BorderRadius.circular(10),
            ),
            child: EditableText(
              controller: _text,
              focusNode: _focus,
              style: AppText.read(context).body,
              cursorColor: colors.link,
              backgroundCursorColor: colors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for an address with something wrong in it.
class _AddressField extends StatefulWidget {
  const _AddressField();

  @override
  State<_AddressField> createState() => _AddressFieldState();
}

class _AddressFieldState extends State<_AddressField> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: 'Server address',
    example: 'kitchen.example.com',
    controller: _text,
    error: 'That is not a server address.',
  );
}

/// A search field, chips of every kind and a box to tick, which all respond.
class _SearchAndFilters extends StatefulWidget {
  const _SearchAndFilters();

  @override
  State<_SearchAndFilters> createState() => _SearchAndFiltersState();
}

class _SearchAndFiltersState extends State<_SearchAndFilters> {
  final TextEditingController _typed = TextEditingController();
  bool _isChosen = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// Chooses, or lets go.
  Future<void> _toggle() async => setState(() => _isChosen = !_isChosen);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppSearchField(
        label: 'Search the gallery',
        hint: 'Search a name',
        controller: _typed,
        onChanged: (_) {},
        onSearch: () {},
        onClear: _typed.clear,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AppChip(
            label: 'Robin',
            leading: const AppPersonDot(name: 'Robin', tone: 2),
            isChosen: _isChosen,
            onTap: _toggle,
          ),
          AppChip(label: 'Soup', count: 3, onTap: _toggle),
          const AppChip(label: 'Fish', count: 0, onTap: null),
          AppChip(label: 'Quickest', isRemovable: true, onTap: _toggle),
          AppButton(
            label: 'Filters',
            icon: AppIcon.filters,
            variant: AppButtonVariant.secondary,
            count: 2,
            readAs: 'Filters, 2 on',
            onTap: _toggle,
          ),
        ],
      ),
      AppCheckbox(
        label: 'Never cooked',
        isChosen: _isChosen,
        onChanged: (_) => _toggle(),
      ),
    ],
  );
}

/// Tabs and a stepper that work.
class _TabsAndStepper extends StatefulWidget {
  const _TabsAndStepper();

  @override
  State<_TabsAndStepper> createState() => _TabsAndStepperState();
}

class _TabsAndStepperState extends State<_TabsAndStepper> {
  int _tab = 0;
  int _servings = 4;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppTabs(
        labels: const ['Ingredients', 'Instructions', 'Notes', 'Nutrition'],
        current: _tab,
        onSelect: (tab) => setState(() => _tab = tab),
      ),
      const SizedBox(height: 8),
      AppStepper(
        label: 'Servings',
        unit: 'servings',
        value: '$_servings',
        onFewer: _servings > 1 ? () async => setState(() => _servings--) : null,
        onMore: () async => setState(() => _servings++),
        onTyped: (_) {},
        onEntered: (typed) =>
            setState(() => _servings = int.tryParse(typed) ?? _servings),
      ),
    ],
  );
}
