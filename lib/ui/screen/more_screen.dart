import 'package:flutter/material.dart';

const List<Map<String, dynamic>> generalMenuItems = [
  {'title': 'Akun Saya', 'icon': Icons.person_outline},
  {'title': 'Pesan & Obrolan', 'icon': Icons.chat_bubble_outline},
  {'title': 'Keamanan & Privasi', 'icon': Icons.security},
];

const List<Map<String, dynamic>> supportMenuItems = [
  {'title': 'Pusat Bantuan', 'icon': Icons.help_outline},
  {'title': 'Pengaturan Aplikasi', 'icon': Icons.settings},
];

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  static const Color darkBg = Color(0xFF1B2838);
  static const Color itemBg = Color(0xFF28384A);
  static const Color accentBlue = Colors.lightBlueAccent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text(
          'Lainnya',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: darkBg,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),

      body: ListView(
        children: [
          _buildProfileHeader(context),
          const Padding(
            padding: EdgeInsets.only(top: 15.0),
            child: Divider(color: darkBg, height: 10),
          ),

          _buildSectionHeader('UMUM'),
          ...generalMenuItems.map((item) => _buildMenuItem(context, item)),

          const Divider(color: Colors.white10, height: 1),
          _buildSectionHeader('DUKUNGAN & APLIKASI'),
          ...supportMenuItems.map((item) => _buildMenuItem(context, item)),

          const Divider(color: Colors.white10, height: 1),
          _buildMenuItem(context, {
            'title': 'Keluar Akun',
            'icon': Icons.logout,
          }, isAction: true),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 20.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Melihat Profil Fedrian...')),
        );
      },
      child: Container(
        color: itemBg,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage('assets/images/profile.png'),
              backgroundColor: accentBlue,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Fedrian',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Lihat Profil',
                    style: TextStyle(color: accentBlue, fontSize: 14),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    Map<String, dynamic> item, {
    bool isAction = false,
  }) {
    final Color color = isAction ? Colors.redAccent : Colors.white;
    return Container(
      color: itemBg,
      child: ListTile(
        onTap: () {
          if (isAction) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Anda telah Keluar.')));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Navigasi ke ${item['title']}...')),
            );
          }
        },
        leading: Icon(item['icon'], color: color),
        title: Text(
          item['title'],
          style: TextStyle(color: color, fontSize: 16),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 0,
        ),
      ),
    );
  }
}
