import 'package:flutter/material.dart';

import '../config.dart';

class DisplaySection extends StatefulWidget {
  const DisplaySection({
    super.key,
    required this.expression,
    required this.result,
    this.showEquals = false,
    this.history = const [],
    this.displayHeight = 220,
    this.onEdit,
  });

  final String expression;
  final String result;
  final bool showEquals;
  final List<String> history;
  final double displayHeight;
  final void Function(String)? onEdit;

  @override
  State<DisplaySection> createState() => _DisplaySectionState();
}

class _DisplaySectionState extends State<DisplaySection> {
  late final ScrollController _controller;
  final GlobalKey _lastItemKey = GlobalKey();
  late final ScrollController _exprController;
  late final ScrollController _resultController;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    _exprController = ScrollController();
    _resultController = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _exprController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DisplaySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.history.length != oldWidget.history.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Prefer ensuring visibility of the last item; fallback to scrolling by extent.
        try {
          final ctx = _lastItemKey.currentContext;
          if (ctx != null) {
            await Scrollable.ensureVisible(
              ctx,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
            return;
          }
        } catch (_) {
          // ignore and fallback
        }

        if (!_controller.hasClients) return;
        final max = _controller.position.maxScrollExtent;
        try {
          await _controller.animateTo(
            max,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        } catch (_) {
          if (_controller.hasClients) {
            _controller.jumpTo(_controller.position.maxScrollExtent);
          }
        }
      });
    }
    if (widget.expression != oldWidget.expression) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!_exprController.hasClients) return;
        try {
          await _exprController.animateTo(
            _exprController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        } catch (_) {
          if (_exprController.hasClients) {
            _exprController.jumpTo(_exprController.position.maxScrollExtent);
          }
        }
      });
    }
    if (widget.result != oldWidget.result) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!_resultController.hasClients) return;
        try {
          await _resultController.animateTo(
            _resultController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        } catch (_) {
          if (_resultController.hasClients) {
            _resultController.jumpTo(
              _resultController.position.maxScrollExtent,
            );
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final expressionFontSize = width > 500 ? 62.0 : 54.0;
    final resultFontSize = width > 500 ? 26.0 : 28.0;
    final historyFontSize = expressionFontSize * 0.44;

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // History (scrollable list: oldest -> newest)
            if (widget.history.isNotEmpty)
              SizedBox(
                height: widget.displayHeight * 0.45,
                child: ListView.builder(
                  controller: _controller,
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  itemCount: widget.history.length,
                  itemBuilder: (context, index) {
                    final line = widget.history[index];
                    final isLast = index == widget.history.length - 1;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Container(
                        key: isLast ? _lastItemKey : null,
                        alignment: Alignment.centerRight,
                        child: Text(
                          line,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Config.textSecondary,
                            fontSize: historyFontSize,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            if (widget.history.isNotEmpty && widget.expression.isEmpty)
              const SizedBox(height: 6)
            else
              GestureDetector(
                onTap: widget.onEdit == null
                    ? null
                    : () async {
                        final ctrl = TextEditingController(
                          text: widget.expression,
                        );
                        final result = await showDialog<String?>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Edit expression'),
                            content: TextField(
                              controller: ctrl,
                              autofocus: true,
                              decoration: const InputDecoration(
                                hintText: 'Expression',
                              ),
                              keyboardType: TextInputType.text,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(ctx).pop(ctrl.text),
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        );
                        if (result != null) widget.onEdit?.call(result);
                      },
                child: SingleChildScrollView(
                  controller: _exprController,
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.expression,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Config.textPrimary,
                          fontSize: expressionFontSize,
                          fontWeight: FontWeight.w300,
                          height: 1,
                          letterSpacing: -1.8,
                        ),
                      ),
                      if (widget.expression.isNotEmpty)
                        Text(
                          '|',
                          style: TextStyle(
                            color: Config.accent,
                            fontSize: expressionFontSize,
                            fontWeight: FontWeight.w200,
                            height: 1,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              controller: _resultController,
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Text(
                widget.showEquals ? '= ${widget.result}' : widget.result,
                style: TextStyle(
                  color: const Color.fromARGB(255, 222, 222, 231),
                  fontSize: resultFontSize,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
