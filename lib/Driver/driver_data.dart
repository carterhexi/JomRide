class DriverData {
  static List<Map<String, dynamic>> pendingRequests = [
    {
      'customerName': 'Anna',
      'pickup': 'Jalan Bukit Bintang',
      'dropoff': 'KLCC',
      'duration': '12 min',
      'fare': 25.0,
      'phone': '+60 12-345 6789',
      'date': 'Today',
    },
    {
      'customerName': 'Beego',
      'pickup': 'Cheras',
      'dropoff': 'Mid Valley',
      'duration': '15 min',
      'fare': 22.0,
      'phone': '+60 11-888 1234',
      'date': 'Today',
    },
  ];

  static Map<String, dynamic>? activeTrip;

  static List<Map<String, dynamic>> history = [
    {
      'customerName': 'Ali',
      'pickup': 'Ampang',
      'dropoff': 'Desa Park City',
      'duration': '20 min',
      'fare': 25.0,
      'phone': '+60 17-111 2222',
      'status': 'completed',
      'date': 'Yesterday',
    },
    {
      'customerName': 'Sarah',
      'pickup': 'Bukit Damansara',
      'dropoff': 'KLIA',
      'duration': '45 min',
      'fare': 110.0,
      'phone': '+60 19-333 4444',
      'status': 'cancelled',
      'date': 'Yesterday',
    },
  ];

  static double totalEarnings = 25.0;
  static int totalTrips = 1;
  static bool isOnline = true;

  static final Map<String, Map<String, dynamic>> incomeBreakdown = {
    'Daily': {
      'cancellationRate': '5%',
      'totalIncentives': 'RM 40',
      'list': [
        {'label': 'Monday', 'amount': 'RM 150'},
        {'label': 'Tuesday', 'amount': 'RM 220'},
        {'label': 'Wednesday', 'amount': 'RM 180'},
      ],
    },
    'Weekly': {
      'cancellationRate': '4%',
      'totalIncentives': 'RM 180',
      'list': [
        {'label': 'Week 1', 'amount': 'RM 620'},
        {'label': 'Week 2', 'amount': 'RM 540'},
        {'label': 'Week 3', 'amount': 'RM 710'},
        {'label': 'Week 4', 'amount': 'RM 610'},
      ],
    },
    'Monthly': {
      'cancellationRate': '3%',
      'totalIncentives': 'RM 700',
      'list': [
        {'label': 'January', 'amount': 'RM 3120'},
        {'label': 'February', 'amount': 'RM 3280'},
        {'label': 'March', 'amount': 'RM 3450'},
      ],
    },
  };

  static void acceptRequest(Map<String, dynamic> request) {
    pendingRequests.remove(request);
    activeTrip = Map<String, dynamic>.from(request);
  }

  static void rejectRequest(Map<String, dynamic> request) {
    pendingRequests.remove(request);
    history.insert(0, {
      ...request,
      'status': 'cancelled',
      'date': 'Today',
    });
  }

  static void completeActiveTrip() {
    if (activeTrip == null) return;

    final fare = (activeTrip!['fare'] as num).toDouble();

    history.insert(0, {
      ...activeTrip!,
      'status': 'completed',
      'date': 'Today',
    });

    totalEarnings += fare;
    totalTrips += 1;
    activeTrip = null;
  }

  static String formatCurrency(double value) {
    if (value == value.roundToDouble()) {
      return 'RM ${value.toStringAsFixed(0)}';
    }
    return 'RM ${value.toStringAsFixed(2)}';
  }

  static String formatStatus(String status) {
    if (status.isEmpty) return status;
    return status[0].toUpperCase() + status.substring(1);
  }
}