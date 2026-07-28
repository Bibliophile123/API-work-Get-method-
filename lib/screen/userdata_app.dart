import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../data/usermodel.dart';

class UserdataApp extends StatefulWidget {
  const UserdataApp({super.key});

  @override
  State<UserdataApp> createState() => _UserdataAppState();
}

class _UserdataAppState extends State<UserdataApp> {
  bool isLoading = true;
  String? error;
  List<Usermodel> users = [];

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/users'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> result = jsonDecode(response.body);
        final List<Usermodel> list =
            result.map((e) => Usermodel.fromJson(e)).toList();
        if (mounted) {
          setState(() {
            users = list;
            isLoading = false;
            error = null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            isLoading = false;
            error = 'Failed to load user data';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          error = 'There was an issue while loading user data from the api...';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Data'),
        centerTitle: true,
      ),
      backgroundColor: Colors.grey[100],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      error ?? 'There was an error...',
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: users.length,
                  itemBuilder: (ctx, ind) {
                    final user = users[ind];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row: Avatar ID, Name, Username
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      Theme.of(context).primaryColor,
                                  child: Text(
                                    user.id?.toString() ?? '',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.name ?? 'N/A',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (user.username != null &&
                                          user.username!.isNotEmpty)
                                        Text(
                                          '@${user.username}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),

                            // Contact Info Section
                            _buildSectionHeader(
                                'Contact Information', Icons.person_outline),
                            const SizedBox(height: 6),
                            _buildInfoRow(
                                Icons.email_outlined, 'Email', user.email),
                            _buildInfoRow(
                                Icons.phone_outlined, 'Phone', user.phone),
                            _buildInfoRow(Icons.language_outlined, 'Website',
                                user.website),

                            const SizedBox(height: 12),

                            // Address Section
                            if (user.address != null) ...[
                              _buildSectionHeader(
                                  'Address', Icons.location_on_outlined),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                Icons.home_outlined,
                                'Street',
                                [user.address?.street, user.address?.suite]
                                    .where(
                                        (e) => e != null && e.trim().isNotEmpty)
                                    .join(', '),
                              ),
                              _buildInfoRow(
                                Icons.location_city_outlined,
                                'City',
                                [user.address?.city, user.address?.zipcode]
                                    .where(
                                        (e) => e != null && e.trim().isNotEmpty)
                                    .join(' - '),
                              ),
                              if (user.address?.geo != null)
                                _buildInfoRow(
                                  Icons.map_outlined,
                                  'Geo Coordinates',
                                  'Lat: ${user.address?.geo?.lat ?? 'N/A'}, Lng: ${user.address?.geo?.lng ?? 'N/A'}',
                                ),
                              const SizedBox(height: 12),
                            ],

                            // Company Section
                            if (user.company != null) ...[
                              _buildSectionHeader(
                                  'Company', Icons.business_outlined),
                              const SizedBox(height: 6),
                              _buildInfoRow(Icons.domain_outlined, 'Name',
                                  user.company?.name),
                              _buildInfoRow(Icons.format_quote_outlined,
                                  'Catch Phrase', user.company?.catchPhrase),
                              _buildInfoRow(Icons.work_outline, 'BS',
                                  user.company?.bs),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.blueAccent),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
