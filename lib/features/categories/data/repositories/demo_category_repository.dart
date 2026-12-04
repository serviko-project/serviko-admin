import 'package:serviko_admin/core/error/demo_mode_exception.dart';
import 'package:serviko_admin/core/utils/icon_mapper.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/category_status.dart';
import '../../domain/repositories/category_repository.dart';

// Demo Category Repository
class DemoCategoryRepository implements CategoryRepository {
  static final List<CategoryEntity> _sampleCategories = [
    CategoryEntity(
      id: 'demo-cat-1',
      title: 'Home Cleaning',
      icon: IconMapper.fromName('cleaning_services_rounded'),
      providerCount: 18,
      status: CategoryStatus.active,
      description: 'Deep residential, kitchen, and bathroom sanitization.',
    ),
    CategoryEntity(
      id: 'demo-cat-2',
      title: 'Electrical Repair',
      icon: IconMapper.fromName('electrical_services_rounded'),
      providerCount: 14,
      status: CategoryStatus.active,
      description: 'Wiring diagnostics, breaker panels, and fixture installs.',
    ),
    CategoryEntity(
      id: 'demo-cat-3',
      title: 'Plumbing Services',
      icon: IconMapper.fromName('plumbing_rounded'),
      providerCount: 12,
      status: CategoryStatus.active,
      description: 'Pipe repair, leak detection, and fixture replacements.',
    ),
    CategoryEntity(
      id: 'demo-cat-4',
      title: 'AC & HVAC Care',
      icon: IconMapper.fromName('ac_unit_rounded'),
      providerCount: 9,
      status: CategoryStatus.active,
      description: 'Seasonal AC servicing, gas refill, and duct cleaning.',
    ),
    CategoryEntity(
      id: 'demo-cat-5',
      title: 'Appliance Repair',
      icon: IconMapper.fromName('kitchen_rounded'),
      providerCount: 7,
      status: CategoryStatus.active,
      description: 'Washer, refrigerator, and microwave maintenance.',
    ),
    CategoryEntity(
      id: 'demo-cat-6',
      title: 'Interior Painting',
      icon: IconMapper.fromName('format_paint_rounded'),
      providerCount: 5,
      status: CategoryStatus.active,
      description: 'Interior wall finishes, waterproofing, and touch-ups.',
    ),
    CategoryEntity(
      id: 'demo-cat-7',
      title: 'Pest Control',
      icon: IconMapper.fromName('pest_control_rounded'),
      providerCount: 3,
      status: CategoryStatus.inactive,
      description: 'Residential pest prevention and eco-safe treatment.',
    ),
    CategoryEntity(
      id: 'demo-cat-8',
      title: 'Lawn & Gardening',
      icon: IconMapper.fromName('yard_rounded'),
      providerCount: 2,
      status: CategoryStatus.inactive,
      description: 'Balcony landscaping, pruning, and soil care.',
    ),
  ];

  @override
  Future<List<CategoryEntity>> getCategories({
    CategoryStatus? status,
    String? searchQuery,
  }) async {
    final normalizedQuery = searchQuery?.trim().toLowerCase() ?? '';
    return _sampleCategories.where((category) {
      final matchesStatus = status == null || category.status == status;
      final matchesQuery =
          normalizedQuery.isEmpty ||
          category.title.toLowerCase().contains(normalizedQuery);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  Future<CategoryEntity> createCategory({
    required String title,
    required String iconName,
    String? description,
    CategoryStatus status = CategoryStatus.active,
  }) async {
    throw const DemoModeRestrictedException('Creating categories');
  }

  @override
  Future<CategoryEntity> updateCategory({
    required String id,
    String? title,
    String? iconName,
    String? description,
    CategoryStatus? status,
  }) async {
    throw const DemoModeRestrictedException('Updating categories');
  }

  @override
  Future<void> deleteCategory(String id) async {
    throw const DemoModeRestrictedException('Deleting categories');
  }
}
