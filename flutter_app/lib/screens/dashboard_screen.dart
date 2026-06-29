import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/tournament_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/tournament_card.dart';
import '../widgets/loading_overlay.dart';
import '../theme/app_theme.dart';
import 'create_tournament_screen.dart';
import 'login_screen.dart';

/// Main dashboard screen showing tournaments and user profile
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load tournaments when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TournamentProvider>().loadTournaments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sports Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TournamentProvider>().loadTournaments();
            },
            tooltip: 'Refresh',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<TournamentProvider>(
        builder: (context, tournamentProvider, _) {
          return LoadingOverlay(
            isLoading: tournamentProvider.isLoading,
            child: _buildContent(tournamentProvider),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const CreateTournamentScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Create Tournament'),
        backgroundColor: AppTheme.primaryGreen,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Tournaments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildContent(TournamentProvider tournamentProvider) {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab(tournamentProvider);
      case 1:
        return _buildTournamentsTab(tournamentProvider);
      case 2:
        return _buildProfileTab();
      default:
        return _buildHomeTab(tournamentProvider);
    }
  }

  Widget _buildHomeTab(TournamentProvider tournamentProvider) {
    final upcomingTournaments = tournamentProvider.upcomingTournaments;
    final ongoingTournaments = tournamentProvider.ongoingTournaments;

    return RefreshIndicator(
      onRefresh: () => tournamentProvider.loadTournaments(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: AppGradients.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Card(
                    color: Colors.transparent,
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textLight,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            authProvider.user?.name ?? 'User',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppTheme.textLight.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Ongoing Tournaments
            if (ongoingTournaments.isNotEmpty) ...[
              const Text(
                'Ongoing Tournaments',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...ongoingTournaments.take(3).map((tournament) => TournamentCard(
                    tournament: tournament,
                    onRegister: () => _handleRegisterTournament(tournament.id),
                  )),
              const SizedBox(height: 24),
            ],

            // Upcoming Tournaments
            const Text(
              'Upcoming Tournaments',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (upcomingTournaments.isEmpty)
              EmptyState(
                icon: Icons.event_busy,
                title: 'No Upcoming Tournaments',
                subtitle: 'Be the first to create a tournament!',
                action: CustomButton(
                  text: 'Create Tournament',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CreateTournamentScreen(),
                      ),
                    );
                  },
                  width: 200,
                ),
              )
            else
              ...upcomingTournaments.take(5).map((tournament) => TournamentCard(
                    tournament: tournament,
                    onRegister: () => _handleRegisterTournament(tournament.id),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildTournamentsTab(TournamentProvider tournamentProvider) {
    if (tournamentProvider.tournaments.isEmpty) {
      return EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'No Tournaments Yet',
        subtitle: 'Create your first tournament to get started!',
        action: CustomButton(
          text: 'Create Tournament',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreateTournamentScreen(),
              ),
            );
          },
          width: 200,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => tournamentProvider.loadTournaments(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: tournamentProvider.tournaments.length,
        itemBuilder: (context, index) {
          final tournament = tournamentProvider.tournaments[index];
          return TournamentCard(
            tournament: tournament,
            onTap: () {
              // TODO: Navigate to tournament details
            },
            onRegister: () => _handleRegisterTournament(tournament.id),
          );
        },
      ),
    );
  }

  Widget _buildProfileTab() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        if (user == null) {
          return const Center(
            child: Text('User data not available'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Profile Header
              CircleAvatar(
                radius: 50,
                backgroundColor: AppTheme.primaryBlue,
                child: Text(
                  user.name.isNotEmpty ? user.name.substring(0, 1).toUpperCase() : 'U',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textLight,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user.mobileNumber,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              // Profile Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Profile Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        Icons.person,
                        'Name',
                        user.name,
                      ),
                      const Divider(),
                      _buildDetailRow(
                        Icons.phone,
                        'Mobile Number',
                        user.mobileNumber,
                      ),
                      const Divider(),
                      _buildDetailRow(
                        Icons.email,
                        'Email',
                        user.email,
                      ),
                      const Divider(),
                      _buildDetailRow(
                        Icons.badge,
                        'Role',
                        user.role,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button
              CustomButton(
                text: 'Logout',
                onPressed: _handleLogout,
                isDestructive: true,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  Future<void> _handleRegisterTournament(String tournamentId) async {
    final authProvider = context.read<AuthProvider>();
    
    // Check if user is a player
    if (authProvider.user?.role != 'player') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only players can register for tournaments'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Register for Tournament'),
        content: const Text('Are you sure you want to register for this tournament?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Register'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final tournamentProvider = context.read<TournamentProvider>();
      final success = await tournamentProvider.registerForTournament(tournamentId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully registered for tournament!'),
            backgroundColor: AppTheme.success,
          ),
        );
        // Refresh tournaments to update registration status
        await tournamentProvider.loadTournaments();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                tournamentProvider.errorMessage ?? 'Failed to register for tournament'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }
}
