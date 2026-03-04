import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/premium_service.dart';

class PremiumUpgradeScreen extends StatefulWidget {
  const PremiumUpgradeScreen({Key? key}) : super(key: key);

  @override
  State<PremiumUpgradeScreen> createState() => _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends State<PremiumUpgradeScreen> {
  final PremiumService _premiumService = PremiumService();
  final Set<PremiumProductType> _loadingProducts = {};

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _premiumService.premiumNotifier,
      builder: (context, isPremium, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _premiumService.trendPackActiveNotifier,
          builder: (context, hasTrendPack, __) {
            final lifetimePrice =
                _premiumService.getPrice(PremiumProductType.premiumLifetime);
            final monthlyPrice =
                _premiumService.getPrice(PremiumProductType.premiumMonthly);
            final trendPrice =
                _premiumService.getPrice(PremiumProductType.trendPack);

            return Scaffold(
              backgroundColor: const Color(0xFF1A1A2E),
              body: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                          ),
                          Text(
                            '🎭 Premium Upgrade',
                            style: GoogleFonts.poppins(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Container(
                        width: 110.w,
                        height: 110.w,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(55.r),
                        ),
                        child: Icon(
                          Icons.stars_rounded,
                          size: 56.sp,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'Unlock Premium & Trend-Packs',
                        style: GoogleFonts.poppins(
                          fontSize: 26.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Wähle dein Upgrade – Lifetime, Monatsabo oder Trend-Pack',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          color: Colors.grey[400],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24.h),
                      Expanded(
                        child: ListView(
                          children: [
                            _buildFeatureItem(
                              icon: Icons.people,
                              title: 'Premium-Kategorien',
                              description:
                                  'Promis, Filme & Serien, Abstrakt, Länder & Städte',
                            ),
                            _buildFeatureItem(
                              icon: Icons.star,
                              title: 'Exklusive Inhalte',
                              description: 'Über 500 zusätzliche Begriffe',
                            ),
                            _buildFeatureItem(
                              icon: Icons.flash_on,
                              title: 'Trend-Pack',
                              description:
                                  'Wöchentliche TikTok-Memes & Challenges inklusive',
                            ),
                            _buildFeatureItem(
                              icon: Icons.support_agent,
                              title: 'Priority Support',
                              description:
                                  'Für Creator, Hosts und Event-Organisatoren',
                            ),
                            SizedBox(height: 16.h),
                            // Lifetime Premium - Prominent hervorgehoben
                            _buildPricingOption(
                              title: 'Lifetime Premium',
                              subtitle:
                                  'Einmal zahlen, dauerhaft alle Premium-Inhalte',
                              price: lifetimePrice,
                              highlight: 'Beliebt',
                              isDisabled: isPremium,
                              loading:
                                  _isLoading(PremiumProductType.premiumLifetime),
                              onPressed: () =>
                                  _purchase(PremiumProductType.premiumLifetime),
                              isLarge: true, // Größer und prominenter
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Oder andere Optionen:',
                              style: GoogleFonts.poppins(
                                fontSize: 13.sp,
                                color: Colors.grey[500],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12.h),
                            _buildPricingOption(
                              title: 'Premium Monatsabo',
                              subtitle: 'Perfekt zum Testen',
                              price: '$monthlyPrice / Monat',
                              isDisabled: isPremium,
                              loading:
                                  _isLoading(PremiumProductType.premiumMonthly),
                              onPressed: () =>
                                  _purchase(PremiumProductType.premiumMonthly),
                              isSmall: true, // Kompakter
                            ),
                            SizedBox(height: 10.h),
                            _buildPricingOption(
                              title: 'Trend-Pack der Woche',
                              subtitle: hasTrendPack
                                  ? 'Aktiv bis ${_premiumService.trendPackExpiryLabel}'
                                  : 'Frische TikTok-Begriffe & Challenges freischalten',
                              price: trendPrice,
                              highlight: hasTrendPack ? 'Aktiv' : 'Neu',
                              loading: _isLoading(PremiumProductType.trendPack),
                              onPressed: () =>
                                  _purchase(PremiumProductType.trendPack),
                              isSmall: true, // Kompakter
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextButton(
                        onPressed: _restorePurchases,
                        child: Text(
                          'Käufe wiederherstellen',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(21.r),
            ),
            child: Icon(
              icon,
              color: Colors.black,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingOption({
    required String title,
    required String subtitle,
    required String price,
    required VoidCallback onPressed,
    String? highlight,
    bool isDisabled = false,
    bool loading = false,
    bool isLarge = false,
    bool isSmall = false,
  }) {
    final inactive = isDisabled || loading;
    final padding = isSmall ? 16.w : isLarge ? 24.w : 20.w;
    final fontSize = isLarge ? 20.sp : isSmall ? 16.sp : 18.sp;
    final priceSize = isLarge ? 32.sp : isSmall ? 24.sp : 28.sp;
    
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: inactive ? 0.6 : 1.0,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          gradient: isLarge
              ? const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Color(0xFF16213E), Color(0xFF0F3460)],
                ),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isLarge
                ? Colors.white.withOpacity(0.3)
                : Colors.white.withOpacity(0.2),
            width: isLarge ? 2 : 1,
          ),
          boxShadow: isLarge
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: isLarge ? Colors.black : Colors.white,
                    ),
                  ),
                ),
                if (highlight != null)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: isLarge ? Colors.black : const Color(0xFFFFD700),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      highlight,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: isLarge ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: Colors.grey[400],
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              price,
              style: GoogleFonts.poppins(
                fontSize: priceSize,
                fontWeight: FontWeight.bold,
                color: isLarge ? Colors.black : const Color(0xFFFFD700),
              ),
            ),
            SizedBox(height: 18.h),
            SizedBox(
              width: double.infinity,
              height: isLarge ? 56.h : 48.h,
              child: ElevatedButton(
                onPressed: inactive ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLarge ? Colors.black : const Color(0xFFFFD700),
                  foregroundColor: isLarge ? Colors.white : Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        isDisabled ? 'Bereits aktiv' : 'Jetzt freischalten',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isLoading(PremiumProductType type) =>
      _loadingProducts.contains(type);

  void _setLoading(PremiumProductType type, bool value) {
    setState(() {
      if (value) {
        _loadingProducts.add(type);
      } else {
        _loadingProducts.remove(type);
      }
    });
  }

  Future<void> _purchase(PremiumProductType type) async {
    if (_isLoading(type)) return;
    _setLoading(type, true);
    bool success = false;
    try {
      switch (type) {
        case PremiumProductType.premiumLifetime:
          success = await _premiumService.purchasePremiumLifetime();
          break;
        case PremiumProductType.premiumMonthly:
          success = await _premiumService.purchasePremiumMonthly();
          break;
        case PremiumProductType.trendPack:
          success = await _premiumService.purchaseTrendPack();
          break;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? _successMessage(type) : _failureMessage(type),
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
      if (success && type != PremiumProductType.trendPack) {
        // Kurz warten, damit User die Erfolgsmeldung sieht
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _setLoading(type, false);
    }
  }

  Future<void> _restorePurchases() async {
    if (_isLoading(PremiumProductType.premiumLifetime)) return;
    _setLoading(PremiumProductType.premiumLifetime, true);
    try {
      final restored = await _premiumService.restorePurchases();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            restored
                ? 'Käufe wiederhergestellt!'
                : 'Keine aktiven Käufe gefunden.',
          ),
          backgroundColor: restored ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Wiederherstellen: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _setLoading(PremiumProductType.premiumLifetime, false);
    }
  }

  String _successMessage(PremiumProductType type) {
    switch (type) {
      case PremiumProductType.premiumLifetime:
        return 'Lifetime Premium aktiviert! 🎉';
      case PremiumProductType.premiumMonthly:
        return 'Premium Monatsabo gestartet! 🙌';
      case PremiumProductType.trendPack:
        return 'Trend-Pack aktiviert! 🔥';
    }
  }

  String _failureMessage(PremiumProductType type) {
    switch (type) {
      case PremiumProductType.premiumLifetime:
      case PremiumProductType.premiumMonthly:
        return 'Kauf fehlgeschlagen. Bitte versuche es erneut.';
      case PremiumProductType.trendPack:
        return 'Trend-Pack Kauf fehlgeschlagen.';
    }
  }
}
