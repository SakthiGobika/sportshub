import 'package:flutter/foundation.dart';
import '../models/tournament.dart';
import '../models/api_response.dart';
import '../models/aisuggestion.dart';
import '../services/tournament_service.dart';

/// Tournament provider for managing tournament state
class TournamentProvider with ChangeNotifier {
  List<Tournament> _tournaments = [];
  Tournament? _selectedTournament;
  List<AISuggestion> _suggestions = [];
  bool _isLoading = false;
  bool _isCreating = false;
  String? _errorMessage;

  List<Tournament> get tournaments => _tournaments;
  Tournament? get selectedTournament => _selectedTournament;
  List<AISuggestion> get suggestions => _suggestions;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  String? get errorMessage => _errorMessage;

  /// Get upcoming tournaments only
  List<Tournament> get upcomingTournaments => _tournaments
      .where((t) => t.isUpcoming)
      .toList();

  /// Get ongoing tournaments only
  List<Tournament> get ongoingTournaments => _tournaments
      .where((t) => t.isOngoing)
      .toList();

  /// Get completed tournaments only
  List<Tournament> get completedTournaments => _tournaments
      .where((t) => t.isCompleted)
      .toList();

  /// Load all tournaments
  Future<bool> loadTournaments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.getTournaments();

      if (response.success && response.data != null) {
        _tournaments = response.data!;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to load tournaments';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load single tournament by ID
  Future<bool> loadTournament(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.getTournament(id);

      if (response.success && response.data != null) {
        _selectedTournament = response.data!;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to load tournament';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Create new tournament
  Future<bool> createTournament(Map<String, dynamic> tournamentData) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.createTournament(tournamentData);

      if (response.success && response.data != null) {
        _tournaments.add(response.data!);
        _selectedTournament = response.data!;
        _isCreating = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to create tournament';
        _isCreating = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isCreating = false;
      notifyListeners();
      return false;
    }
  }

  /// Update existing tournament
  Future<bool> updateTournament(
    String id,
    Map<String, dynamic> tournamentData,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.updateTournament(id, tournamentData);

      if (response.success && response.data != null) {
        final index = _tournaments.indexWhere((t) => t.id == id);
        if (index != -1) {
          _tournaments[index] = response.data!;
        }
        if (_selectedTournament?.id == id) {
          _selectedTournament = response.data!;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to update tournament';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete tournament
  Future<bool> deleteTournament(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.deleteTournament(id);

      if (response.success) {
        _tournaments.removeWhere((t) => t.id == id);
        if (_selectedTournament?.id == id) {
          _selectedTournament = null;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to delete tournament';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register team for tournament
  Future<bool> registerTeam(String tournamentId, String teamName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.registerTeam(tournamentId, teamName);

      if (response.success) {
        // Refresh tournament data
        await loadTournament(tournamentId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to register team';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register user for tournament
  Future<bool> registerForTournament(String tournamentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.registerForTournament(tournamentId);

      if (response.success) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to register for tournament';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load AI suggestions
  Future<bool> loadAISuggestions({String? context, String? type}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await TournamentService.getAISuggestions(
        context: context,
        type: type,
      );

      if (response.success && response.data != null) {
        _suggestions = response.data!;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to load suggestions';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear suggestions
  void clearSuggestions() {
    _suggestions = [];
    notifyListeners();
  }

  /// Set selected tournament
  void setSelectedTournament(Tournament? tournament) {
    _selectedTournament = tournament;
    notifyListeners();
  }
}
