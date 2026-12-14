import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'auth_dialog.dart';
import 'ai_assistant.dart';
import 'map_screen.dart';


  
Future<void> main({bool isIntegrationTest = false}) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load MapTiler API key during normal app execution.
  // Integration tests do not open the map screen.
  if (!isIntegrationTest) {
    await dotenv.load(fileName: 'assets/.env');
  }

  // Initialize Firebase for Android or Web.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Activate Firebase App Check on Android only.
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: AndroidDebugProvider(),
    );
  }

  runApp(const LumaStayApp());
}


const Color forestGreen = Color(0xFF244C3A);
const Color ivory = Color(0xFFF7F5EF);
const Color gold = Color(0xFFD6A84B);

class LumaStayApp extends StatelessWidget {
  const LumaStayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LUMA STAY',
      theme: ThemeData(
        scaffoldBackgroundColor: ivory,
        colorScheme: ColorScheme.fromSeed(seedColor: forestGreen),
        fontFamily: 'Georgia',
      ),
      home: const HotelHomePage(),
    );
  }
}

class HotelHomePage extends StatelessWidget {
  const HotelHomePage({super.key});

  void openReservation(BuildContext context, String roomName, String price) {
    showDialog(
      context: context,
      builder: (_) => ReservationDialog(roomName: roomName, price: price),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LUMA STAY',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: forestGreen,
                          ),
                        ),
                        Text(
                          'A little escape, a lot of comfort.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => const AuthDialog(),
                        );
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFE5E8DF),
                        padding: const EdgeInsets.all(10),
                      ),
                      icon: const Icon(
                        Icons.person_outline,
                        color: forestGreen,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

const SizedBox(height: 18),

// AI ASSISTANT BUTTON
SizedBox(
  width: double.infinity,
  child: OutlinedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AiAssistantPage(),
        ),
      );
    },
    icon: const Icon(Icons.auto_awesome),
    label: const Text('Ask LUMA AI Assistant'),
    style: OutlinedButton.styleFrom(
      foregroundColor: forestGreen,
      side: const BorderSide(color: forestGreen),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  ),
),

const SizedBox(height: 12),

// MAP BUTTON
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MapScreen(),
        ),
      );
    },
    icon: const Icon(Icons.map_outlined),
    label: const Text('Explore Nearby Hotels'),
    style: ElevatedButton.styleFrom(
      backgroundColor: forestGreen,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  ),
),

const SizedBox(height: 18),

