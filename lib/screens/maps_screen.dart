import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/common_widgets.dart';
import '../widgets/shop_map.dart';

// Full map. If canPick is true, the admin taps the map to move the pin,
// and the screen returns the new place.
class MapsScreen extends StatefulWidget {
  final LatLng place;
  final bool canPick;

  const MapsScreen({super.key, required this.place, this.canPick = false});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  late LatLng place = widget.place;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BackRow(onTap: () => Navigator.pop(context)),
            ),
            if (widget.canPick)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Tap the map where your shop is',
                  textAlign: TextAlign.center,
                ),
              ),
            Expanded(
              child: ShopMap(
                place: place,
                onTap: (point) {
                  if (widget.canPick) setState(() => place = point);
                },
              ),
            ),
            if (widget.canPick)
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  text: 'Use This Place',
                  onPressed: () => Navigator.pop(context, place),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
