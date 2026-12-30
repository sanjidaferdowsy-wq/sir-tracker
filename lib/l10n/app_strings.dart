import '../models/sir_request.dart';

class AppStrings {
  final bool isBangla;

  const AppStrings(this.isBangla);

  String get appTitle => isBangla ? 'এসআইআর ট্র্যাকার' : 'SIR Tracker';
  String get appSubtitle =>
      isBangla ? 'সার্ভিস • স্টুডেন্ট • সেলস রিকোয়েস্ট' : 'Service • Student • Sales Requests';
  String get languageToggleLabel => isBangla ? 'EN' : 'বাং';

  // Navigation
  String get navHome => isBangla ? 'হোম' : 'Home';
  String get navRequests => isBangla ? 'রিকোয়েস্ট' : 'Requests';
  String get navReports => isBangla ? 'রিপোর্ট' : 'Reports';
  String get navSettings => isBangla ? 'সেটিংস' : 'Settings';

  // Home
  String get greeting => isBangla ? 'স্বাগতম 👋' : 'Welcome back 👋';
  String get overviewTitle => isBangla ? 'আজকের সারসংক্ষেপ' : 'Request Overview';
  String get completionRate => isBangla ? 'সম্পন্নের হার' : 'Completion Rate';
  String get totalRequests => isBangla ? 'মোট রিকোয়েস্ট' : 'Total Requests';
  String get overdueLabel => isBangla ? 'মেয়াদোত্তীর্ণ' : 'Overdue';
  String get byCategory => isBangla ? 'ক্যাটাগরি অনুযায়ী' : 'By Category';
  String get recentRequests => isBangla ? 'সাম্প্রতিক রিকোয়েস্ট' : 'Recent Requests';
  String get viewAll => isBangla ? 'সব দেখুন' : 'View All';
  String get newRequest => isBangla ? 'নতুন রিকোয়েস্ট' : 'New Request';

  // Types
  String get all => isBangla ? 'সব' : 'All';
  String typeLabel(SirType type) {
    switch (type) {
      case SirType.service:
        return isBangla ? 'সার্ভিস' : 'Service';
      case SirType.student:
        return isBangla ? 'স্টুডেন্ট' : 'Student';
      case SirType.sales:
        return isBangla ? 'সেলস' : 'Sales';
    }
  }

  // Status
  String statusLabel(SirStatus status) {
    switch (status) {
      case SirStatus.pending:
        return isBangla ? 'অপেক্ষমাণ' : 'Pending';
      case SirStatus.inProgress:
        return isBangla ? 'চলমান' : 'In Progress';
      case SirStatus.onHold:
        return isBangla ? 'স্থগিত' : 'On Hold';
      case SirStatus.resolved:
        return isBangla ? 'সম্পন্ন' : 'Resolved';
    }
  }

  // Priority
  String priorityLabel(SirPriority priority) {
    switch (priority) {
      case SirPriority.low:
        return isBangla ? 'সাধারণ' : 'Low';
      case SirPriority.medium:
        return isBangla ? 'মাঝারি' : 'Medium';
      case SirPriority.high:
        return isBangla ? 'জরুরি' : 'High';
    }
  }

  // Requests List
  String get searchHint =>
      isBangla ? 'আইডি, শিরোনাম, নাম বা ফোন খুঁজুন...' : 'Search ID, title, name, or phone...';
  String get filterStatus => isBangla ? 'স্ট্যাটাস' : 'Status';
  String get filterPriority => isBangla ? 'অগ্রাধিকার' : 'Priority';
  String get sortNewest => isBangla ? 'নতুন আগে' : 'Newest';
  String get sortDueSoon => isBangla ? 'তারিখ অনুযায়ী' : 'Due Date';
  String get sortPriority => isBangla ? 'অগ্রাধিকার অনুযায়ী' : 'Priority';
  String get clearFilters => isBangla ? 'ফিল্টার রিসেট' : 'Clear Filters';
  String get noRequestsTitle => isBangla ? 'কোনো রিকোয়েস্ট পাওয়া যায়নি' : 'No requests found';
  String get noRequestsSubtitle => isBangla
      ? 'নতুন রিকোয়েস্ট যোগ করতে নিচের + বাটনে ট্যাপ করুন।'
      : 'Tap the + button below to create your first SIR request.';

