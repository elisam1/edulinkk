import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/language_cubit.dart';

/// App translations for EduLink
/// Supports English, French, and Akan (Twi)
class AppStrings {
  // English translations
  static const Map<String, String> en = {
    // General
    'app_name': 'EduLink',
    'welcome': 'Welcome',
    'hello': 'Hello',
    'good_morning': 'Good morning!',
    'good_afternoon': 'Good afternoon!',
    'good_evening': 'Good evening!',
    'loading': 'Loading...',
    'save': 'Save',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'edit': 'Edit',
    'submit': 'Submit',
    'confirm': 'Confirm',
    'back': 'Back',
    'next': 'Next',
    'done': 'Done',
    'search': 'Search',
    'settings': 'Settings',
    'logout': 'Log Out',
    'profile': 'Profile',

    // Auth
    'login': 'Login',
    'sign_in': 'Sign In',
    'sign_up': 'Sign Up',
    'email': 'Email',
    'password': 'Password',
    'forgot_password': 'Forgot Password?',
    'remember_me': 'Remember me',

    // Dashboard
    'dashboard': 'Dashboard',
    'home': 'Home',
    'my_classes': 'My Classes',
    'students': 'Students',
    'teachers': 'Teachers',
    'parents': 'Parents',

    // Attendance
    'attendance': 'Attendance',
    'mark_attendance': 'Mark Attendance',
    'present': 'Present',
    'absent': 'Absent',
    'late': 'Late',
    'excused': 'Excused',
    'today_summary': "Today's Summary",
    'attendance_submitted': 'Attendance submitted successfully!',

    // Library
    'library': 'Library',
    'digital_library': 'Digital Library',
    'browse_library': 'Browse Library',
    'books': 'Books',
    'search_books': 'Search books, subjects...',
    'categories': 'Categories',
    'available_offline': 'Available Offline',

    // Schedule
    'schedule': 'Schedule',
    'timetable': 'Timetable',
    'view_schedule': 'View Schedule',
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',

    // Report Card
    'report_card': 'Report Card',
    'grades': 'Grades',
    'view_report_card': 'View Report Card',
    'overall_performance': 'Overall Performance',
    'average': 'Average',
    'position': 'Position',
    'subject_grades': 'Subject Grades',
    'behavior_conduct': 'Behavior & Conduct',
    'teacher_comment': "Teacher's Comment",
    'download_report': 'Download Report Card',

    // Messages
    'messages': 'Messages',
    'inbox': 'Inbox',
    'sent': 'Sent',
    'compose': 'Compose',
    'new_message': 'New Message',
    'message_teacher': 'Message Teacher',
    'message_parents': 'Message Parents',

    // Quiz
    'quizzes': 'Quizzes',
    'quiz': 'Quiz',
    'create_quiz': 'Create Quiz',
    'take_quiz': 'Take Quiz',
    'active_quizzes': 'Active Quizzes',
    'competitions': 'Competitions',

    // Settings
    'account': 'Account',
    'app_settings': 'App Settings',
    'language': 'Language',
    'theme': 'Theme',
    'light': 'Light',
    'dark': 'Dark',
    'system_default': 'System Default',
    'notifications': 'Notifications',
    'offline_data': 'Offline Data',
    'help_center': 'Help Center',
    'about': 'About',
    'change_password': 'Change Password',

    // Roles
    'teacher': 'Teacher',
    'student': 'Student',
    'parent': 'Parent',
    'school_admin': 'School Administrator',
    'district_officer': 'District Officer',
    'super_admin': 'Super Administrator',

    // Subjects
    'mathematics': 'Mathematics',
    'science': 'Science',
    'english': 'English',
    'social_studies': 'Social Studies',
    'creative_arts': 'Creative Arts',
    'physical_education': 'Physical Education',
    'history': 'History',
    'geography': 'Geography',
  };

