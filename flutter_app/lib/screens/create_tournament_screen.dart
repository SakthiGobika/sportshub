import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/tournament_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_overlay.dart';
import '../theme/app_theme.dart';

/// Tournament creation screen with form validation and AI suggestions
class CreateTournamentScreen extends StatefulWidget {
  const CreateTournamentScreen({super.key});

  @override
  State<CreateTournamentScreen> createState() => _CreateTournamentScreenState();
}

class _CreateTournamentScreenState extends State<CreateTournamentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _maxTeamsController = TextEditingController();
  final _teamSizeController = TextEditingController();
  final _locationController = TextEditingController();
  
  DateTime? _startDate;
  DateTime? _endDate;
  String? _sportType;
  List<String> _aiSuggestions = [];

  final List<String> _sportOptions = [
    'Football',
    'Basketball',
    'Cricket',
    'Tennis',
    'Volleyball',
    'Badminton',
    'Hockey',
    'Baseball',
    'Rugby',
    'Table Tennis',
    'Golf',
    'Swimming',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _maxTeamsController.dispose();
    _teamSizeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate() async {
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select start date first'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate!.add(const Duration(days: 1)),
      firstDate: _startDate!,
      lastDate: _startDate!.add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _loadAISuggestions() async {
    final tournamentProvider = context.read<TournamentProvider>();
    final success = await tournamentProvider.loadAISuggestions(
      context: _sportType ?? 'general',
      type: 'tournament_name',
    );

    if (success && mounted) {
      setState(() {
        _aiSuggestions = tournamentProvider.suggestions
            .map((s) => s.suggestion as String)
            .toList();
      });
    }
  }

  Future<void> _handleCreateTournament() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final tournamentProvider = context.read<TournamentProvider>();

      // Set start time to 9:00 AM
      final startDateTime = DateTime(
        _startDate!.year,
        _startDate!.month,
        _startDate!.day,
        9,
        0,
      );

      final endDateTime = _endDate != null
          ? DateTime(
              _endDate!.year,
              _endDate!.month,
              _endDate!.day,
              18,
              0,
            )
          : null;

      final tournamentData = {
        'name': _nameController.text.trim(),
        'sport_type': _sportType,
        'start_date': startDateTime.toIso8601String(),
        'end_date': endDateTime?.toIso8601String(),
        'max_teams': int.parse(_maxTeamsController.text),
        'team_size': int.parse(_teamSizeController.text),
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'created_by': authProvider.user?.id,
      };

      final success = await tournamentProvider.createTournament(tournamentData);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tournament created successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                tournamentProvider.errorMessage ?? 'Failed to create tournament'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final authProvider = context.watch<AuthProvider>();

    // Check if user is a host
    if (authProvider.user?.role != 'host') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Create Tournament'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Host Access Required',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Only hosts can create tournaments.',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Text(
                  'Your current role: ${authProvider.user?.role ?? 'user'}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Tournament'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: _loadAISuggestions,
            tooltip: 'Get AI Suggestions',
          ),
        ],
      ),
      body: Consumer<TournamentProvider>(
        builder: (context, tournamentProvider, _) {
          return LoadingOverlay(
            isLoading: tournamentProvider.isCreating,
            message: 'Creating tournament...',
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // AI Suggestions
                    if (_aiSuggestions.isNotEmpty) ...[
                      Card(
                        color: AppTheme.primaryBlue.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.auto_awesome,
                                      size: 16, color: AppTheme.primaryBlue),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'AI Suggestions',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ..._aiSuggestions.map((suggestion) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: InkWell(
                                      onTap: () {
                                        _nameController.text = suggestion;
                                        setState(() {
                                          _aiSuggestions = [];
                                        });
                                      },
                                      child: Text(
                                        '• $suggestion',
                                        style: const TextStyle(
                                          color: AppTheme.primaryBlue,
                                          decoration:
                                              TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Tournament Name
                    CustomTextField(
                      label: 'Tournament Name',
                      hint: 'Enter tournament name',
                      controller: _nameController,
                      prefixIcon: Icons.emoji_events,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter tournament name';
                        }
                        if (value.length < 3) {
                          return 'Name must be at least 3 characters';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Sport Type
                    CustomDropdownField<String>(
                      label: 'Sport Type',
                      hint: 'Select sport type',
                      value: _sportType,
                      items: _sportOptions
                          .map((sport) => DropdownMenuItem(
                                value: sport,
                                child: Text(sport),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _sportType = value;
                        });
                     },
                      prefixIcon: Icons.sports,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select sport type';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Start Date
                    InkWell(
                      onTap: _selectStartDate,
                      child: CustomTextField(
                        label: 'Start Date',
                        hint: 'Select start date',
                        controller: TextEditingController(
                          text: _startDate != null
                              ? dateFormat.format(_startDate!)
                              : '',
                        ),
                        prefixIcon: Icons.calendar_today,
                        enabled: false,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // End Date (Optional)
                    InkWell(
                      onTap: _selectEndDate,
                      child: CustomTextField(
                        label: 'End Date (Optional)',
                        hint: 'Select end date',
                        controller: TextEditingController(
                          text: _endDate != null
                              ? dateFormat.format(_endDate!)
                              : '',
                        ),
                        prefixIcon: Icons.event,
                        enabled: false,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Max Teams
                    CustomTextField(
                      label: 'Maximum Teams',
                      hint: 'Enter maximum number of teams',
                      controller: _maxTeamsController,
                      isNumber: true,
                      prefixIcon: Icons.groups,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter maximum teams';
                        }
                        final teams = int.tryParse(value);
                        if (teams == null || teams < 2) {
                          return 'Must be at least 2 teams';
                        }
                        if (teams > 64) {
                          return 'Maximum 64 teams allowed';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Team Size
                    CustomTextField(
                      label: 'Team Size',
                      hint: 'Enter number of players per team',
                      controller: _teamSizeController,
                      isNumber: true,
                      prefixIcon: Icons.people,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter team size';
                        }
                        final size = int.tryParse(value);
                        if (size == null || size < 1) {
                          return 'Must be at least 1 player';
                        }
                        if (size > 20) {
                          return 'Maximum 20 players per team';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Location
                    CustomTextField(
                      label: 'Location (Optional)',
                      hint: 'Enter tournament location',
                      controller: _locationController,
                      prefixIcon: Icons.location_on,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    CustomTextField(
                      label: 'Description',
                      hint: 'Enter tournament description',
                      controller: _descriptionController,
                      isMultiline: true,
                      maxLines: 4,
                      prefixIcon: Icons.description,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter description';
                        }
                        if (value.length < 10) {
                          return 'Description must be at least 10 characters';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.newline,
                    ),
                    const SizedBox(height: 24),

                    // Create Button
                    CustomButton(
                      text: 'Create Tournament',
                      onPressed: _handleCreateTournament,
                      isSecondary: true,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