// HERO SECTION

                // HERO SECTION
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      Image.network(
                        'https://images.unsplash.com/photo-1611892440504-42a792e24d32',
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        height: 220,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.7),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      const Positioned(
                        left: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Find your next escape.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Comfort, luxury & unforgettable stays.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Featured Rooms',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: forestGreen,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Curated stays for every kind of traveller.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 18),

                RoomCard(
                  name: 'Deluxe Garden Room',
                  price: 'RM 280',
                  rating: '4.9',
                  image: 'https://images.unsplash.com/photo-1611892440504-42a792e24d32',
                  delay: 0,
                  onBook: () =>
                      openReservation(context, 'Deluxe Garden Room', 'RM 280'),
                ),
                RoomCard(
                  name: 'Premium Suite',
                  price: 'RM 450',
                  rating: '4.8',
                  image: 'https://images.unsplash.com/photo-1617104678098-de229db51175',
                  delay: 200,
                  onBook: () =>
                      openReservation(context, 'Premium Suite', 'RM 450'),
                ),
                RoomCard(
                  name: 'Cozy Standard Room',
                  price: 'RM 180',
                  rating: '4.7',
                  image: 'https://images.unsplash.com/photo-1590490360182-c33d57733427',
                  delay: 400,
                  onBook: () =>
                      openReservation(context, 'Cozy Standard Room', 'RM 180'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// ROOM CARD — FADE + SLIDE + FAVOURITE ANIMATION
// =======================================================

class RoomCard extends StatefulWidget {
  final String name;
  final String price;
  final String rating;
  final String image;
  final int delay;
  final VoidCallback onBook;

  const RoomCard({
    super.key,
    required this.name,
    required this.price,
    required this.rating,
    required this.image,
    required this.delay,
    required this.onBook,
  });

  @override
  State<RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<RoomCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool isFavourite = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void toggleFavourite() {
    setState(() {
      isFavourite = !isFavourite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    child: Image.network(
                      widget.image,
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: toggleFavourite,
                      child: AnimatedScale(
                        scale: isFavourite ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            shape: BoxShape.circle,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: Icon(
                              isFavourite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              key: ValueKey(isFavourite),
                              color: isFavourite
                                  ? Colors.redAccent
                                  : Colors.grey,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: forestGreen,
                            ),
                          ),
                        ),
                        const Icon(Icons.star, size: 16, color: gold),
                        const SizedBox(width: 4),
                        Text(
                          widget.rating,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: widget.price,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: forestGreen,
                                ),
                              ),
                              const TextSpan(
                                text: ' / night',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: widget.onBook,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: forestGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Book Now'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================================================
// RESERVATION FORM
// =======================================================

class ReservationDialog extends StatefulWidget {
  final String roomName;
  final String price;

  const ReservationDialog({
    super.key,
    required this.roomName,
    required this.price,
  });

  @override
  State<ReservationDialog> createState() => _ReservationDialogState();
}

class _ReservationDialogState extends State<ReservationDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _checkInController = TextEditingController();
  final _checkOutController = TextEditingController();

  DateTime? checkInDate;
  DateTime? checkOutDate;

  bool acceptedPolicy = false;

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> selectDate(bool isCheckIn) async {
    final now = DateTime.now();

    final initialDate = isCheckIn
        ? now
        : (checkInDate?.add(const Duration(days: 1)) ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: forestGreen)),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          checkInDate = picked;
          _checkInController.text = formatDate(picked);

          // Reset checkout if it is no longer valid.
          if (checkOutDate != null && !checkOutDate!.isAfter(picked)) {
            checkOutDate = null;
            _checkOutController.clear();
          }
        } else {
          checkOutDate = picked;
          _checkOutController.text = formatDate(picked);
        }
      });
    }
  }

  
Future<void> submitReservation() async {
  if (!_formKey.currentState!.validate()) return;

  // Check Firebase initialization before accessing Authentication
  if (Firebase.apps.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please log in before making a reservation.'),
      ),
    );
    return;
  }

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please log in before making a reservation.'),
      ),
    );
    return;
  }

  try {
    await FirebaseFirestore.instance.collection('reservations').add({
      'customerEmail': user.email,
      'customerName': _nameController.text.trim(),
      'phoneNumber': _phoneController.text.trim(),
      'roomName': widget.roomName,
      'price': int.parse(widget.price.replaceAll(RegExp(r'[^0-9]'), '')),
      'checkIn': Timestamp.fromDate(checkInDate!),
      'checkOut': Timestamp.fromDate(checkOutDate!),
      'status': 'Confirmed',
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reservation saved for ${widget.roomName}!',
        ),
        backgroundColor: forestGreen,
      ),
    );
  } on FirebaseException catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to save reservation: ${e.message}'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _checkInController.dispose();
    _checkOutController.dispose();
    super.dispose();
  }

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: forestGreen),
      filled: true,
      fillColor: const Color(0xFFF7F5EF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: forestGreen, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // FORM HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Your Reservation',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: forestGreen,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  widget.roomName,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  '${widget.price} / night',
                  style: const TextStyle(
                    color: forestGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 22),

                // FULL NAME — AC3 + AC5
                TextFormField(
                  controller: _nameController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: fieldDecoration(
                    'Full Name',
                    Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 3) {
                      return 'Name must have at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // EMAIL
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: fieldDecoration(
                    'Email Address',
                    Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                        .hasMatch(value.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // PHONE NUMBER — AC2
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: fieldDecoration(
                    'Phone Number',
                    Icons.phone_outlined,
                  ),
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^\d{10,11}$').hasMatch(value)) {
                      return 'Use 10 or 11 digits, numbers only';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // CHECK-IN
                TextFormField(
                  controller: _checkInController,
                  readOnly: true,
                  onTap: () => selectDate(true),
                  decoration: fieldDecoration(
                    'Check-in Date',
                    Icons.calendar_today_outlined,
                  ),
                  validator: (_) {
                    if (checkInDate == null) {
                      return 'Please select check-in date';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // CHECK-OUT
                TextFormField(
                  controller: _checkOutController,
                  readOnly: true,
                  onTap: () => selectDate(false),
                  decoration: fieldDecoration(
                    'Check-out Date',
                    Icons.calendar_month_outlined,
                  ),
                  validator: (_) {
                    if (checkOutDate == null) {
                      return 'Please select check-out date';
                    }
                    if (checkInDate != null &&
                        !checkOutDate!.isAfter(checkInDate!)) {
                      return 'Check-out must be after check-in';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // POLICY ACCEPTANCE
                FormField<bool>(
                  initialValue: acceptedPolicy,
                  validator: (value) {
                    if (value != true) {
                      return 'Please accept the reservation policy';
                    }
                    return null;
                  },
                  builder: (field) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: field.value ?? false,
                          activeColor: forestGreen,
                          title: const Text(
                            'I accept the reservation policy',
                            style: TextStyle(fontSize: 13),
                          ),
                          onChanged: (value) {
                            setState(() {
                              acceptedPolicy = value ?? false;
                            });
                            field.didChange(value);
                          },
                        ),
                        if (field.errorText != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(
                              field.errorText!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 22),

                // SUBMIT
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitReservation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: forestGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Confirm Reservation',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