  // French translations
  static const Map<String, String> fr = {
    // General
    'app_name': 'EduLink',
    'welcome': 'Bienvenue',
    'hello': 'Bonjour',
    'good_morning': 'Bonjour!',
    'good_afternoon': 'Bon après-midi!',
    'good_evening': 'Bonsoir!',
    'loading': 'Chargement...',
    'save': 'Enregistrer',
    'cancel': 'Annuler',
    'delete': 'Supprimer',
    'edit': 'Modifier',
    'submit': 'Soumettre',
    'confirm': 'Confirmer',
    'back': 'Retour',
    'next': 'Suivant',
    'done': 'Terminé',
    'search': 'Rechercher',
    'settings': 'Paramètres',
    'logout': 'Déconnexion',
    'profile': 'Profil',

    // Auth
    'login': 'Connexion',
    'sign_in': 'Se connecter',
    'sign_up': "S'inscrire",
    'email': 'E-mail',
    'password': 'Mot de passe',
    'forgot_password': 'Mot de passe oublié?',
    'remember_me': 'Se souvenir de moi',

    // Dashboard
    'dashboard': 'Tableau de bord',
    'home': 'Accueil',
    'my_classes': 'Mes classes',
    'students': 'Élèves',
    'teachers': 'Enseignants',
    'parents': 'Parents',

    // Attendance
    'attendance': 'Présence',
    'mark_attendance': 'Marquer la présence',
    'present': 'Présent',
    'absent': 'Absent',
    'late': 'En retard',
    'excused': 'Excusé',
    'today_summary': "Résumé du jour",
    'attendance_submitted': 'Présence soumise avec succès!',

    // Library
    'library': 'Bibliothèque',
    'digital_library': 'Bibliothèque numérique',
    'browse_library': 'Parcourir la bibliothèque',
    'books': 'Livres',
    'search_books': 'Rechercher des livres, matières...',
    'categories': 'Catégories',
    'available_offline': 'Disponible hors ligne',

    // Schedule
    'schedule': 'Emploi du temps',
    'timetable': 'Horaire',
    'view_schedule': "Voir l'emploi du temps",
    'monday': 'Lundi',
    'tuesday': 'Mardi',
    'wednesday': 'Mercredi',
    'thursday': 'Jeudi',
    'friday': 'Vendredi',
    'saturday': 'Samedi',
    'sunday': 'Dimanche',

    // Report Card
    'report_card': 'Bulletin scolaire',
    'grades': 'Notes',
    'view_report_card': 'Voir le bulletin',
    'overall_performance': 'Performance globale',
    'average': 'Moyenne',
    'position': 'Position',
    'subject_grades': 'Notes par matière',
    'behavior_conduct': 'Comportement et conduite',
    'teacher_comment': "Commentaire de l'enseignant",
    'download_report': 'Télécharger le bulletin',

    // Messages
    'messages': 'Messages',
    'inbox': 'Boîte de réception',
    'sent': 'Envoyés',
    'compose': 'Rédiger',
    'new_message': 'Nouveau message',
    'message_teacher': "Envoyer un message à l'enseignant",
    'message_parents': 'Envoyer un message aux parents',

    // Quiz
    'quizzes': 'Quiz',
    'quiz': 'Quiz',
    'create_quiz': 'Créer un quiz',
    'take_quiz': 'Passer un quiz',
    'active_quizzes': 'Quiz actifs',
    'competitions': 'Compétitions',

    // Settings
    'account': 'Compte',
    'app_settings': "Paramètres de l'application",
    'language': 'Langue',
    'theme': 'Thème',
    'light': 'Clair',
    'dark': 'Sombre',
    'system_default': 'Par défaut du système',
    'notifications': 'Notifications',
    'offline_data': 'Données hors ligne',
    'help_center': "Centre d'aide",
    'about': 'À propos',
    'change_password': 'Changer le mot de passe',

    // Roles
    'teacher': 'Enseignant',
    'student': 'Élève',
    'parent': 'Parent',
    'school_admin': "Administrateur d'école",
    'district_officer': 'Agent de district',
    'super_admin': 'Super administrateur',

    // Subjects
    'mathematics': 'Mathématiques',
    'science': 'Sciences',
    'english': 'Anglais',
    'social_studies': 'Études sociales',
    'creative_arts': 'Arts créatifs',
    'physical_education': 'Éducation physique',
    'history': 'Histoire',
    'geography': 'Géographie',
  };