  // Form
  String get createRequestTitle => isBangla ? 'নতুন এসআইআর তৈরি করুন' : 'Create SIR Request';
  String get editRequestTitle => isBangla ? 'রিকোয়েস্ট সম্পাদনা করুন' : 'Edit Request';
  String get requestId => isBangla ? 'রিকোয়েস্ট আইডি' : 'Request ID';
  String get categoryLabel => isBangla ? 'রিকোয়েস্টের ধরন' : 'Request Type';
  String get titleLabel => isBangla ? 'শিরোনাম *' : 'Title *';
  String get titleHint => isBangla ? 'যেমন: ওয়াইফাই সংযোগ সমস্যা' : 'e.g., Network connection issue';
  String get requesterNameLabel => isBangla ? 'আবেদনকারীর নাম *' : 'Requester Name *';
  String get requesterNameHint => isBangla ? 'পূর্ণ নাম লিখুন' : 'Enter full name';
  String get phoneLabel => isBangla ? 'মোবাইল / যোগাযোগ *' : 'Phone / Contact *';
  String get phoneHint => isBangla ? 'যেমন: 017XXXXXXXX' : 'e.g., 017XXXXXXXX';
  String get emailOrRefLabel => isBangla ? 'ইমেইল / রেফারেন্স' : 'Email / Reference';
  String get emailOrRefHint => isBangla ? 'ঐচ্ছিক (ইমেইল বা রোল/ইনভয়েস)' : 'Optional (email, roll, or invoice)';
  String get assignedToLabel => isBangla ? 'দায়িত্বপ্রাপ্ত ব্যক্তি' : 'Assigned To';
  String get assignedToHint => isBangla ? 'ঐচ্ছিক' : 'Optional';
  String get descriptionLabel => isBangla ? 'বিস্তারিত বিবরণ' : 'Description / Details';
  String get descriptionHint =>
      isBangla ? 'সমস্যা বা চাহিদার বিস্তারিত লিখুন...' : 'Describe the request or issue in detail...';
  String get dueDateLabel => isBangla ? 'শেষ তারিখ (Due Date)' : 'Due Date';
  String get pickDate => isBangla ? 'তারিখ নির্বাচন করুন' : 'Pick a date';
  String get saveRequest => isBangla ? 'সংরক্ষণ করুন' : 'Save Request';
  String get updateRequest => isBangla ? 'আপডেট করুন' : 'Update Request';
  String get requiredFieldError => isBangla ? 'এই ঘরটি পূরণ করা আবশ্যক' : 'This field is required';
  String get savedSnack => isBangla ? 'রিকোয়েস্ট সংরক্ষিত হয়েছে' : 'Request saved successfully';
  String get updatedSnack => isBangla ? 'রিকোয়েস্ট আপডেট হয়েছে' : 'Request updated successfully';

  // Detail
  String get detailTitle => isBangla ? 'রিকোয়েস্ট বিস্তারিত' : 'Request Details';
  String get quickStatusUpdate => isBangla ? 'দ্রুত স্ট্যাটাস পরিবর্তন' : 'Quick Status Update';
  String get contactInfo => isBangla ? 'যোগাযোগের তথ্য' : 'Contact Information';
  String get timelineTitle => isBangla ? 'অ্যাক্টিভিটি ও নোট' : 'Activity & Notes';
  String get addNoteHint => isBangla ? 'ফলো-আপ নোট লিখুন...' : 'Add a follow-up note...';
  String get addNoteButton => isBangla ? 'যোগ করুন' : 'Post';
  String get noNotesYet => isBangla ? 'এখনো কোনো নোট নেই।' : 'No activity notes yet.';
  String get copiedSnack => isBangla ? 'ক্লিপবোর্ডে কপি হয়েছে' : 'Copied to clipboard';
  String get deleteTitle => isBangla ? 'রিকোয়েস্ট মুছে ফেলবেন?' : 'Delete Request?';
  String get deleteConfirm => isBangla
      ? 'এই রিকোয়েস্টটি স্থায়ীভাবে মুছে যাবে। আপনি কি নিশ্চিত?'
      : 'This request will be permanently deleted. Are you sure?';
  String get cancel => isBangla ? 'বাতিল' : 'Cancel';
  String get delete => isBangla ? 'মুছে ফেলুন' : 'Delete';
  String get deletedSnack => isBangla ? 'রিকোয়েস্ট মুছে ফেলা হয়েছে' : 'Request deleted';
  String get createdOn => isBangla ? 'তৈরির তারিখ' : 'Created';
  String get lastUpdated => isBangla ? 'সর্বশেষ আপডেট' : 'Updated';

