import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dummy/service/profile_auth_service.dart';
import 'package:dummy/service/auth_service.dart';
import '../provider/auth_provider.dart';


class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 3;
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  String? _errorMessage;
  String? _userID;

  @override
  void initState() {
    super.initState();
    print('ProfileScreen initState called');
    _loadUserAndFetchData();
  }

  Future<void> _loadUserAndFetchData() async {
    print('Starting _loadUserAndFetchData');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    print('AuthProvider obtained, checking login status...');

    await authProvider.checkLoginStatus();
    print('Login status checked. isLoggedIn: ${authProvider.isLoggedIn}');

    setState(() {
      _userID = authProvider.userId;
      print('UserID set to: $_userID');
    });

    if (_userID == null) {
      print('UserID is null! Showing error message');
      setState(() {
        _errorMessage = 'User not authenticated';
        _isLoading = false;
      });
      return;
    }

    print('Proceeding to fetch profile data for user: $_userID');
    await _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    print('Starting _fetchProfileData for user: $_userID');
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (_userID == null) {
      print('UserID became null during fetch!');
      setState(() {
        _errorMessage = 'User ID not available';
        _isLoading = false;
      });
      return;
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      print('Calling ProfileAuthService.getProfile with userID: $_userID');
      final response = await ProfileAuthService.getProfile(_userID!);
      print('Received profile response: ${response.toString()}');

      if (response['success'] == true) {
        print('Profile fetch successful! Data: ${response['data']}');
        setState(() {
          _profileData = response['data'];
          _isLoading = false;
        });
      } else {
        print('Profile fetch failed with message: ${response['message']}');
        if (response['error_code'] == 401) {
          print('401 Unauthorized - Attempting token refresh...');
          final tokenRefreshed = await authProvider.refreshToken();
          if (tokenRefreshed) {
            print('Token refresh successful! Retrying profile fetch...');
            await _fetchProfileData();
            return;
          } else {
            print('Token refresh failed! Showing error message');
            setState(() {
              _errorMessage = 'Session expired. Please try again.';
              _isLoading = false;
            });
            return;
          }
        }

        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load profile';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Exception in profile fetch: $e');
      setState(() {
        _errorMessage = 'Network error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    print('Bottom nav item tapped: $index');
    setState(() {
      _selectedIndex = index;
      switch (index) {
        case 0:
          Navigator.pushReplacementNamed(context, '/dashboard');
          break;
        case 1:
          // Navigator.pushNamed(context, '/messages');
          break;
        case 2:
          // Navigator.pushNamed(context, '/notifications');
          break;
        case 3:
          break;
        case 4:
          // Navigator.pushNamed(context, '/more');
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    print('Building ProfileScreen with isLoading: $_isLoading, error: $_errorMessage');
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Profile',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? Column(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 50),
                    SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        print('Retry button pressed');
                        _fetchProfileData();
                      },
                      child: Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.2),
                      ),
                    ),
                  ],
                )
                    : Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundImage: (_profileData?['photo'] != null && _profileData!['photo'].isNotEmpty)
                              ? NetworkImage(_profileData!['photo'])
                              : const AssetImage('assets/images/Profile.png') as ImageProvider,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_profileData?['first_name'] ?? _profileData?['name'] ?? 'User'} ${_profileData?['last_name'] ?? ''}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _profileData?['email'] ?? _profileData?['username'] ?? '',
                                style: TextStyle(
                                  color: Colors.blue[200],
                                  fontSize: 14,
                                ),
                              ),
                              if (_profileData?['phone'] != null)
                                Text(
                                  'Phone: ${_profileData?['phone']}',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.white70),
                          onPressed: () {
                            print('Edit profile button pressed');
                            // Navigate to edit profile screen
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _InfoCard(
                          icon: Icons.star,
                          title: '${_profileData?['rating'] ?? '4.3'}★',
                          subtitle: '${_profileData?['rides_count'] ?? '0'}\nrides',
                          color: Colors.blueGrey,
                        ),
                        _InfoCard(
                          icon: Icons.verified_user,
                          title: 'KYC',
                          subtitle: _profileData?['kyc_verified'] == true ? 'Verified' : 'Not Verified',
                          color: _profileData?['kyc_verified'] == true ? Colors.teal : Colors.orange,
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        print('Logout button pressed');
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        await authProvider.logout();
                        if (mounted) {
                          Navigator.pushReplacementNamed(context, '/login');
                        }
                      },
                      icon: Icon(Icons.logout, color: Colors.red),
                      label: Text('Logout', style: TextStyle(color: Colors.red)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[850],
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Settings List
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _buildListItem(Icons.help_outline, 'Help'),
                    Divider(color: Colors.grey[800], height: 1),
                    _buildListItem(Icons.question_answer, 'FAQ'),
                    Divider(color: Colors.grey[800], height: 1),
                    _buildListItem(Icons.group_add, 'Invite Friends'),
                    Divider(color: Colors.grey[800], height: 1),
                    _buildListItem(Icons.description, 'Terms of service'),
                    Divider(color: Colors.grey[800], height: 1),
                    _buildListItem(Icons.privacy_tip, 'Privacy Policy'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.black,
        child: Container(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: Icon(
                  Icons.home,
                  color: _selectedIndex == 0 ? Colors.white : Colors.grey,
                ),
                onPressed: () => _onItemTapped(0),
              ),
              IconButton(
                icon: Icon(
                  Icons.chat,
                  color: _selectedIndex == 1 ? Colors.white : Colors.grey,
                ),
                onPressed: () => _onItemTapped(1),
              ),
              IconButton(
                icon: Icon(
                  Icons.notifications,
                  color: _selectedIndex == 2 ? Colors.white : Colors.grey,
                ),
                onPressed: () => _onItemTapped(2),
              ),
              IconButton(
                icon: Icon(
                  Icons.person,
                  color: _selectedIndex == 3 ? Colors.white : Colors.grey,
                ),
                onPressed: () => _onItemTapped(3),
              ),
              IconButton(
                icon: Icon(
                  Icons.more_horiz,
                  color: _selectedIndex == 4 ? Colors.white : Colors.grey,
                ),
                onPressed: () => _onItemTapped(4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.lightBlueAccent),
      title: Text(
        title,
        style: TextStyle(color: Colors.white),
      ),
      trailing: Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
      onTap: () {
        print('$title list item tapped');
        // Navigation logic for each item
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 28),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}