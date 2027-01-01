import 'package:flutter/widgets.dart';
import 'package:kung_food/app/open_page.dart';
import 'package:kung_food/features/connect/connect_screen.dart';
import 'package:kung_food/features/kitchens/kitchens_screen.dart';

/// Opens the list of kitchens over the tabs, which say the same things.
void openKitchens(BuildContext context) => openPage(
  Navigator.of(context, rootNavigator: true).context,
  (page) => KitchensScreen(
    onAddServer: () => openAddServer(page),
    onChosen: () => Navigator.of(page).popUntil((route) => route.isFirst),
  ),
);

/// Opens the page that adds a server.
void openAddServer(BuildContext context) => openPage(
  context,
  (page) => ConnectScreen(
    title: 'Add a server',
    // A change of kitchen may have taken the page away already.
    onSignedIn: () {
      if (ModalRoute.of(page)?.isCurrent ?? false) Navigator.of(page).pop();
    },
  ),
);