  // Akan (Twi) translations
  static const Map<String, String> ak = {
    // General
    'app_name': 'EduLink',
    'welcome': 'Akwaaba',
    'hello': 'Yɛ ma wo akye',
    'good_morning': 'Ma akye!',
    'good_afternoon': 'Ma aha!',
    'good_evening': 'Ma adwo!',
    'loading': 'Ɛreload...',
    'save': 'Sie',
    'cancel': 'Twa mu',
    'delete': 'Popa',
    'edit': 'Sesa',
    'submit': 'Fa ma',
    'confirm': 'Di mu dua',
    'back': 'San',
    'next': 'Nea edi hɔ',
    'done': 'Wie',
    'search': 'Hwehwɛ',
    'settings': 'Nhyehyɛe',
    'logout': 'Fi mu',
    'profile': 'W\'ho nsɛm',

    // Auth
    'login': 'Bɔ din',
    'sign_in': 'Wura mu',
    'sign_up': 'Kyerɛw din',
    'email': 'Email',
    'password': 'Ahintasɛm',
    'forgot_password': 'Woawerɛ w\'ahintasɛm?',
    'remember_me': 'Kae me',

    // Dashboard
    'dashboard': 'Dashboard',
    'home': 'Fie',
    'my_classes': 'Me nkyerɛkyerɛ',
    'students': 'Sukuufoɔ',
    'teachers': 'Akyerɛkyerɛfoɔ',
    'parents': 'Awofoɔ',

    // Attendance
    'attendance': 'Ɛba',
    'mark_attendance': 'Kyerɛw ɛba',
    'present': 'Wɔ hɔ',
    'absent': 'Ɛmmae',
    'late': 'Ɛba kyɛe',
    'excused': 'Wɔama no kwan',
    'today_summary': "Ɛnnɛ nsɛm",
    'attendance_submitted': 'Ɛba akyerɛw no!',

    // Library
    'library': 'Nhoma korabea',
    'digital_library': 'Intanɛt nhoma korabea',
    'browse_library': 'Hwɛ nhoma korabea mu',
    'books': 'Nhoma',
    'search_books': 'Hwehwɛ nhoma...',
    'categories': 'Nkyekyɛmu',
    'available_offline': 'Ɛwɔ hɔ a intanɛt nni hɔ',

    // Schedule
    'schedule': 'Nhyehyɛe',
    'timetable': 'Berɛ nhyehyɛe',
    'view_schedule': 'Hwɛ nhyehyɛe',
    'monday': 'Dwoada',
    'tuesday': 'Benada',
    'wednesday': 'Wukuada',
    'thursday': 'Yawoada',
    'friday': 'Fiada',
    'saturday': 'Memeneda',
    'sunday': 'Kwasiada',

    // Report Card
    'report_card': 'Adesua ho amanneɛ',
    'grades': 'Mpaninbɔ',
    'view_report_card': 'Hwɛ adesua ho amanneɛ',
    'overall_performance': 'Adeyɛ nyinaa',
    'average': 'Ntoatoaso',
    'position': 'Ɔbea',
    'subject_grades': 'Desua biara mpaninbɔ',
    'behavior_conduct': 'Suban',
    'teacher_comment': "Ɔkyerɛkyerɛfoɔ asɛm",
    'download_report': 'Download amanneɛ',

    // Messages
    'messages': 'Nkra',
    'inbox': 'Nkra a ɛbae',
    'sent': 'Nkra a wɔde kɔɔe',
    'compose': 'Kyerɛw',
    'new_message': 'Nkra foforɔ',
    'message_teacher': 'Soma nkra kyerɛ ɔkyerɛkyerɛfoɔ',
    'message_parents': 'Soma nkra kyerɛ awofoɔ',

    // Quiz
    'quizzes': 'Nsɔhwɛ',
    'quiz': 'Nsɔhwɛ',
    'create_quiz': 'Yɛ nsɔhwɛ foforɔ',
    'take_quiz': 'Si nsɔhwɛ ano',
    'active_quizzes': 'Nsɔhwɛ a ɛrekɔ so',
    'competitions': 'Akansi',

    // Settings
    'account': 'W\'akwantu',
    'app_settings': 'App nhyehyɛe',
    'language': 'Kasa',
    'theme': 'Theme',
    'light': 'Hann',
    'dark': 'Sum',
    'system_default': 'System default',
    'notifications': 'Nkra foforo',
    'offline_data': 'Data a ɛwɔ hɔ',
    'help_center': 'Mmoa beae',
    'about': 'Ɛfa ho',
    'change_password': 'Sesa ahintasɛm',

    // Roles
    'teacher': 'Ɔkyerɛkyerɛfoɔ',
    'student': 'Osuafoɔ',
    'parent': 'Ɔwofoɔ',
    'school_admin': 'Sukuu panin',
    'district_officer': 'District soafoɔ',
    'super_admin': 'Super admin',

    // Subjects
    'mathematics': 'Akontabuo',
    'science': 'Nyansahu',
    'english': 'Borɔfo kasa',
    'social_studies': 'Awudie ho nimdeɛ',
    'creative_arts': 'Adwene mu nneɛma',
    'physical_education': 'Apomuden adesua',
    'history': 'Abakɔsɛm',
    'geography': 'Asase ho nimdeɛ',
  };

  /// Get translation for a key based on language code
  static String get(String key, String languageCode) {
    switch (languageCode) {
      case 'fr':
        return fr[key] ?? en[key] ?? key;
      case 'ak':
        return ak[key] ?? en[key] ?? key;
      default:
        return en[key] ?? key;
    }
  }
}

/// Extension to easily access translations from BuildContext
extension AppTranslations on BuildContext {
  /// Get translation for a key using the current app language
  String tr(String key) {
    try {
      final languageState = read<LanguageCubit>().state;
      return AppStrings.get(key, languageState.locale.languageCode);
    } catch (e) {
      // Fallback to English if LanguageCubit is not available
      return AppStrings.get(key, 'en');
    }
  }
}
