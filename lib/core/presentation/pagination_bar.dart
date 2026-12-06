import 'package:material_ui/material_ui.dart';

class PaginationBar extends StatelessWidget {
  const PaginationBar({
    required this.currentPage,
    required this.lastPage,
    required this.onPageChanged,
    super.key,
  });

  final int currentPage;
  final int lastPage;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        onPressed: currentPage > 1
            ? () => onPageChanged(currentPage - 1)
            : null,
        icon: const Icon(Icons.chevron_left),
      ),
      Text('Page $currentPage of $lastPage'),
      IconButton(
        onPressed: currentPage < lastPage
            ? () => onPageChanged(currentPage + 1)
            : null,
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
}
