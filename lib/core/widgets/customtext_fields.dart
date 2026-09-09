import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../modules/profile/address_book/model/place_suggestion_model.dart';
import '../../modules/profile/address_book/provider/location_provider.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final String hintText;
  final bool readOnly;
  final bool enabled;
  final VoidCallback? onTap;


  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;


  final bool isDropdown;
  final List<String>? dropdownItems;
  final String? selectedValue;
  final ValueChanged<String?>? onChanged;
  final bool useSimpleDropdown;


  final bool isDescription;
  final int maxLines;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.isRequired = false,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.focusNode,
    this.inputFormatters,
    this.useSimpleDropdown = false,
    this.readOnly = false,
    this.enabled = true,
    this.onTap,


    this.isDropdown = false,
    this.dropdownItems,
    this.selectedValue,
    this.onChanged,
    this.isDescription = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              color: Colors.black,fontSize: 14,fontWeight: FontWeight.w500),

            children: [
              if (isRequired)
                const TextSpan(
                  text: " *",
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),

        const SizedBox(height: 6),

        isDropdown
            ? (useSimpleDropdown ? _dropdown() : _dropdownField())
            : _textField(),
      ],
    );
  }


  Widget _textField() {
    return TextField(
      controller: controller,
      keyboardType:
      isDescription ? TextInputType.multiline : keyboardType,
      obscureText: obscureText,
      focusNode: focusNode,
      cursorColor: Colors.black,
      inputFormatters: inputFormatters,
      maxLines: isDescription ? maxLines : 1,
      decoration: _decoration(),
      readOnly: readOnly,
      enabled: enabled,
      onTap: onTap,
    );
  }

  Widget _dropdownField() {
    return DropdownSearch<String>(
      items: (filter, infiniteScrollProps) => dropdownItems ?? [],
      selectedItem: selectedValue,
      onChanged: onChanged,
      popupProps: const PopupProps.menu(
        showSearchBox: true,
      ),
      decoratorProps: DropDownDecoratorProps(
        decoration: _decoration().copyWith(
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
      ),
    );
  }

  Widget _dropdown() {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.white,
      initialValue: selectedValue,

      items: dropdownItems
          ?.map(
            (item) => DropdownMenuItem(
          value: item,
          child: Text(item),
        ),
      )
          .toList(),
      onChanged: onChanged,
      decoration: _decoration().copyWith(
        suffixIcon: const Icon(Icons.keyboard_arrow_down),
      ),
      hint: Text(
        hintText,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
        ),
      ),
    );
  }



  InputDecoration _decoration() {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: greyColor),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
    );
  }
}

Widget textFieldPrefix({
  required Widget icon,
}) {
  return SizedBox(
    width: 46,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: icon,
        ),
        const SizedBox(width: 8),
        Container(
          width: 1,
          height: 24,
          color: Colors.grey.shade400,
        ),
      ],
    ),
  );
}



class SearchFilterRow extends StatelessWidget {
  final TextEditingController? controller;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;

  final VoidCallback? onTap;
  final bool readOnly;

  const SearchFilterRow({
    super.key,
    this.controller,
    this.onFilterTap,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      height: 40,
                      width: 42,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Image.asset(
                          AppAssets.search,
                          height: 22,
                          color: themeBlack2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  Expanded(
                    child: TextField(
                      controller: controller,
                      readOnly: readOnly,
                      onTap: onTap,
                      onChanged: onChanged,
                      decoration: const InputDecoration(
                        hintText: "Search here....",
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (onFilterTap != null) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 40,
                width: 42,
                decoration: BoxDecoration(
                  color: primaryColor,

                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Image.asset(
                    AppAssets.filterIcon,
                    height: 30,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}




class MapFilterRow extends StatelessWidget {
  final Function(LatLng latLng) onLocationSelected;
  final VoidCallback onMyLocationTap;

  const MapFilterRow({
    super.key,
    required this.onLocationSelected,
    required this.onMyLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
        return Row(
          children: [
            Expanded(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TypeAheadField<PlaceSuggestionsModel>(
                        hideOnUnfocus: true,
                        controller: provider.controller,
                        suggestionsCallback: (pattern) async {
                          if (pattern.trim().isEmpty) return [];
                          return await provider.fetchPlaceSuggestions(pattern);
                        },
                        loadingBuilder: (context) => Container(
                          height: 50,
                          color: Colors.white,
                          child: const Center(
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        emptyBuilder: (context) => Container(
                          height: 50,
                          color: Colors.white,
                          child: const Center(
                            child: Text(
                              "No Place Found",
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ),
                        ),
                        itemBuilder: (context, suggestion) {
                          return Container(
                            color: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on, color: primaryColor, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        suggestion.structuredFormatting.mainText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: themeBlack,
                                        ),
                                      ),
                                      Text(
                                        suggestion.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        onSelected: (suggestion) async {
                          FocusScope.of(context).unfocus();
                          provider.controller.text = suggestion.description;

                          final latLng = await provider.fetchPlaceCoordinates(
                            suggestion.placeId,
                          );

                          if (latLng != null) {
                            onLocationSelected(latLng);
                          }
                        },
                        builder: (context, textController, focusNode) {
                          return TextField(
                            controller: textController,
                            focusNode: focusNode,
                            style: const TextStyle(fontSize: 14, color: themeBlack),
                            decoration: InputDecoration(
                              hintText: "Map pin address....",
                              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                              suffixIcon: provider.controller.text.isNotEmpty
                                  ? GestureDetector(
                                onTap: () => provider.clearSuggested(),
                                child: const Icon(
                                  Icons.cancel,
                                  color: Colors.grey,
                                  size: 18,
                                ),
                              )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        provider.clearSuggested();
                        onMyLocationTap();
                      },
                      child: Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: themeBlack,
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(5),
                            bottomRight: Radius.circular(5),
                          ),
                        ),
                        child: const Center(
                          child: Icon(Icons.my_location, color: appWhite, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}




class TitleActionRow extends StatelessWidget {
  final String title;
  final String actionText;
  final VoidCallback onActionTap;
  final TextStyle? titleStyle;
  final TextStyle? actionStyle;

  const TitleActionRow({
    super.key,
    required this.title,
    required this.actionText,
    required this.onActionTap,
    this.titleStyle,
    this.actionStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
            style: titleStyle ??
                TextStyle(fontSize: 15, fontFamily: AppFonts.timesNewRoman,
                    fontWeight: FontWeight.w700,color: themeBlack,
                ),
          ),

          InkWell(
            onTap: onActionTap,
            child: Text(actionText,
              style: actionStyle ??
                  TextStyle(fontSize: 13, fontFamily: AppFonts.helvetica,
                      fontWeight: FontWeight.w400, color: themeBlack.withValues(alpha: 0.6)),
            ),
          ),
        ],
      ),
    );
  }
}
