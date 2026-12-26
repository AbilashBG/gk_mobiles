class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;

  bool get _tamil => languageCode == 'ta';

  String get appName => _tamil ? 'ஜி.கே. மொபைல் கடை' : 'GK Mobile Shop';
  String get dashboard => _tamil ? 'முகப்பு' : 'Dashboard';
  String get transactions => _tamil ? 'பரிவர்த்தனைகள்' : 'Transactions';
  String get settings => _tamil ? 'அமைப்புகள்' : 'Settings';
  String get todayOverview => _tamil ? 'இன்றைய கணக்கு' : "Today's overview";
  String get sales => _tamil ? 'விற்பனை' : 'Sales';
  String get expenses => _tamil ? 'செலவுகள்' : 'Expenses';
  String get netProfit => _tamil ? 'நிகர லாபம்' : 'Net profit';
  String get netLoss => _tamil ? 'நிகர நஷ்டம்' : 'Net loss';
  String get services => _tamil ? 'சேவை வருமானம்' : 'Service income';
  String get products => _tamil ? 'பொருள் விற்பனை' : 'Product sales';
  String get thisMonth => _tamil ? 'இந்த மாதம்' : 'This month';
  String get thisWeek => _tamil ? 'இந்த வாரம்' : 'This week';
  String get pendingServices =>
      _tamil ? 'நிலுவை சேவைத் தொகை' : 'Pending service payments';
  String get unitsSold => _tamil ? 'விற்ற பொருட்கள்' : 'Products sold';
  String get recentActivity =>
      _tamil ? 'சமீபத்திய பதிவுகள்' : 'Recent activity';
  String get addSale => _tamil ? 'விற்பனை சேர்' : 'Add sale';
  String get addExpense => _tamil ? 'செலவு சேர்' : 'Add expense';
  String get edit => _tamil ? 'திருத்து' : 'Edit';
  String get delete => _tamil ? 'நீக்கு' : 'Delete';
  String get cancel => _tamil ? 'ரத்து' : 'Cancel';
  String get save => _tamil ? 'சேமி' : 'Save';
  String get name => _tamil ? 'பொருள் / விவரம்' : 'Item / title';
  String get category => _tamil ? 'வகை' : 'Category';
  String get description => _tamil ? 'விளக்கம்' : 'Description';
  String get quantity => _tamil ? 'அளவு' : 'Quantity';
  String get costPrice =>
      _tamil ? 'கொள்முதல் விலை (ஒன்றுக்கு)' : 'Purchase cost (each)';
  String get sellingPrice =>
      _tamil ? 'விற்பனை விலை (ஒன்றுக்கு)' : 'Selling price (each)';
  String get amount => _tamil ? 'தொகை' : 'Amount';
  String get paid =>
      _tamil ? 'பெறப்பட்ட / செலுத்திய தொகை' : 'Amount paid / received';
  String get paymentMethod =>
      _tamil ? 'பணம் செலுத்தும் முறை' : 'Payment method';
  String get notes => _tamil ? 'குறிப்புகள்' : 'Notes';
  String get date => _tamil ? 'தேதி' : 'Date';
  String get product => _tamil ? 'பொருள்' : 'Product';
  String get service => _tamil ? 'சேவை' : 'Service';
  String get cash => _tamil ? 'பணம்' : 'Cash';
  String get upi => 'UPI';
  String get card => _tamil ? 'அட்டை' : 'Card';
  String get other => _tamil ? 'மற்றவை' : 'Other';
  String get language => _tamil ? 'மொழி' : 'Language';
  String get english => 'English';
  String get tamil => 'தமிழ்';
  String get noTransactions => _tamil
      ? 'இன்னும் பதிவுகள் இல்லை. + அழுத்தி தொடங்கவும்.'
      : 'No entries yet. Tap + to get started.';
  String get deleteConfirmation =>
      _tamil ? 'இந்த பதிவை நீக்கவா?' : 'Delete this entry?';
  String get monthlyRevenue => _tamil ? 'மாத வருவாய்' : 'Monthly revenue';
  String get monthlyExpenses => _tamil ? 'மாத செலவுகள்' : 'Monthly expenses';
  String get weeklyProfit =>
      _tamil ? 'வார லாபம் / நஷ்டம்' : 'Weekly profit / loss';
  String get cashReceived => _tamil ? 'பெறப்பட்ட வருமானம்' : 'Cash received';
  String get requiredField => _tamil ? 'கட்டாயம் நிரப்பவும்' : 'Required';
  String get invalidAmount =>
      _tamil ? 'சரியான தொகையை உள்ளிடவும்' : 'Enter a valid amount';
  String get invalidQuantity => _tamil
      ? 'அளவு 0-ஐ விட அதிகமாக இருக்க வேண்டும்'
      : 'Enter a quantity above 0';
  String get amountExceedsTotal => _tamil
      ? 'செலுத்திய தொகை மொத்தத்தை விட அதிகமாக இருக்கக்கூடாது'
      : 'Paid amount cannot exceed the total';
  String get loadError =>
      _tamil ? 'பதிவுகளை ஏற்ற முடியவில்லை' : 'Unable to load records';
  String get saveError =>
      _tamil ? 'பதிவை சேமிக்க முடியவில்லை' : 'Unable to save entry';
  String get deleteError =>
      _tamil ? 'பதிவை நீக்க முடியவில்லை' : 'Unable to delete';
}
