import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../logic/monetization.dart';
import '../../../model/app_model.dart';
import 'glass_panel.dart';

enum OfferAction { watch, buy }

Future<OfferAction?> showGameOffer(BuildContext context, AppModel model,
    {required bool hint, bool watchAvailable = true}) {
  Monetization.instance
      .event('premium_offer', {'placement': hint ? 'hint' : 'undo'});
  const muted = Color(0xFFC3C8C2);
  const light = Color(0xFFF5F5F0);
  return showGeneralDialog<OfferAction>(
      context: context,
      barrierLabel: 'Cancel',
      barrierDismissible: true,
      barrierColor: DialogPanel.scrim,
      transitionDuration: const Duration(milliseconds: 240),
      transitionBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child),
      pageBuilder: (dialog, animation, _) {
        return SafeArea(
            child: Center(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Material(
              color: Colors.transparent,
              child: DialogPanel(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: ListenableBuilder(
                      listenable: model,
                      builder: (_, __) =>
                          Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(
                            hint
                                ? Icons.lightbulb_outline_rounded
                                : CupertinoIcons.arrow_counterclockwise,
                            size: 32,
                            color: model.theme.uiPrimaryColor),
                        const SizedBox(height: 12),
                        Text(hint ? 'Get a hint' : 'Need another undo?',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE5E2E1))),
                        const SizedBox(height: 8),
                        Text(
                            !watchAvailable
                                ? 'Chess Offline Pro includes unlimited AI hints and undos with no ads.'
                                : hint
                                    ? 'An arrow will show a suggested move on the board.'
                                    : 'You’ve used your free undo for this game.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 14, height: 1.4, color: muted)),
                        const SizedBox(height: 20),
                        if (!model.isAdFree) ...[
                          if (watchAvailable) ...[
                            SizedBox(
                                width: double.infinity,
                                child: CupertinoButton(
                                    color: model.theme.lightTile,
                                    onPressed: () => Navigator.pop(
                                        dialog, OfferAction.watch),
                                    child: Text(
                                        hint
                                            ? 'Watch ad for 1 hint'
                                            : 'Watch ad for 1 undo',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            color: model.theme.onLightTileColor,
                                            fontWeight: FontWeight.w600)))),
                            const SizedBox(height: 12),
                          ],
                          SizedBox(
                              width: double.infinity,
                              child: CupertinoButton(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  onPressed: model.isPurchasePending
                                      ? null
                                      : () => Navigator.pop(
                                          dialog, OfferAction.buy),
                                  child: Text(
                                      model.isPurchasePending
                                          ? 'Purchase pending'
                                          : 'Unlimited ${hint ? 'hints' : 'undos'} · ${model.removeAdsPriceLabel}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: light, fontSize: 15)))),
                          const SizedBox(height: 8),
                          const Text('One-time purchase. Removes all ads.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: muted, fontSize: 12)),
                        ],
                        CupertinoButton(
                            onPressed: () => Navigator.pop(dialog),
                            child: const Text('Cancel',
                                style: TextStyle(color: muted))),
                      ]),
                    )),
              )),
        )));
      });
}
