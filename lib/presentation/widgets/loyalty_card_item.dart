import 'package:flutter/material.dart';
import '../../domain/entities/loyalty_card.dart';
import 'custom_components.dart';
import 'package:google_fonts/google_fonts.dart';

class LoyaltyCardItem extends StatelessWidget {
  final LoyaltyCard card;
  final VoidCallback onTap;

  const LoyaltyCardItem({
    super.key,
    required this.card,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color cardColor = Color(int.parse(card.colorHex.replaceFirst('#', '0xff')));
    final bool isExpired = card.expiryDate != null && card.expiryDate!.isBefore(DateTime.now());
    final bool isExpiringSoon = card.expiryDate != null && !isExpired && 
        card.expiryDate!.isBefore(DateTime.now().add(const Duration(days: 30)));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        height: 190,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cardColor, cardColor.withOpacity(0.8)],
          ),
          boxShadow: [
            BoxShadow(
              color: cardColor.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Glossy Overlay
              Positioned(
                top: -50,
                right: -30,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.name.toUpperCase(),
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (isExpired)
                                const CardStatusBadge(text: 'EXPIRED', color: Colors.redAccent)
                              else if (isExpiringSoon)
                                const CardStatusBadge(text: 'EXPIRING SOON', color: Colors.orangeAccent)
                              else
                                const CardStatusBadge(text: 'ACTIVE', color: Colors.greenAccent),
                            ],
                          ),
                        ),
                        Icon(
                          card.isSynced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                          color: Colors.white.withOpacity(0.7),
                          size: 20,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CARD NUMBER',
                          style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.5), fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _maskNumber(card.cardNumber),
                          style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 4),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _maskNumber(String n) {
    if (n.length <= 4) return n;
    return '**** **** ${n.substring(n.length - 4)}';
  }
}
