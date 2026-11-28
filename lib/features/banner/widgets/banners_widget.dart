import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/banner/controllers/banner_controller.dart';
import 'package:stuwrite_user/features/banner/widgets/banner_shimmer.dart';
import 'package:stuwrite_user/common/basewidget/custom_image_widget.dart';
import 'package:provider/provider.dart';



class BannersWidget extends StatelessWidget {
  const BannersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BannerController>(
        builder: (context, bannerProvider, child) {
        final double width = MediaQuery.of(context).size.width;
        final double bannerHeight = (width - 32) / 2.3; // full-width slide with 16px side margins, ~2.3:1
        final banners = bannerProvider.mainBannerList;
        final Color navy = Theme.of(context).primaryColor;

        if(banners == null) {
          return const BannerShimmer();
        }
        if(banners.isEmpty) {
          return const SizedBox();
        }
        return Column(children: [
          SizedBox(height: bannerHeight, width: width,
            child: CarouselSlider.builder(
              options: CarouselOptions(
                  height: bannerHeight,
                  viewportFraction: 1.0,
                  autoPlay: true,
                  pauseAutoPlayOnTouch: true,
                  pauseAutoPlayOnManualNavigate: true,
                  pauseAutoPlayInFiniteScroll: true,
                  enlargeCenterPage: false,
                  disableCenter: false,
                  onPageChanged: (index, reason) {
                    Provider.of<BannerController>(context, listen: false).setCurrentIndex(index);}),
              itemCount: banners.length,
              itemBuilder: (context, index, _) {
                return InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    if(banners[index].resourceId != null || banners[index].url != null) {
                      bannerProvider.clickBannerRedirect(context,
                          banners[index].resourceId,
                          banners[index].resourceType == 'product' ? banners[index].product : null,
                          banners[index].resourceType,
                          url: banners[index].url);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: navy.withValues(alpha: .05),
                      boxShadow: [BoxShadow(color: navy.withValues(alpha: .10), blurRadius: 12, offset: const Offset(0, 5))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: CustomImageWidget(image: '${banners[index].photoFullUrl?.path}', width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // dash indicators: the current one is a long navy pill
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(banners.length, (index) {
            final bool active = index == bannerProvider.currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 8, width: active ? 30 : 18,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: active ? navy : navy.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(8)),
            );
          })),
          const SizedBox(height: 16),
        ]);
      }
    );
  }
}
