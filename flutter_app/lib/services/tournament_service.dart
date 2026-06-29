import '../models/api_response.dart';
import '../models/tournament.dart';
import '../models/aisuggestion.dart';
import 'api_service.dart';
import 'auth_service.dart';

/// Tournament service for managing tournament-related API calls
class TournamentService {
  /// Get all tournaments
  static Future<ApiResponse<List<Tournament>>> getTournaments() async {
    try {
      final token = await AuthService.getToken();
      print('Fetching tournaments with token: ${token != null ? "present" : "missing"}');
      final response = await ApiService.get(
        '/tournaments',
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      print('Tournaments response status: ${response.statusCode}');
      print('Tournaments data: $data');
      
      if (response.statusCode == 200) {
        final List<dynamic> tournamentsJson = data is List ? data : (data['tournaments'] ?? []);
        final tournaments = tournamentsJson
            .map((json) => Tournament.fromJson(json))
            .toList();
        print('Loaded ${tournaments.length} tournaments');
        return ApiResponse.success(data: tournaments);
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to fetch tournaments',
          message: data['message'] ?? 'Unable to load tournaments',
        );
      }
    } catch (e) {
      print('Error fetching tournaments: $e');
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Get tournament by ID
  static Future<ApiResponse<Tournament>> getTournament(String id) async {
    try {
      final token = await AuthService.getToken();
      final response = await ApiService.get(
        '/tournaments/$id',
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      
      if (response.statusCode == 200) {
        final tournament = Tournament.fromJson(data);
        return ApiResponse.success(data: tournament);
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to fetch tournament',
          message: data['message'] ?? 'Unable to load tournament',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Create a new tournament
  static Future<ApiResponse<Tournament>> createTournament(
    Map<String, dynamic> tournamentData,
  ) async {
    try {
      final token = await AuthService.getToken();
      final response = await ApiService.post(
        '/tournaments',
        body: tournamentData,
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        final tournament = Tournament.fromJson(data);
        return ApiResponse.success(
          data: tournament,
          message: 'Tournament created successfully',
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to create tournament',
          message: data['message'] ?? 'Unable to create tournament',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Update an existing tournament
  static Future<ApiResponse<Tournament>> updateTournament(
    String id,
    Map<String, dynamic> tournamentData,
  ) async {
    try {
      final token = await AuthService.getToken();
      final response = await ApiService.put(
        '/tournaments/$id',
        body: tournamentData,
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      
      if (response.statusCode == 200) {
        final tournament = Tournament.fromJson(data);
        return ApiResponse.success(
          data: tournament,
          message: 'Tournament updated successfully',
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to update tournament',
          message: data['message'] ?? 'Unable to update tournament',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Delete a tournament
  static Future<ApiResponse<void>> deleteTournament(String id) async {
    try {
      final token = await AuthService.getToken();
      final response = await ApiService.delete(
        '/tournaments/$id',
        token: token,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return ApiResponse.success(message: 'Tournament deleted successfully');
      } else {
        final data = ApiService.parseResponseBody(response);
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to delete tournament',
          message: data['message'] ?? 'Unable to delete tournament',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Register team for tournament
  static Future<ApiResponse<void>> registerTeam(
    String tournamentId,
    String teamName,
  ) async {
    try {
      final token = await AuthService.getToken();
      final response = await ApiService.post(
        '/tournaments/$tournamentId/register',
        body: {'team_name': teamName},
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      
      if (response.statusCode == 200) {
        return ApiResponse.success(message: 'Team registered successfully');
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to register team',
          message: data['message'] ?? 'Unable to register team',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Register user for tournament
  static Future<ApiResponse<void>> registerForTournament(
    String tournamentId,
  ) async {
    try {
      final token = await AuthService.getToken();
      print('Registering for tournament $tournamentId with token: ${token != null ? "present" : "missing"}');
      final response = await ApiService.post(
        '/tournaments/$tournamentId/register',
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      print('Registration response status: ${response.statusCode}');
      print('Registration data: $data');
      
      if (response.statusCode == 200) {
        return ApiResponse.success(message: data['message'] ?? 'Successfully registered for tournament');
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to register for tournament',
          message: data['message'] ?? 'Unable to register',
        );
      }
    } catch (e) {
      print('Error registering for tournament: $e');
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Get AI-powered suggestions for tournament creation
  static Future<ApiResponse<List<AISuggestion>>> getAISuggestions({
    String? context,
    String? type,
  }) async {
    try {
      final token = await AuthService.getToken();
      final queryParams = <String, String>{};
      if (context != null) queryParams['context'] = context;
      if (type != null) queryParams['type'] = type;

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${e.value}')
          .join('&');
      
      final response = await ApiService.get(
        '/api/ai/suggestions?$queryString',
        token: token,
      );

      final data = ApiService.parseResponseBody(response);
      
      if (response.statusCode == 200) {
        final List<dynamic> suggestionsJson = data is List ? data : (data['suggestions'] ?? []);
        final suggestions = suggestionsJson
            .map((json) => AISuggestion.fromJson(json))
            .toList();
        return ApiResponse.success(data: suggestions);
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to get suggestions',
          message: data['message'] ?? 'Unable to load AI suggestions',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }
}
