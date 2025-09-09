import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../services/map_service.dart';
import 'campus_facilities_screen.dart';
import 'rooms_list_screen.dart';

class CampusMapScreen extends StatefulWidget {
  @override
  _CampusMapScreenState createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen> {
  final MapService _mapService = MapService();
  
  Map<String, dynamic>? _activeMap;
  List<dynamic> _buildings = [];
  bool _isLoading = true;
  String? _errorMessage;
  Uint8List? _mapImageBytes;
  String? _resolvedMapUrl;
  DateTime? _lastUpdated;
  
  // Transform factor for scaling the map
  double _scale = 1.0;
  // For panning the map
  Offset _position = Offset.zero;
  late Offset _startPosition;
  double _baseScale = 1.0; // scales original map coordinates to displayed image size
  
  // For locating buildings (DO NOT TOUCH COORDINATE CALCULATION)
  dynamic? _highlightedBuilding;
  bool _isLocating = false;
  
  // Add variables to store map dimensions for the "cheat"
  double _displayWidth = 0.0;
  double _displayHeight = 0.0;
  double _availableWidth = 0.0;
  double _availableHeight = 0.0;
  
  @override
  void initState() {
    super.initState();
    _loadMapData();
  }
  
  Future<void> _loadMapData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _mapImageBytes = null;
      _resolvedMapUrl = null;
    });
    
    try {
      // Load active map
      print('Attempting to get active map...');
      final map = await _mapService.getActiveMap();
      print('Active map loaded successfully: ${map['name']}');
      
      // Load buildings for the map
      print('Loading buildings for map ID: ${map['id']}');
      final buildings = await _mapService.getBuildingsForMap(map['id']);
      print('Loaded ${buildings.length} buildings');
      
      // Debug: Print all buildings to verify data
      for (var building in buildings) {
        print('Building: ${building['building_name']} at (${building['x_coordinate']}, ${building['y_coordinate']}) size: ${building['width']}x${building['height']}');
      }

      // Resolve and prefetch the map image to bypass any platform URL quirks
      final mapImageUrl = map['image_url'] ?? (map['image_path'] != null
          ? _mapService.getImageUrl(map['image_path'])
          : null);
      _resolvedMapUrl = mapImageUrl;
      if (mapImageUrl != null) {
        print('Prefetching map image via GET: $mapImageUrl');
        try {
          final resp = await http.get(
            Uri.parse(mapImageUrl), 
            headers: {
              'Accept': 'image/*,*/*',
              'Cache-Control': 'no-cache',
            },
          );
          print('Map image GET status: ${resp.statusCode} (${resp.reasonPhrase})');
          if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
            _mapImageBytes = resp.bodyBytes;
          } else {
            print('Map image GET failed with status ${resp.statusCode}.');
          }
        } catch (e) {
          print('Map image GET threw: $e');
        }
      }
      
      setState(() {
        _activeMap = map;
        _buildings = buildings;
        _isLoading = false;
        _lastUpdated = DateTime.now();
                 // Reset zoom and position for new map
         _scale = 4.0; // Set initial zoom level to be more zoomed in
         _position = Offset.zero;
      });
    } catch (e) {
      print('Error loading map data: $e');
      setState(() {
        _errorMessage = 'Failed to load map data: $e';
        _isLoading = false;
      });
    }
  }
  
  // Locate building method - uses EXACT same coordinate calculation as backup
  void _locateBuilding(dynamic building) {
    // Use the EXACT same coordinate calculation as _buildMarker
    final xCoord = (building['x_coordinate'] as int).toDouble() * _baseScale;
    final yCoord = (building['y_coordinate'] as int).toDouble() * _baseScale;
    
    // Get screen dimensions
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height - 200;
    
    // Calculate screen center
    final screenCenterX = screenWidth / 2;
    final screenCenterY = screenHeight / 2;
    
    // Calculate offset to center the building
    final targetX = screenCenterX - xCoord;
    final targetY = screenCenterY - yCoord;
    
         // Apply transformation with proper pan limit enforcement
     setState(() {
       _scale = 4.0; // Use same zoom as initial
       _position = Offset(targetX, targetY);
       _highlightedBuilding = building;
       _isLocating = true;
     });
     
     // PROPER APPROACH: Apply pan limits immediately after setting position
     // This ensures the position is within bounds, just like manual panning does
     WidgetsBinding.instance.addPostFrameCallback((_) {
       if (mounted) {
         _applyPanLimits();
       }
     });
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Located: ${building['building_name']}'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green[700],
      ),
    );
    
    // Clear highlighting after 3 seconds
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLocating = false;
          _highlightedBuilding = null;
        });
      }
    });
  }
  
  // PROPER METHOD: Apply pan limits to keep position within bounds
  void _applyPanLimits() {
    if (_activeMap == null) return;
    
    // Use the stored dimensions
    final panLimitMultiplier = 0.25;
    
    // Calculate pan limits to prevent going outside the map
    final maxPanX = math.max(0, (_displayWidth * _scale - _availableWidth) / 2) * panLimitMultiplier;
    final maxPanY = math.max(0, (_displayHeight * _scale - _availableHeight) / 2) * panLimitMultiplier;
    
    // Apply pan limits to keep map within bounds
    setState(() {
      _position = Offset(
        _position.dx.clamp(-maxPanX.toDouble(), maxPanX.toDouble()),
        _position.dy.clamp(-maxPanY.toDouble(), maxPanY.toDouble()),
      );
    });
    
    print('=== PAN LIMITS APPLIED ===');
    print('Display dimensions: ${_displayWidth}x${_displayHeight}');
    print('Available dimensions: ${_availableWidth}x${_availableHeight}');
    print('Current scale: $_scale');
    print('Max pan limits: ($maxPanX, $maxPanY)');
    print('Position after limits: $_position');
    print('========================');
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ISU Campus Map'),
            if (_lastUpdated != null)
              Text(
                'Updated: ${_lastUpdated!.hour.toString().padLeft(2, '0')}:${_lastUpdated!.minute.toString().padLeft(2, '0')}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
          ],
        ),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CampusFacilitiesScreen(),
                ),
              );
              
              // Handle result from Campus Facilities screen
              if (result != null && result['action'] == 'locate') {
                _locateBuilding(result['building']);
              }
            },
            tooltip: 'Search Buildings',
          ),
          IconButton(
            icon: Icon(Icons.center_focus_strong),
            onPressed: () {
              setState(() {
                _scale = 4.0; // Reset to initial zoom level
                _position = Offset.zero;
              });
              // Apply pan limits after reset to ensure proper positioning
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _applyPanLimits();
                }
              });
            },
            tooltip: 'Reset View',
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              _loadMapData();
            },
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadMapData,
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorDisplay()
                : _buildMapView(),
      ),
    );
  }
  
  Widget _buildErrorDisplay() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 48),
            SizedBox(height: 16),
            Text(
              'Error Loading Map',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadMapData,
              child: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMapView() {
    if (_activeMap == null) {
      return Center(child: Text('No active map available. Please set an active map in the admin panel.'));
    }
    
    // Extract image URL from map data
    final mapImageUrl = _activeMap!['image_url'] ?? (_activeMap!['image_path'] != null
        ? _mapService.getImageUrl(_activeMap!['image_path'])
        : null);
    
    print('Attempting to load map image from: $mapImageUrl');
    // Parse original map pixel dimensions saved by the admin panel
    final int mapOriginalWidth = int.tryParse('${_activeMap!['width'] ?? ''}') ?? (_activeMap!['width'] is int ? _activeMap!['width'] as int : 0);
    final int mapOriginalHeight = int.tryParse('${_activeMap!['height'] ?? ''}') ?? (_activeMap!['height'] is int ? _activeMap!['height'] as int : 0);
    print('Original map dimensions from API: $mapOriginalWidth x $mapOriginalHeight');

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth;
              final availableHeight = constraints.maxHeight;

              // Calculate scale to match admin panel exactly
              double computedBase = 1.0;
              if (mapOriginalWidth > 0 && mapOriginalHeight > 0) {
                // Use the exact same scaling as admin panel - fit to screen width/height
                computedBase = math.min(
                  availableWidth / mapOriginalWidth,
                  availableHeight / mapOriginalHeight,
                );
                
                _baseScale = computedBase;
                
                                 // Set initial zoom to fill the screen (4.0x zoomed in)
                 if (_scale == 1.0) {
                   _scale = 4.0;
                 }
              }
              
              print('Map scaling: Original ${mapOriginalWidth}x${mapOriginalHeight}, Available ${availableWidth}x${availableHeight}, BaseScale: $_baseScale');

              final displayWidth = (mapOriginalWidth > 0)
                  ? mapOriginalWidth * _baseScale
                  : availableWidth;
              final displayHeight = (mapOriginalHeight > 0)
                  ? mapOriginalHeight * _baseScale
                  : availableHeight;

                             print('Display dimensions: ${displayWidth}x${displayHeight}');
               print('Current zoom level: $_scale');
               print('Building count: ${_buildings.length}');
               
               // Store dimensions for the "cheat" method
               _displayWidth = displayWidth;
               _displayHeight = displayHeight;
               _availableWidth = availableWidth;
               _availableHeight = availableHeight;

                             // MANUAL PAN LIMITS - Adjust these values to control how far users can pan
               // Smaller values = more restrictive (less panning allowed)
               // Larger values = less restrictive (more panning allowed)
               final panLimitMultiplier = 0.25; // Change this value: 0.1 = very restrictive, 1.0 = normal, 2.0 = very loose
               
               // Calculate pan limits to prevent going outside the map
               final maxPanX = math.max(0, (displayWidth * _scale - availableWidth) / 2) * panLimitMultiplier;
               final maxPanY = math.max(0, (displayHeight * _scale - availableHeight) / 2) * panLimitMultiplier;

              return GestureDetector(
                onScaleStart: (details) {
                  _startPosition = details.focalPoint;
                },
                                                  onScaleUpdate: (details) {
                    setState(() {
                       // MANUAL ZOOM LIMITS - Adjust these values to control zoom range
                       final minZoom = 4.0; // Minimum zoom level (smaller = can zoom out more)
                       final maxZoom = 10.0; // Maximum zoom level (larger = can zoom in more)
                       
                       // Calculate new scale based on the gesture
                       final newScale = (_scale * details.scale).clamp(minZoom, maxZoom);
                      
                      // Calculate new position first
                      final delta = details.focalPoint - _startPosition;
                      final newPosition = _position + delta;
                      
                      // Update scale
                      _scale = newScale;
                      
                      // Recalculate pan limits based on the CURRENT zoom level (after updating _scale)
                      final currentMaxPanX = math.max(0, (displayWidth * _scale - availableWidth) / 2) * panLimitMultiplier;
                      final currentMaxPanY = math.max(0, (displayHeight * _scale - availableHeight) / 2) * panLimitMultiplier;
                      
                      // Apply pan limits to keep map within bounds
                      _position = Offset(
                        newPosition.dx.clamp(-currentMaxPanX.toDouble(), currentMaxPanX.toDouble()),
                        newPosition.dy.clamp(-currentMaxPanY.toDouble(), currentMaxPanY.toDouble()),
                      );
                      
                      _startPosition = details.focalPoint;
                    });
                  },
                child: Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: Transform.scale(
                      scale: _scale,
                      child: Transform.translate(
                        offset: _position,
                        child: SizedBox(
                          width: displayWidth,
                          height: displayHeight,
                          child: Stack(
                            children: [
                              // Map image sized to the computed display dimensions
                              if (_mapImageBytes != null)
                                Image.memory(
                                  _mapImageBytes!,
                                  width: displayWidth,
                                  height: displayHeight,
                                  fit: BoxFit.contain, // Changed to contain to prevent cropping
                                )
                              else if (mapImageUrl != null)
                                Image.network(
                                  mapImageUrl,
                                  width: displayWidth,
                                  height: displayHeight,
                                  fit: BoxFit.contain, // Changed to contain to prevent cropping
                                  headers: const {
                                    'Accept': 'image/*,*/*',
                                  },
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress.expectedTotalBytes != null
                                            ? loadingProgress.cumulativeBytesLoaded /
                                                loadingProgress.expectedTotalBytes!
                                            : null,
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    print('Error loading map image (network): $error');
                                    return Container(
                                      width: displayWidth,
                                      height: displayHeight,
                                      color: Colors.grey[300],
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.broken_image, size: 48, color: Colors.red),
                                            SizedBox(height: 12),
                                            Text('Failed to load map image', style: TextStyle(color: Colors.red)),
                                            SizedBox(height: 6),
                                            Text('URL: $mapImageUrl', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                              else
                                Container(
                                  width: displayWidth,
                                  height: displayHeight,
                                  color: Colors.grey[300],
                                  child: Center(child: Text('No map image available')),
                                ),

                              // Building markers
                              ..._buildings.map((b) => _buildMarker(b, _baseScale)).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        // Building list at the bottom - REMOVED as requested
      ],
    );
  }
  
  Widget _buildMarker(dynamic building, double baseScale) {
    // Use the exact same coordinate scaling as the admin panel
    final xCoord = (building['x_coordinate'] as int).toDouble() * baseScale;
    final yCoord = (building['y_coordinate'] as int).toDouble() * baseScale;
    
    // Get building dimensions from admin panel data
    final buildingWidth = (building['width'] as int?) ?? 40;
    final buildingHeight = (building['height'] as int?) ?? 40;
    
    // Scale building dimensions to match map scale exactly
    // Use the same scaling factor that the map image uses
    final scaledWidth = buildingWidth * baseScale;
    final scaledHeight = buildingHeight * baseScale;
    
         // Debug building positioning and sizing
     print('Building ${building['building_name']}: Original (${building['x_coordinate']}, ${building['y_coordinate']}) -> Scaled ($xCoord, $yCoord) with baseScale: $baseScale');
     print('  Building dimensions: ${buildingWidth}x${buildingHeight} -> Scaled: ${scaledWidth}x${scaledHeight}');
     print('  Marker position: left=${xCoord - (scaledWidth / 2)}, top=${yCoord - (scaledHeight / 2)}');
     
     // Performance warning for very large building images
     if (buildingWidth > 500 || buildingHeight > 500) {
       print('⚠️ LARGE BUILDING IMAGE: ${buildingWidth}x${buildingHeight} - May impact performance');
     }
     
     // Check if this building is being highlighted (DO NOT TOUCH COORDINATE CALCULATION)
     final isHighlighted = _isLocating && _highlightedBuilding != null && 
                          _highlightedBuilding!['id'] == building['id'];
    
    return Positioned(
      left: xCoord - (scaledWidth / 2), // Center the marker on the coordinate
      top: yCoord - (scaledHeight / 2),  // Center the marker on the coordinate
             child: GestureDetector(
         onTap: () => _showBuildingDetails(building),
         child: Container(
           width: scaledWidth,
           height: scaledHeight,
           decoration: isHighlighted ? BoxDecoration(
             border: Border.all(
               color: Colors.green,
               width: 2.0,
             ),
             borderRadius: BorderRadius.circular(4),
             boxShadow: [
               BoxShadow(
                 color: Colors.green.withOpacity(0.6),
                 blurRadius: 8,
                 spreadRadius: 2,
               ),
             ],
           ) : null,
                     child: building['image_path'] != null
               ? Image.network(
                   _mapService.getImageUrl(building['image_path']),
                   fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.blue,
                      child: Icon(Icons.location_city, color: Colors.white, size: math.min(scaledWidth, scaledHeight) * 0.5),
                    );
                  },
                )
              : Container(
                  color: Colors.blue,
                  child: Icon(Icons.location_city, color: Colors.white, size: math.min(scaledWidth, scaledHeight) * 0.5),
                ),
        ),
      ),
    );
  }
  
  // _buildBuildingCard method removed as it's no longer needed
  
  void _showBuildingDetails(dynamic building) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BuildingDetailsModal(building: building);
      },
    );
  }
}

class BuildingDetailsModal extends StatefulWidget {
  final dynamic building;

  const BuildingDetailsModal({Key? key, required this.building}) : super(key: key);

  @override
  _BuildingDetailsModalState createState() => _BuildingDetailsModalState();
}

class _BuildingDetailsModalState extends State<BuildingDetailsModal>
    with TickerProviderStateMixin {
  late AnimationController _descriptionController;
  late AnimationController _servicesController;
  late Animation<double> _descriptionAnimation;
  late Animation<double> _servicesAnimation;
  
  bool _descriptionExpanded = false;
  bool _servicesExpanded = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _servicesController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _descriptionAnimation = CurvedAnimation(
      parent: _descriptionController,
      curve: Curves.easeInOut,
    );
    _servicesAnimation = CurvedAnimation(
      parent: _servicesController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _servicesController.dispose();
    super.dispose();
  }

  void _toggleDescription() {
    setState(() {
      _descriptionExpanded = !_descriptionExpanded;
      if (_descriptionExpanded) {
        _descriptionController.forward();
      } else {
        _descriptionController.reverse();
      }
    });
  }

  void _toggleServices() {
    setState(() {
      _servicesExpanded = !_servicesExpanded;
      if (_servicesExpanded) {
        _servicesController.forward();
      } else {
        _servicesController.reverse();
      }
    });
  }

  void _showEmployeesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EmployeesModal(building: widget.building),
    );
  }

  void _showRooms360Modal() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RoomsListScreen(building: widget.building),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height *  0.5, 
      decoration: BoxDecoration(
        color: Colors.green[700],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Building Name (Title)
                  Text(
                    widget.building['building_name'] ?? 'Unknown Building',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                                     // Building Image and Options Row
                   Row(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       // Building Image (Left side) - Fixed position
                       Container(
                         width: 120,
                         height: 120,
                         decoration: BoxDecoration(
                           color: Colors.grey[400],
                           borderRadius: BorderRadius.circular(12),
                         ),
                         child: widget.building['modal_image_path'] != null
                             ? ClipRRect(
                                 borderRadius: BorderRadius.circular(12),
                                 child: Image.network(
                                   MapService().getImageUrl(widget.building['modal_image_path']),
                                   fit: BoxFit.cover,
                                   errorBuilder: (context, error, stackTrace) {
                                     return Container(
                                       decoration: BoxDecoration(
                                         color: Colors.grey[400],
                                         borderRadius: BorderRadius.circular(12),
                                       ),
                                       child: Icon(
                                         Icons.location_city,
                                         size: 48,
                                         color: Colors.grey[600],
                                       ),
                                     );
                                   },
                                 ),
                               )
                             : Icon(
                                 Icons.location_city,
                                 size: 48,
                                 color: Colors.grey[600],
                               ),
                       ),
                       
                       SizedBox(width: 20),
                       
                       // Options Column (Right side) - Scrollable content
                       Expanded(
                         child: SingleChildScrollView(
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               // Building Description Button
                               _buildOptionButton(
                                 title: 'Building Description',
                                 icon: Icons.description,
                                 onTap: _toggleDescription,
                                 isExpanded: _descriptionExpanded,
                               ),
                               
                               // Description Content (Expandable)
                               if (_descriptionExpanded)
                                 SizeTransition(
                                   sizeFactor: _descriptionAnimation,
                                   child: Container(
                                     margin: EdgeInsets.only(top: 8, left: 16),
                                     padding: EdgeInsets.all(12),
                                     decoration: BoxDecoration(
                                       color: Colors.white.withOpacity(0.1),
                                       borderRadius: BorderRadius.circular(8),
                                     ),
                                     child: Text(
                                       widget.building['description'] ?? 'No description available.',
                                       style: TextStyle(
                                         color: Colors.white,
                                         fontSize: 14,
                                       ),
                                     ),
                                   ),
                                 ),
                               
                               SizedBox(height: 12),
                               
                               // Building Services Button
                               _buildOptionButton(
                                 title: 'Building Services',
                                 icon: Icons.miscellaneous_services,
                                 onTap: _toggleServices,
                                 isExpanded: _servicesExpanded,
                               ),
                               
                               // Services Content (Expandable) - YouTube-style tags
                               if (_servicesExpanded)
                                 SizeTransition(
                                   sizeFactor: _servicesAnimation,
                                   child: Container(
                                     margin: EdgeInsets.only(top: 8, left: 16),
                                     padding: EdgeInsets.all(12),
                                     decoration: BoxDecoration(
                                       color: Colors.white.withOpacity(0.1),
                                       borderRadius: BorderRadius.circular(8),
                                     ),
                                     child: _buildServicesTags(),
                                   ),
                                 ),
                               
                               SizedBox(height: 12),
                               
                               // Building Employees Button
                               _buildOptionButton(
                                 title: 'Building Employees',
                                 icon: Icons.people,
                                 onTap: _showEmployeesModal,
                                 isExpanded: false,
                               ),
                               
                               SizedBox(height: 12),
                               
                               // View Rooms (360°) Button
                               _buildOptionButton(
                                 title: 'View Rooms (360°)',
                                 icon: Icons.view_in_ar,
                                 onTap: _showRooms360Modal,
                                 isExpanded: false,
                               ),
                               
                               // Add some bottom padding for scrolling
                               SizedBox(height: 20),
                             ],
                           ),
                         ),
                       ),
                     ],
                   ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required bool isExpanded,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (title == 'Building Description' || title == 'Building Services')
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.white,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Build YouTube-style service tags
  Widget _buildServicesTags() {
    final services = widget.building['services'];
    
    if (services == null || services.toString().isEmpty) {
      return Text(
        'No services information available.',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
      );
    }

    // Handle different service data formats
    List<String> serviceList = [];
    
    if (services is String) {
      // If services is a JSON string, try to parse it
      try {
        if (services.startsWith('[') && services.endsWith(']')) {
          // Remove brackets and split by comma, then clean up quotes
          final cleanServices = services.substring(1, services.length - 1);
          serviceList = cleanServices.split(',')
              .map((s) => s.trim().replaceAll('"', ''))
              .where((s) => s.isNotEmpty)
              .toList();
        } else {
          // Single service or plain text
          serviceList = [services];
        }
      } catch (e) {
        serviceList = [services];
      }
    } else if (services is List) {
      // If services is already a list
      serviceList = services.map((s) => s.toString()).toList();
    } else {
      // Fallback to string representation
      serviceList = [services.toString()];
    }

    if (serviceList.isEmpty) {
      return Text(
        'No services information available.',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: serviceList.map((service) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green[600],
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 2,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Text(
            service.toUpperCase(),
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class EmployeesModal extends StatelessWidget {
  final dynamic building;
  final MapService _mapService = MapService();

  EmployeesModal({Key? key, required this.building}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get employees from building data
    final employees = building['employees'] as List<dynamic>? ?? [];

    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green[700],
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text(
                    'Building Employees',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Employee List
          Expanded(
            child: employees.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No employees listed',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Employee information will appear here when available.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: employees.length,
                                  itemBuilder: (context, index) {
                  final employee = employees[index];
                  return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100],
                      backgroundImage: employee['employee_image'] != null 
                        ? NetworkImage(_mapService.getImageUrl(employee['employee_image']))
                        : null,
                      onBackgroundImageError: (exception, stackTrace) {
                        print('Error loading employee image: $exception');
                        print('Image path: ${employee['employee_image']}');
                      },
                      child: employee['employee_image'] == null
                        ? Text(
                            employee['employee_name']?.split(' ').map((e) => e.isNotEmpty ? e[0] : '').join('') ?? '?',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                    ),
                    title: Text(
                      employee['employee_name'] ?? 'Unknown Employee',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (employee['position'] != null && employee['position'].toString().isNotEmpty)
                          Text(
                            employee['position'],
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[800],
                            ),
                          ),
                        if (employee['department'] != null && employee['department'].toString().isNotEmpty)
                          Text(
                            employee['department'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        if (employee['email'] != null && employee['email'].toString().isNotEmpty)
                          Text(
                            employee['email'],
                            style: TextStyle(
                              color: Colors.blue[600],
                              fontSize: 12,
                            ),
                          )
                        else
                          Text(
                            'Contact info not available',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                    trailing: Icon(
                      Icons.person,
                      color: Colors.grey[400],
                    ),
                  ),
                );
                  },
                ),
          ),
        ],
      ),
    );
  }
}
