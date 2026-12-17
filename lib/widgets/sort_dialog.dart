import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/user_viewmodel.dart';

class SortDialog extends StatelessWidget {
  const SortDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<UserViewModel>();

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      title: const Text(
        'Sort',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOption(
              context,
              'All',
              AgeFilter.all,
              viewModel,
            ),
            _buildOption(
              context,
              'Age: Below ${UserViewModel.ageLimit}',
              AgeFilter.younger,
              viewModel,
            ),
            _buildOption(
              context,
              'Age: Above ${UserViewModel.ageLimit}',
              AgeFilter.older,
              viewModel,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    String title,
    AgeFilter filter,
    UserViewModel viewModel,
  ) {
    final isSelected = viewModel.ageFilter == filter;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        isSelected
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
        color: isSelected ? Colors.black : Colors.grey,
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16),
      ),
      onTap: () {
        viewModel.setAgeFilter(filter);
        Navigator.of(context).pop();
      },
    );
  }
}