import 'package:flutter/material.dart';

class SimpleSearchableDropdown<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T) itemLabel;
  final void Function(T?)? onChanged;
  final void Function(String)? onTextChanged;
  final T? selectedItem;
  final String hintText;
  final String label;
  final Color labelColor;
  final double labelFontSize;
  final bool isRequired;

  const SimpleSearchableDropdown({
    super.key,
    required this.items,
    required this.itemLabel,
    this.onChanged,
    this.onTextChanged,
    this.selectedItem,
    this.hintText = 'Select an item',
    required this.label,
    this.labelColor = Colors.black,
    this.labelFontSize = 16.0,
    this.isRequired = false,
  });

  @override
  SimpleSearchableDropdownState<T> createState() =>
      SimpleSearchableDropdownState<T>();
}

class SimpleSearchableDropdownState<T>
    extends State<SimpleSearchableDropdown<T>> {
  late List<T> filteredItems;
  late TextEditingController controller;
  bool isDropdownOpen = false;
  T? selectedItem;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
    controller = TextEditingController();
    selectedItem = widget.selectedItem;

    if (selectedItem != null) {
      controller.text = widget.itemLabel(selectedItem as T);
    }

    controller.addListener(() {
      filterItems(controller.text);

      // Notify the parent widget of text changes
      if (widget.onTextChanged != null) {
        widget.onTextChanged!(controller.text);
      }
    });
  }

  @override
  void dispose() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }
    controller.dispose();
    super.dispose();
  }

  void filterItems(String query) {
    setState(() {
      filteredItems = widget.items
          .where((item) => widget
              .itemLabel(item)
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
    _updateOverlay();
  }

  void selectItem(T item) {
    setState(() {
      selectedItem = item;
      controller.text = widget.itemLabel(item);
      isDropdownOpen = false;
    });
    _removeOverlay();
    if (widget.onChanged != null) {
      widget.onChanged!(item);
    }
  }

  void _removeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }

    if (mounted) {
      setState(() {
        isDropdownOpen = false;
      });
    }
  }

  void _updateOverlay() {
    if (_overlayEntry != null && mounted) {
      _overlayEntry!.markNeedsBuild();
    }
  }

  void _toggleDropdown() {
    if (isDropdownOpen) {
      _removeOverlay();
    } else {
      if (_overlayEntry != null) return; // Prevent duplicate overlays
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
      setState(() {
        isDropdownOpen = true;
      });
    }
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final Size size = renderBox.size;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _removeOverlay,
        child: Stack(
          children: [
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0, size.height - 40),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(8.0),
                  child: Container(
                    constraints: BoxConstraints(
                      maxHeight: 200,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8.0),
                      color: Colors.white,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.only(
                              top: 4, left: 16, right: 16),
                          title: Text(widget.itemLabel(item)),
                          onTap: () => selectItem(item),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                fontSize: widget.labelFontSize,
                fontWeight: FontWeight.bold,
                color: widget.labelColor,
              ),
            ),
            if (widget.isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        CompositedTransformTarget(
          link: _layerLink,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: widget.hintText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            onTap: _toggleDropdown,
          ),
        ),
      ],
    );
  }
}
