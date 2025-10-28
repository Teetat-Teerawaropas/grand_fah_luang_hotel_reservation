import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/room_model.dart';
import '../services/firestore_service.dart';
import '../widgets/room_card.dart';
import 'booking_form_page.dart';

class RoomSelectionPage extends StatefulWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final int numPeople;

  const RoomSelectionPage({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.numPeople,
  });

  @override
  State<RoomSelectionPage> createState() => _RoomSelectionPageState();
}

class _RoomSelectionPageState extends State<RoomSelectionPage> {
  final FirestoreService _firestoreService = FirestoreService();
  List<Room> _availableRooms = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAvailableRooms();
  }

  Future<void> _loadAvailableRooms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      List<Room> rooms = await _firestoreService.fetchAvailableRooms(
        widget.checkIn,
        widget.checkOut,
      );

      setState(() {
        _availableRooms = rooms;
        _isLoading = false;
      });

      if (rooms.isEmpty) {
        setState(() {
          _errorMessage = 'No rooms available for the selected dates';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading rooms: $e';
      });
    }
  }

  void _selectRoom(Room room) {
    int roomsNeeded = _firestoreService.calculateRoomsNeeded(
      widget.numPeople,
      room.capacity,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingFormPage(
          room: room,
          checkIn: widget.checkIn,
          checkOut: widget.checkOut,
          numPeople: widget.numPeople,
          numRooms: roomsNeeded,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final nights = widget.checkOut.difference(widget.checkIn).inDays;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Room'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Booking Summary Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 20,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${dateFormat.format(widget.checkIn)} - ${dateFormat.format(widget.checkOut)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          size: 20,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${widget.numPeople} ${widget.numPeople == 1 ? 'Guest' : 'Guests'}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.nightlight_round,
                          size: 20,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$nights ${nights == 1 ? 'Night' : 'Nights'}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Room List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading available rooms...'),
                      ],
                    ),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _loadAvailableRooms,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _availableRooms.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.hotel_outlined,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No rooms available',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Please try different dates',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton.icon(
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(Icons.arrow_back),
                                    label: const Text('Change Dates'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAvailableRooms,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: _availableRooms.length,
                              itemBuilder: (context, index) {
                                Room room = _availableRooms[index];
                                int roomsNeeded =
                                    _firestoreService.calculateRoomsNeeded(
                                  widget.numPeople,
                                  room.capacity,
                                );

                                return RoomCard(
                                  room: room,
                                  roomsNeeded: roomsNeeded,
                                  onSelect: () => _selectRoom(room),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
