import 'package:material_ui/material_ui.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const UserAccountsDrawerHeader(
            accountName: Text('Đặng Hoàng Trí'),
            accountEmail: Text('danghoangtri@gmail.com'),
            currentAccountPicture: CircleAvatar(
              backgroundImage: AssetImage('assets/avarta.png'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.inbox),
            title: const Text('Hộp thư'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.mail),
            title: const Text('Chính'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Mạng xã hội'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.local_offer),
            title: const Text('Khuyến mãi'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
