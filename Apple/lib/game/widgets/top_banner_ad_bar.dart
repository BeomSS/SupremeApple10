import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/ad_constants.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

/// Slim top-anchored AdMob banner bar designed for landscape iPhone & iPad.
///
/// Uses a clean slim slot at the top edge (with clear visual separation above
/// the apple board) so players never accidentally tap the ad while dragging
/// the bottom row of apples.
class TopBannerAdBar extends StatefulWidget {
  const TopBannerAdBar({
    super.key,
    required this.adService,
    this.placement = BannerPlacement.homeTop,
    this.forceCompactSize = false,
    this.debugReserveHeightForTest = false,
  });

  final AdService adService;

  /// Determines which AdMob banner ad unit ID is loaded.
  final BannerPlacement placement;

  /// Forces the standard 320x50 banner size (ideal inside dialogs).
  final bool forceCompactSize;

  /// Test-only helper to simulate a loaded 50pt banner slot in widget layout tests.
  final bool debugReserveHeightForTest;

  @override
  State<TopBannerAdBar> createState() => _TopBannerAdBarState();
}

class _TopBannerAdBarState extends State<TopBannerAdBar> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  AdSize? _loadedSize;

  @override
  void initState() {
    super.initState();
    widget.adService.addListener(_onAdServiceChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryLoadBanner();
    });
  }

  @override
  void dispose() {
    widget.adService.removeListener(_onAdServiceChanged);
    _bannerAd?.dispose();
    super.dispose();
  }

  void _onAdServiceChanged() {
    if (!_isLoaded && _bannerAd == null) {
      _tryLoadBanner();
    }
  }

  AdSize _pickAdSize(Size screenSize) {
    if (widget.forceCompactSize) {
      return AdSize.banner; // 320x50
    }
    // Keep phones strictly slim (320x50) and use wider banners on iPads.
    if (screenSize.width >= 900 && screenSize.height >= 700) {
      return AdSize.leaderboard; // 728x90
    }
    if (screenSize.width >= 768 && screenSize.height >= 580) {
      return AdSize.fullBanner; // 468x60
    }
    return AdSize.banner; // 320x50
  }

  void _tryLoadBanner() {
    if (!mounted) return;
    if (!widget.adService.isSupportedPlatform ||
        !widget.adService.isSdkInitialized) {
      return;
    }
    if (_bannerAd != null) return;

    final unitId = AdConstants.bannerUnitId(widget.placement);
    if (unitId.isEmpty) return;

    final size = _pickAdSize(MediaQuery.sizeOf(context));
    final banner = BannerAd(
      adUnitId: unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _isLoaded = true;
            _loadedSize = size;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });
          }
        },
      ),
    );

    _bannerAd = banner;
    banner.load();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.debugReserveHeightForTest) {
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            height: 50,
            margin: const EdgeInsets.only(bottom: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.cardCream.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: const SizedBox(width: 320, height: 50),
          ),
        ),
      );
    }

    if (!_isLoaded || _bannerAd == null || _loadedSize == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            width: _loadedSize!.width.toDouble() + 8,
            height: _loadedSize!.height.toDouble() + 4,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.cardCream.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: SizedBox(
              width: _loadedSize!.width.toDouble(),
              height: _loadedSize!.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          ),
        ),
      ),
    );
  }
}
