
import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'How can we help you?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find answers to common questions about QuickBite.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _faq(
            'How do I add food to my cart?',
            'Open a restaurant, browse its menu and tap ADD beside the dish you want.',
          ),
          _faq(
            'Can I order from multiple restaurants?',
            'QuickBite currently supports items from one restaurant per cart. You can replace your cart to choose another restaurant.',
          ),
          _faq(
            'How do I manage my cart?',
            'Open My Cart to change item quantities or remove items before placing your order.',
          ),
          _faq(
            'Where can I see my orders?',
            'Open My Orders from your Profile to view your placed orders.',
          ),
          _faq(
            'How do I save my favourite dishes?',
            'Tap the heart icon on a restaurant or dish to add it to your favourites.',
          ),

          const SizedBox(height: 24),
          const Text(
            'Contact Support',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.support_agent,
                color: Colors.deepOrange,
              ),
              title: const Text('Need more help?'),
              subtitle: const Text(
                'Contact our support team for assistance.',
              ),
              trailing: const Icon(Icons.info_outline),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('QuickBite Support'),
                    content: const Text(
                      'For assistance, please contact the QuickBite app team.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Widget _faq(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(answer),
          ),
        ],
      ),
    );
  }
}
