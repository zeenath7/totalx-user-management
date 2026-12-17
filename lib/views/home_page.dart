import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/user_viewmodel.dart';
import '../widgets/add_user_dialog.dart';
import '../widgets/sort_dialog.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Open Add User popup
  void _showAddUserDialog(BuildContext context) {
    final viewModel = context.read<UserViewModel>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ChangeNotifierProvider.value(
        value: viewModel,
        child: const AddUserDialog(),
      ),
    );
  }

  // Open Sort popup
  void _showSortDialog(BuildContext context) {
    final viewModel = context.read<UserViewModel>();

    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: viewModel,
        child: const SortDialog(),
      ),
    );
  }

  // Convert stored image
  ImageProvider? _getProfileImage(String image) {
    if (image.isEmpty) return null;

    try {
      return MemoryImage(base64Decode(image));
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = context.watch<UserViewModel>();
    final users = userViewModel.users;

    return Scaffold(
      backgroundColor: const Color(0xFFECECEC),

      // App bar
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.location_on, size: 18),
            SizedBox(width: 5),
            Text(
              'Nilambur',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await context.read<AuthViewModel>().signOut();
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Search bar and filter button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      userViewModel.searchUsers(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by name or phone',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets.symmetric(
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Sort button
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: IconButton(
                    onPressed: () => _showSortDialog(context),
                    tooltip: 'Sort by age',
                    icon: const Icon(
                      Icons.sort,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Text(
              'Users Lists',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            // User list
            Expanded(
              child: userViewModel.isSearching ||
                      (userViewModel.isLoading &&
                          users.isEmpty)
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )

                  // Error message
                  : userViewModel.errorMessage != null &&
                          users.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                userViewModel.errorMessage!,
                                textAlign: TextAlign.center,
                              ),
                              TextButton(
                                onPressed: () {
                                  if (userViewModel
                                      .hasActiveFilter) {
                                    userViewModel.searchUsers(
                                      userViewModel.searchQuery,
                                    );
                                  } else {
                                    userViewModel.fetchUsers(
                                      refresh: true,
                                    );
                                  }
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )

                      // Empty list or no matching users
                      : users.isEmpty
                          ? Center(
                              child: Text(
                                userViewModel.hasActiveFilter
                                    ? 'No users found'
                                    : 'No users added yet',
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            )

                          // Display users
                          : RefreshIndicator(
                              onRefresh: () async {
                                if (userViewModel
                                    .hasActiveFilter) {
                                  userViewModel.searchUsers(
                                    userViewModel.searchQuery,
                                  );
                                } else {
                                  await userViewModel.fetchUsers(
                                    refresh: true,
                                  );
                                }
                              },
                              child: ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                itemCount: users.length,
                                itemBuilder: (context, index) {
                                  final user = users[index];

                                  final profileImage =
                                      _getProfileImage(user.image);

                                  return Card(
                                    color: Colors.white,
                                    elevation: 0,
                                    margin: const EdgeInsets.only(
                                      bottom: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.all(12),
                                      child: Row(
                                        children: [

                                          // Profile image
                                          CircleAvatar(
                                            radius: 32,
                                            backgroundColor:
                                                Colors.grey.shade200,
                                            backgroundImage:
                                                profileImage,
                                            child: profileImage == null
                                                ? const Icon(
                                                    Icons.person,
                                                    size: 32,
                                                    color: Colors.grey,
                                                  )
                                                : null,
                                          ),

                                          const SizedBox(width: 15),

                                          // User details
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,
                                              children: [
                                                Text(
                                                  'Name: ${user.name}',
                                                  style:
                                                      const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.w600,
                                                  ),
                                                ),

                                                const SizedBox(height: 5),

                                                Text(
                                                  'Age: ${user.age}',
                                                  style:
                                                      const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),

                                                const SizedBox(height: 5),

                                                Text(
                                                  'Phone: ${user.phone}',
                                                  style:
                                                      const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),

      // Add user button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => _showAddUserDialog(context),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}