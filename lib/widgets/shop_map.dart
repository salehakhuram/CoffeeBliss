import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

// Free map of OpenStreetMap (no key needed), with a pin at the shop
class ShopMap extends StatelessWidget {
  final LatLng place;
  final bool canMove; // false for the small map on the contact screen
  final ValueChanged<LatLng>? onTap;

  const ShopMap({
    super.key,
    required this.place,
    this.canMove = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: place,
        initialZoom: 15,
        interactionOptions: InteractionOptions(
          flags: canMove
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.none,
        ),
        onTap: (_, point) => onTap?.call(point),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'coffee_bliss_app',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: place,
              width: 50,
              height: 50,
              alignment: Alignment.topCenter, // the tip shows the place
              child: const Icon(
                Icons.location_pin,
                color: Colors.red,
                size: 50,
              ),
            ),
          ],
        ),
        // The map is free, but this text must be on it
        const Align(
          alignment: Alignment.bottomRight,
          child: ColoredBox(
            color: Colors.white70,
            child: Text(
              ' © OpenStreetMap contributors ',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ],
    );
  }
}
