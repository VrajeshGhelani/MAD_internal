import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/card_provider.dart';
import 'add_card_screen.dart';
import 'card_detail_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import '../widgets/loyalty_card_item.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'LoyaltyVault',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            tooltip: 'Notifications',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
            tooltip: 'Settings',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<CardProvider>(
        builder: (context, provider, _) {
          final filteredCards = provider.cards.where((c) => 
            c.name.toLowerCase().contains(_searchQuery.toLowerCase())
          ).toList();

          return Column(
            children: [
              // 1. Premium Search Bar
              _buildSearchBar(),
              
              // 2. Card List (Wallet Style)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.sync,
                  child: filteredCards.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        itemCount: filteredCards.length,
                        itemBuilder: (context, index) {
                          final card = filteredCards[index];
                          return LoyaltyCardItem(
                            card: card,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CardDetailScreen(card: card)),
                            ),
                          ).animate().fadeIn(delay: (100 * index).ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic);
                        },
                      ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddCardScreen()),
        ),
        label: const Text('Add Card', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        icon: const Icon(Icons.add_rounded),
        elevation: 6,
      ).animate().scale(delay: 800.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SearchAnchor(
        builder: (context, controller) => SearchBar(
          controller: controller,
          padding: const WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.symmetric(horizontal: 16.0)),
          onTap: () => controller.openView(),
          onChanged: (v) => setState(() => _searchQuery = v),
          leading: const Icon(Icons.search_rounded, color: Colors.blue),
          hintText: 'Search your cards...',
          hintStyle: WidgetStatePropertyAll(GoogleFonts.outfit(color: Colors.grey)),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(Theme.of(context).cardColor.withOpacity(0.5)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
        suggestionsBuilder: (context, controller) => [],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.credit_card_off_rounded, size: 100, color: Colors.blue.withOpacity(0.1)),
          const SizedBox(height: 24),
          Text(
            'NO CARDS YET',
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.blue.withOpacity(0.4), letterSpacing: 2),
          ),
          Text(
            'Add your first loyalty card to begin',
            style: GoogleFonts.outfit(color: Colors.grey),
          ),
        ],
      ).animate().fadeIn(),
    );
  }
}
