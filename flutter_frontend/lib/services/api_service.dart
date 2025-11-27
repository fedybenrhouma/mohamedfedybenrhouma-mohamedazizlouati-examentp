import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  // IMPORTANT: Change this to your computer's IP address
  // For Android Emulator: use 10.0.2.2
  // For Physical Device: use your computer's IP (get with ipconfig)

  // CHANGE THIS TO YOUR COMPUTER'S IP ADDRESS!
  // Run "ipconfig" in terminal to find your IPv4 address
  static const String baseUrl = "http://localhost:8084"; // ← CHANGE THIS!

  // For Android Emulator, use:
  // static const String baseUrl = "http://10.0.2.2:8084";

  // Register new user
  static Future<User> register(String email, String password) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Register Response: ${response.statusCode}');
      print('Register Body: ${response.body}');

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to register: ${response.body}');
      }
    } catch (e) {
      print('Register Error: $e');
      throw Exception('Failed to register: $e');
    }
  }

  // Login user
  static Future<User> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Login Response: ${response.statusCode}');
      print('Login Body: ${response.body}');

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Invalid credentials');
      }
    } catch (e) {
      print('Login Error: $e');
      throw Exception('Failed to login: $e');
    }
  }

  // Get all departments
  static Future<List<dynamic>> getDepartements() async {
    final url = Uri.parse('$baseUrl/api/departements');

    try {
      final response = await http.get(url);

      print('Departements Response: ${response.statusCode}');
      print('Departements Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // If it's already a list, return it directly
        if (data is List) {
          return data;
        }

        // Otherwise, handle _embedded format (Spring Data REST)
        if (data is Map && data.containsKey('_embedded')) {
          final embedded = data['_embedded'];
          if (embedded is Map) {
            // Try to find the collection
            for (var key in embedded.keys) {
              if (embedded[key] is List) {
                return embedded[key] as List;
              }
            }
          }
        }

        // If still can't find data, throw error
        throw Exception('Unexpected response format: $data');
      } else {
        throw Exception('Failed to load departments: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading departments: $e');
      rethrow;
    }
  }

  // Get classes by department
  static Future<List<dynamic>> getClassesByDepartement(int deptId) async {
    final url = Uri.parse('$baseUrl/api/classes/departement/$deptId');

    try {
      final response = await http.get(url);

      print('Classes Response: ${response.statusCode}');
      print('Classes Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          return data;
        }

        if (data is Map && data.containsKey('_embedded')) {
          final embedded = data['_embedded'];
          if (embedded is Map) {
            for (var key in embedded.keys) {
              if (embedded[key] is List) {
                return embedded[key] as List;
              }
            }
          }
        }

        throw Exception('Unexpected response format: $data');
      } else {
        throw Exception('Failed to load classes: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading classes: $e');
      rethrow;
    }
  }

  // Get students by class
  static Future<List<dynamic>> getEtudiantsByClasse(int classeId) async {
    final url = Uri.parse('$baseUrl/api/etudiants/classe/$classeId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body) as List;
      } else {
        throw Exception('Failed to load students');
      }
    } catch (e) {
      print('Error loading students: $e');
      throw Exception('Failed to load students: $e');
    }
  }

  // Get all subjects
  static Future<List<dynamic>> getMatieres() async {
    final url = Uri.parse('$baseUrl/api/matieres');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body) as List;
      } else {
        throw Exception('Failed to load subjects');
      }
    } catch (e) {
      print('Error loading subjects: $e');
      throw Exception('Failed to load subjects: $e');
    }
  }

  // Get absences by student
  static Future<List<dynamic>> getAbsencesByEtudiant(int nce) async {
    final url = Uri.parse('$baseUrl/api/absences/etudiant/$nce');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body) as List;
      } else {
        throw Exception('Failed to load absences');
      }
    } catch (e) {
      print('Error loading absences: $e');
      throw Exception('Failed to load absences: $e');
    }
  }

  // Create absence
  static Future<dynamic> createAbsence(Map<String, dynamic> absence) async {
    final url = Uri.parse('$baseUrl/api/absences');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(absence),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to create absence');
      }
    } catch (e) {
      print('Error creating absence: $e');
      throw Exception('Failed to create absence: $e');
    }
  }

  // Update absence
  static Future<dynamic> updateAbsence(
      int id, Map<String, dynamic> absence) async {
    final url = Uri.parse('$baseUrl/api/absences/$id');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(absence),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update absence');
      }
    } catch (e) {
      print('Error updating absence: $e');
      throw Exception('Failed to update absence: $e');
    }
  }

  // Delete absence
  static Future<void> deleteAbsence(int id) async {
    final url = Uri.parse('$baseUrl/api/absences/$id');

    try {
      final response = await http.delete(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to delete absence');
      }
    } catch (e) {
      print('Error deleting absence: $e');
      throw Exception('Failed to delete absence: $e');
    }
  }

  // Get absence statistics
  static Future<Map<String, dynamic>> getAbsenceStatistics(int nce) async {
    final url = Uri.parse('$baseUrl/api/absences/statistics/$nce');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load statistics');
      }
    } catch (e) {
      print('Error loading statistics: $e');
      throw Exception('Failed to load statistics: $e');
    }
  }

  // Get all students
  static Future<List<dynamic>> getAllEtudiants() async {
    final url = Uri.parse('$baseUrl/api/etudiants');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          return data;
        }

        if (data is Map && data.containsKey('_embedded')) {
          final embedded = data['_embedded'];
          if (embedded is Map) {
            for (var key in embedded.keys) {
              if (embedded[key] is List) {
                return embedded[key] as List;
              }
            }
          }
        }

        throw Exception('Unexpected response format: $data');
      } else {
        throw Exception('Failed to load students');
      }
    } catch (e) {
      print('Error loading students: $e');
      throw Exception('Failed to load students: $e');
    }
  }

  // Get all classes
  static Future<List<dynamic>> getAllClasses() async {
    final url = Uri.parse('$baseUrl/api/classes');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          return data;
        }

        if (data is Map && data.containsKey('_embedded')) {
          final embedded = data['_embedded'];
          if (embedded is Map) {
            for (var key in embedded.keys) {
              if (embedded[key] is List) {
                return embedded[key] as List;
              }
            }
          }
        }

        throw Exception('Unexpected response format: $data');
      } else {
        throw Exception('Failed to load classes');
      }
    } catch (e) {
      print('Error loading classes: $e');
      throw Exception('Failed to load classes: $e');
    }
  }

  // Get absences by class, subject, and date (Question 7)
  static Future<Map<String, dynamic>> getAbsencesByClasseAndMatiere(
      int codClass, int codMat, String date) async {
    final url = Uri.parse(
        '$baseUrl/api/absences/class/$codClass/matiere/$codMat?date=$date');
    
    try {
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load absences');
      }
    } catch (e) {
      print('Error loading absences: $e');
      throw Exception('Failed to load absences: $e');
    }
  }

  // Get total absences by class and subject (all dates)
  static Future<Map<String, dynamic>> getTotalAbsencesByClasseAndMatiere(
      int codClass, int codMat) async {
    final url = Uri.parse(
        '$baseUrl/api/absences/class/$codClass/matiere/$codMat/total');
    
    try {
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load absences');
      }
    } catch (e) {
      print('Error loading absences: $e');
      throw Exception('Failed to load absences: $e');
    }
  }
}