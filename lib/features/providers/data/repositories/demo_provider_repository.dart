import 'package:serviko_admin/core/error/demo_mode_exception.dart';
import 'package:serviko_admin/core/network/pagination_meta.dart';
import '../../domain/entities/provider_entity.dart';
import '../../domain/entities/provider_list_item_entity.dart';
import '../../domain/entities/provider_status.dart';
import '../../domain/repositories/provider_repository.dart';

// Demo Provider Repository
class DemoProviderRepository implements ProviderRepository {
  static final List<ProviderEntity> _sampleProviders = [
    ProviderEntity(
      id: 'demo-prov-1',
      userId: 'demo-user-1',
      name: 'Sample Provider 1',
      email: 'provider1@example.demo',
      phoneNumber: '+91 90000 00011',
      professionalTitle: 'Senior Residential Electrician',
      yearsOfExperience: 7,
      about:
          'Fictional sample profile for portfolio demonstration. Specializes in residential wiring diagnostics, smart switches, and inverter installation.',
      status: ProviderStatus.pending,
      submittedAt: DateTime(2026, 3, 18),
      latitude: 12.9716,
      longitude: 77.5946,
      coverageRadiusKm: 12,
      services: const [
        ProviderServiceEntity(
          id: 'demo-svc-1',
          categoryId: 'demo-cat-2',
          categoryTitle: 'Electrical Repair',
          categoryIcon: 'electrical_services_rounded',
          basePricePerHour: 450,
        ),
        ProviderServiceEntity(
          id: 'demo-svc-2',
          categoryId: 'demo-cat-5',
          categoryTitle: 'Appliance Repair',
          categoryIcon: 'kitchen_rounded',
          basePricePerHour: 500,
        ),
      ],
      availability: const [
        AvailabilityEntity(
          id: 'avail-1-1',
          dayOfWeek: 1,
          isEnabled: true,
          startTime: '09:00',
          endTime: '18:00',
        ),
        AvailabilityEntity(
          id: 'avail-1-2',
          dayOfWeek: 2,
          isEnabled: true,
          startTime: '09:00',
          endTime: '18:00',
        ),
        AvailabilityEntity(
          id: 'avail-1-3',
          dayOfWeek: 3,
          isEnabled: true,
          startTime: '09:00',
          endTime: '18:00',
        ),
        AvailabilityEntity(
          id: 'avail-1-4',
          dayOfWeek: 4,
          isEnabled: true,
          startTime: '09:00',
          endTime: '18:00',
        ),
        AvailabilityEntity(
          id: 'avail-1-5',
          dayOfWeek: 5,
          isEnabled: true,
          startTime: '09:00',
          endTime: '18:00',
        ),
        AvailabilityEntity(
          id: 'avail-1-6',
          dayOfWeek: 6,
          isEnabled: true,
          startTime: '10:00',
          endTime: '15:00',
        ),
        AvailabilityEntity(
          id: 'avail-1-7',
          dayOfWeek: 7,
          isEnabled: false,
          startTime: '00:00',
          endTime: '00:00',
        ),
      ],
      documents: const [
        DocumentEntity(
          id: 'demo-doc-1',
          documentType: 'government_id',
          fileUrl: 'demo://sample-id-placeholder.pdf',
          originalFilename: 'sample_id_redacted.pdf',
        ),
        DocumentEntity(
          id: 'demo-doc-2',
          documentType: 'trade_certificate',
          fileUrl: 'demo://sample-certificate-placeholder.pdf',
          originalFilename: 'sample_trade_cert.pdf',
        ),
      ],
      createdAt: DateTime(2026, 3, 18),
      updatedAt: DateTime(2026, 3, 18),
    ),
    ProviderEntity(
      id: 'demo-prov-2',
      userId: 'demo-user-2',
      name: 'Sample Provider 2',
      email: 'provider2@example.demo',
      phoneNumber: '+91 90000 00012',
      professionalTitle: 'Home Sanitization Specialist',
      yearsOfExperience: 5,
      about:
          'Fictional sample profile for portfolio demonstration. Eco-friendly residential cleaning and post-renovation deep sanitization.',
      status: ProviderStatus.approved,
      submittedAt: DateTime(2026, 2, 10),
      reviewedAt: DateTime(2026, 2, 12),
      latitude: 12.9352,
      longitude: 77.6245,
      coverageRadiusKm: 15,
      services: const [
        ProviderServiceEntity(
          id: 'demo-svc-3',
          categoryId: 'demo-cat-1',
          categoryTitle: 'Home Cleaning',
          categoryIcon: 'cleaning_services_rounded',
          basePricePerHour: 400,
        ),
      ],
      availability: const [
        AvailabilityEntity(
          id: 'avail-2-1',
          dayOfWeek: 1,
          isEnabled: true,
          startTime: '08:30',
          endTime: '17:30',
        ),
        AvailabilityEntity(
          id: 'avail-2-2',
          dayOfWeek: 2,
          isEnabled: true,
          startTime: '08:30',
          endTime: '17:30',
        ),
        AvailabilityEntity(
          id: 'avail-2-3',
          dayOfWeek: 3,
          isEnabled: true,
          startTime: '08:30',
          endTime: '17:30',
        ),
        AvailabilityEntity(
          id: 'avail-2-4',
          dayOfWeek: 4,
          isEnabled: true,
          startTime: '08:30',
          endTime: '17:30',
        ),
        AvailabilityEntity(
          id: 'avail-2-5',
          dayOfWeek: 5,
          isEnabled: true,
          startTime: '08:30',
          endTime: '17:30',
        ),
        AvailabilityEntity(
          id: 'avail-2-6',
          dayOfWeek: 6,
          isEnabled: false,
          startTime: '00:00',
          endTime: '00:00',
        ),
        AvailabilityEntity(
          id: 'avail-2-7',
          dayOfWeek: 7,
          isEnabled: false,
          startTime: '00:00',
          endTime: '00:00',
        ),
      ],
      documents: const [
        DocumentEntity(
          id: 'demo-doc-3',
          documentType: 'government_id',
          fileUrl: 'demo://sample-id-placeholder.pdf',
          originalFilename: 'sample_id_redacted.pdf',
        ),
      ],
      createdAt: DateTime(2026, 2, 10),
      updatedAt: DateTime(2026, 2, 12),
    ),
    ProviderEntity(
      id: 'demo-prov-3',
      userId: 'demo-user-3',
      name: 'Sample Provider 3',
      email: 'provider3@example.demo',
      phoneNumber: '+91 90000 00013',
      professionalTitle: 'HVAC & Cooling Technician',
      yearsOfExperience: 6,
      about:
          'Fictional sample profile for portfolio demonstration. Certified in split AC diagnostics, compressor servicing, and seasonal tune-ups.',
      status: ProviderStatus.approved,
      submittedAt: DateTime(2026, 1, 24),
      reviewedAt: DateTime(2026, 1, 26),
      latitude: 12.9698,
      longitude: 77.7500,
      coverageRadiusKm: 18,
      services: const [
        ProviderServiceEntity(
          id: 'demo-svc-4',
          categoryId: 'demo-cat-4',
          categoryTitle: 'AC & HVAC Care',
          categoryIcon: 'ac_unit_rounded',
          basePricePerHour: 550,
        ),
      ],
      availability: const [
        AvailabilityEntity(
          id: 'avail-3-1',
          dayOfWeek: 1,
          isEnabled: true,
          startTime: '09:00',
          endTime: '19:00',
        ),
        AvailabilityEntity(
          id: 'avail-3-2',
          dayOfWeek: 2,
          isEnabled: true,
          startTime: '09:00',
          endTime: '19:00',
        ),
        AvailabilityEntity(
          id: 'avail-3-3',
          dayOfWeek: 3,
          isEnabled: true,
          startTime: '09:00',
          endTime: '19:00',
        ),
        AvailabilityEntity(
          id: 'avail-3-4',
          dayOfWeek: 4,
          isEnabled: true,
          startTime: '09:00',
          endTime: '19:00',
        ),
        AvailabilityEntity(
          id: 'avail-3-5',
          dayOfWeek: 5,
          isEnabled: true,
          startTime: '09:00',
          endTime: '19:00',
        ),
        AvailabilityEntity(
          id: 'avail-3-6',
          dayOfWeek: 6,
          isEnabled: true,
          startTime: '10:00',
          endTime: '16:00',
        ),
        AvailabilityEntity(
          id: 'avail-3-7',
          dayOfWeek: 7,
          isEnabled: false,
          startTime: '00:00',
          endTime: '00:00',
        ),
      ],
      documents: const [
        DocumentEntity(
          id: 'demo-doc-4',
          documentType: 'trade_certificate',
          fileUrl: 'demo://sample-hvac-cert.pdf',
          originalFilename: 'sample_hvac_cert.pdf',
        ),
      ],
      createdAt: DateTime(2026, 1, 24),
      updatedAt: DateTime(2026, 1, 26),
    ),
    ProviderEntity(
      id: 'demo-prov-4',
      userId: 'demo-user-4',
      name: 'Sample Provider 4',
      email: 'provider4@example.demo',
      phoneNumber: '+91 90000 00014',
      professionalTitle: 'Master Plumber',
      yearsOfExperience: 8,
      about:
          'Fictional sample profile for portfolio demonstration. Leak detection, bathroom retrofits, and pressure pump servicing.',
      status: ProviderStatus.pending,
      submittedAt: DateTime(2026, 3, 21),
      latitude: 12.9141,
      longitude: 77.6412,
      coverageRadiusKm: 10,
      services: const [
        ProviderServiceEntity(
          id: 'demo-svc-5',
          categoryId: 'demo-cat-3',
          categoryTitle: 'Plumbing Services',
          categoryIcon: 'plumbing_rounded',
          basePricePerHour: 420,
        ),
      ],
      availability: const [],
      documents: const [],
      createdAt: DateTime(2026, 3, 21),
      updatedAt: DateTime(2026, 3, 21),
    ),
    ProviderEntity(
      id: 'demo-prov-5',
      userId: 'demo-user-5',
      name: 'Sample Provider 5',
      email: 'provider5@example.demo',
      phoneNumber: '+91 90000 00015',
      professionalTitle: 'Interior Wall & Texture Painter',
      yearsOfExperience: 4,
      about:
          'Fictional sample profile for portfolio demonstration. Color consultation and interior emulsion painting.',
      status: ProviderStatus.rejected,
      rejectionReason: 'Sample verification certificate was incomplete.',
      submittedAt: DateTime(2026, 2, 28),
      reviewedAt: DateTime(2026, 3, 2),
      latitude: 13.0068,
      longitude: 77.5818,
      coverageRadiusKm: 14,
      services: const [
        ProviderServiceEntity(
          id: 'demo-svc-6',
          categoryId: 'demo-cat-6',
          categoryTitle: 'Interior Painting',
          categoryIcon: 'format_paint_rounded',
          basePricePerHour: 480,
        ),
      ],
      availability: const [],
      documents: const [],
      createdAt: DateTime(2026, 2, 28),
      updatedAt: DateTime(2026, 3, 2),
    ),
    ProviderEntity(
      id: 'demo-prov-6',
      userId: 'demo-user-6',
      name: 'Sample Provider 6',
      email: 'provider6@example.demo',
      phoneNumber: '+91 90000 00016',
      professionalTitle: 'Home Appliance Technician',
      yearsOfExperience: 3,
      about:
          'Fictional sample profile for portfolio demonstration. Illustrates the blocked provider status state in the directory.',
      status: ProviderStatus.blocked,
      submittedAt: DateTime(2026, 1, 12),
      reviewedAt: DateTime(2026, 2, 5),
      latitude: 12.9279,
      longitude: 77.6271,
      coverageRadiusKm: 10,
      services: const [
        ProviderServiceEntity(
          id: 'demo-svc-7',
          categoryId: 'demo-cat-5',
          categoryTitle: 'Appliance Repair',
          categoryIcon: 'kitchen_rounded',
          basePricePerHour: 460,
        ),
      ],
      availability: const [],
      documents: const [],
      createdAt: DateTime(2026, 1, 12),
      updatedAt: DateTime(2026, 2, 5),
    ),
  ];

