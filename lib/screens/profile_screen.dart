
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'orders_screen.dart';
import 'help_support_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget profileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? const Color(0xFFF4511E),
      ),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout?'),
          content: const Text(
            'Are you sure you want to logout from QuickBite?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF4511E),
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        Navigator.of(context).popUntil(
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the currently logged-in Firebase user.
    final User? currentUser = FirebaseAuth.instance.currentUser;

    final String userName =
        currentUser?.displayName?.trim().isNotEmpty == true
            ? currentUser!.displayName!.trim()
            : 'QuickBite User';

    final String userEmail =
        currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),

      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF4511E),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // PROFILE HEADER
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFF6B00),
                  Color(0xFFF04400),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 38,
                    color: Color(0xFFF4511E),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        userEmail.isNotEmpty
                            ? userEmail
                            : 'Food Lover ❤️',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Your Account',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // ACCOUNT OPTIONS
          Card(
            color: Colors.white,
            child: Column(
              children: [
                profileOption(
                  icon: Icons.receipt_long,
                  title: 'My Orders',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OrdersScreen(),
                      ),
                    );
                  },
                ),

                const Divider(height: 1),

                profileOption(
                  icon: Icons.shopping_bag_outlined,
                  title: 'My Cart',
                  onTap: () {
                    Navigator.pushNamed(context, '/cart');
                  },
                ),

                const Divider(height: 1),

                profileOption(
                  icon: Icons.support_agent,
                  title: 'Help & Support',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const HelpSupportScreen(),
                      ),
                    );
                  },
                ),

                const Divider(height: 1),

                profileOption(
                  icon: Icons.info_outline,
                  title: 'About QuickBite',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Swiggy QuickBite',
                      applicationVersion: '1.0.0',
                      children: const [
                        Text('Good food. Great mood.'),
                        SizedBox(height: 10),
                        Text(
                          'QuickBite helps users explore restaurants, '
                          'discover dishes, manage favourites and '
                          'add food items to their cart.',
                        ),
                      ],
                    );
                  },
                ),

                const Divider(height: 1),

                // LOGOUT OPTION
                profileOption(
                  icon: Icons.logout,
                  title: 'Logout',
                  iconColor: Colors.red,
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Center(
            child: Text(
              'Made with ❤️ for food lovers',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
