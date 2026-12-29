import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../managers/session_manager.dart';
import '../models/shop_details.dart';
import '../repositories/shop_repository.dart';
import '../shop_info.dart';
import '../widgets/common_widgets.dart';
import '../widgets/shop_map.dart';
import 'edit_contact_screen.dart';
import 'maps_screen.dart';

// Everyone sees the details and the map. Only the admin sees the edit button.
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final detailsStream = ShopRepository().watchDetails();

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Contact Us',
      children: [
        Image.asset('assets/images/logo.png', height: 120),
        const SizedBox(height: 16),
        StreamBuilder(
          stream: detailsStream,
          builder: (context, snapshot) =>
              buildDetails(snapshot.data ?? const ShopDetails()),
        ),
      ],
    );
  }

  Widget buildDetails(ShopDetails details) {
    bool isAdmin = SessionManager.instance.user?.isAdmin ?? false;
    LatLng place = LatLng(details.latitude, details.longitude);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoCard(
          child: Column(
            children: [
              const InfoRow('Shop', ShopInfo.name, bold: true),
              InfoRow('Phone', details.phone),
              InfoRow('Email', details.email),
              InfoRow('Address', details.address),
              InfoRow('Open', details.hours),
            ],
          ),
        ),
        if (isAdmin) ...[
          AppButton(
            text: 'Edit Details',
            onPressed: () =>
                openScreen(context, EditContactScreen(details: details)),
          ),
          const SizedBox(height: 12),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 240,
            // The key makes a new map when the admin moves the shop
            child: ShopMap(key: ValueKey(place), place: place, canMove: false),
          ),
        ),
        const SizedBox(height: 12),
        AppButton(
          text: 'Open Full Map',
          onPressed: () => openScreen(context, MapsScreen(place: place)),
        ),
      ],
    );
  }
}