  @override
  Future<(List<ProviderListItemEntity>, PaginationMeta)> getProviders({
    ProviderStatus? status,
    String? searchQuery,
    int page = 1,
    int limit = 20,
  }) async {
    final query = searchQuery?.trim().toLowerCase() ?? '';
    final filtered = _sampleProviders.where((provider) {
      final matchesStatus = status == null || provider.status == status;
      final matchesQuery =
          query.isEmpty ||
          provider.name.toLowerCase().contains(query) ||
          provider.email.toLowerCase().contains(query) ||
          provider.professionalTitle.toLowerCase().contains(query) ||
          provider.services.any(
            (service) => service.categoryTitle.toLowerCase().contains(query),
          );
      return matchesStatus && matchesQuery;
    }).toList();

    final total = filtered.length;
    final start = ((page - 1) * limit).clamp(0, total);
    final end = (start + limit).clamp(0, total);
    final slice = filtered.sublist(start, end);

    final items = slice
        .map(
          (provider) => ProviderListItemEntity(
            id: provider.id,
            userId: provider.userId,
            userName: provider.name,
            email: provider.email,
            phoneNumber: provider.phoneNumber,
            profileImageUrl: provider.avatarUrl,
            professionalTitle: provider.professionalTitle,
            status: provider.status,
            categories: provider.services
                .map((service) => service.categoryTitle)
                .toList(),
            submittedAt: provider.submittedAt,
            createdAt: provider.createdAt,
          ),
        )
        .toList();

    return (items, PaginationMeta(page: page, limit: limit, total: total));
  }

  @override
  Future<ProviderEntity> getProviderById(String id) async {
    for (final provider in _sampleProviders) {
      if (provider.id == id) {
        return provider;
      }
    }
    throw Exception('Sample provider not found');
  }

  @override
  Future<ProviderEntity> reviewProvider(
    String id, {
    required String action,
    String? rejectionReason,
  }) async {
    throw const DemoModeRestrictedException('Provider verification actions');
  }
}
