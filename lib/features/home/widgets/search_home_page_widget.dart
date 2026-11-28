import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/home/widgets/home_ui.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';

class SearchHomePageWidget extends StatelessWidget {
  const SearchHomePageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final Color navy = Theme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Container(
        height: 56,
        padding: const EdgeInsets.only(left: 14, right: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: HomeUi.borderOf(context), width: 1.2),
          boxShadow: [BoxShadow(color: HomeUi.accentBlue.withValues(alpha: .07), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Icon(Icons.search_rounded, color: navy, size: 24),
          const SizedBox(width: 10),
          Expanded(child: Text(getTranslated('search_hint', context) ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: textRegular.copyWith(color: HomeUi.muted(context)))),
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.search_rounded, color: Colors.white, size: 24),
          ),
        ]),
      ),
    );
  }
}