  // Reports
  String get reportsTitle => isBangla ? 'বিশ্লেষণ ও রিপোর্ট' : 'Analytics & Reports';
  String get statusBreakdown => isBangla ? 'স্ট্যাটাস অনুযায়ী বিশ্লেষণ' : 'Status Breakdown';
  String get categoryBreakdown => isBangla ? 'ক্যাটাগরি অনুযায়ী বিশ্লেষণ' : 'Category Breakdown';
  String get priorityBreakdown => isBangla ? 'অগ্রাধিকার অনুযায়ী বিশ্লেষণ' : 'Priority Breakdown';
  String get copyReportSummary => isBangla ? 'রিপোর্ট সামারি কপি করুন' : 'Copy Summary Report';
  String get reportCopied => isBangla ? 'রিপোর্ট সামারি কপি হয়েছে!' : 'Summary report copied!';
  String get activeItems => isBangla ? 'সক্রিয় রিকোয়েস্ট' : 'Active Requests';
  String get resolvedItems => isBangla ? 'সম্পন্ন হয়েছে' : 'Resolved';

  // Settings
  String get settingsTitle => isBangla ? 'সেটিংস' : 'Settings';
  String get preferences => isBangla ? 'পছন্দসমূহ' : 'Preferences';
  String get language => isBangla ? 'ভাষা (Language)' : 'Language';
  String get bangla => 'বাংলা';
  String get english => 'English';
  String get appearance => isBangla ? 'থিম (Appearance)' : 'Appearance';
  String get lightMode => isBangla ? 'লাইট' : 'Light';
  String get darkMode => isBangla ? 'ডার্ক' : 'Dark';
  String get systemMode => isBangla ? 'সিস্টেম' : 'System';
  String get dataManagement => isBangla ? 'ডেটা ব্যবস্থাপনা' : 'Data Management';
  String get exportJson => isBangla ? 'JSON ডেটা কপি করুন' : 'Export Data (JSON)';
  String get exportJsonDesc =>
      isBangla ? 'সব রিকোয়েস্ট ব্যাকআপ হিসেবে ক্লিপবোর্ডে কপি করুন' : 'Copy all records to clipboard as JSON';
  String get loadDemoData => isBangla ? 'ডেমো ডেটা রিস্টোর করুন' : 'Restore Demo Data';
  String get loadDemoDataDesc =>
      isBangla ? 'নমুনা রিকোয়েস্টগুলো আবার যোগ করুন' : 'Reload sample SIR requests';
  String get clearAllData => isBangla ? 'সব ডেটা মুছে ফেলুন' : 'Clear All Data';
  String get clearAllDataDesc =>
      isBangla ? 'সকল সংরক্ষিত রিকোয়েস্ট স্থায়ীভাবে মুছুন' : 'Permanently delete all saved requests';
  String get clearAllConfirm => isBangla
      ? 'আপনি কি সব রিকোয়েস্ট মুছে ফেলতে চান? এটি পূর্বাবস্থায় ফেরানো যাবে না।'
      : 'Are you sure you want to delete all requests? This cannot be undone.';
  String get clearedSnack => isBangla ? 'সব ডেটা মুছে ফেলা হয়েছে' : 'All data cleared';
  String get demoRestoredSnack => isBangla ? 'ডেমো ডেটা যোগ হয়েছে' : 'Demo data restored';
  String get aboutApp => isBangla ? 'অ্যাপ সম্পর্কে' : 'About App';
  String get version => isBangla ? 'ভার্সন ১.০.০ • অফলাইন স্টোরেজ সক্রিয়' : 'Version 1.0.0 • Local offline storage';
  String get storageNote => isBangla
      ? 'আপনার সকল ডেটা নিরাপদে এই ডিভাইসেই সংরক্ষিত থাকে।'
      : 'All your records are safely stored locally on this device.';

  String formatDate(DateTime dt) {
    const monthsEn = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = monthsEn[dt.month - 1];
    final d = dt.day.toString().padLeft(2, '0');
    return '$d $m ${dt.year}';
  }

  String formatDateTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${formatDate(dt)} • $hour:$min $period';
  }
}
