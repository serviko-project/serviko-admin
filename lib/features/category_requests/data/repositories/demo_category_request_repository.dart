import 'package:serviko_admin/core/error/demo_mode_exception.dart';
import 'package:serviko_admin/core/network/pagination_meta.dart';
import '../../domain/entities/category_request_entity.dart';
import '../../domain/entities/category_request_status.dart';
import '../../domain/repositories/category_request_repository.dart';

// Demo Category Request Repository
class DemoCategoryRequestRepository implements CategoryRequestRepository {
  static final List<CategoryRequestEntity> _sampleRequests = [
    CategoryRequestEntity(
      id: 'demo-req-1',
      providerProfileId: 'demo-prov-1',
      providerName: 'Sample Provider 1',
      providerAvatarUrl: '',
      requestedCategory: 'Solar Inverter Setup',
      description:
          'Residential rooftop inverter inspection, battery balancing, and surge protection setup.',
      submittedAt: DateTime(2026, 3, 20),
      status: CategoryRequestStatus.pending,
    ),
    CategoryRequestEntity(
      id: 'demo-req-2',
      providerProfileId: 'demo-prov-3',
      providerName: 'Sample Provider 3',
      providerAvatarUrl: '',
      requestedCategory: 'Smart Thermostat Install',
      description:
          'Installation and Wi-Fi calibration for smart home climate controllers.',
      submittedAt: DateTime(2026, 3, 19),
      status: CategoryRequestStatus.pending,
    ),
    CategoryRequestEntity(
      id: 'demo-req-3',
      providerProfileId: 'demo-prov-4',
      providerName: 'Sample Provider 4',
      providerAvatarUrl: '',
      requestedCategory: 'Water Purifier Service',
      description:
          'RO membrane replacement, TDS calibration, and under-sink filter maintenance.',
      submittedAt: DateTime(2026, 3, 15),
      status: CategoryRequestStatus.approved,
      adminNote: 'Approved for metropolitan service zones.',
      reviewedAt: DateTime(2026, 3, 16),
    ),
    CategoryRequestEntity(
      id: 'demo-req-4',
      providerProfileId: 'demo-prov-5',
      providerName: 'Sample Provider 5',
      providerAvatarUrl: '',
      requestedCategory: 'Custom Mural Art',
      description: 'Hand-painted bespoke wall murals for living spaces.',
      submittedAt: DateTime(2026, 3, 10),
      status: CategoryRequestStatus.declined,
      adminNote: 'Already covered under Interior Painting specialty.',
      reviewedAt: DateTime(2026, 3, 11),
    ),
  ];

  @override
  Future<(List<CategoryRequestEntity>, PaginationMeta)> getCategoryRequests({
    CategoryRequestStatus? status,
    int page = 1,
    int limit = 10,
  }) async {
    final filtered = _sampleRequests
        .where((request) => status == null || request.status == status)
        .toList();

    final total = filtered.length;
    final start = ((page - 1) * limit).clamp(0, total);
    final end = (start + limit).clamp(0, total);
    final slice = filtered.sublist(start, end);

    return (slice, PaginationMeta(page: page, limit: limit, total: total));
  }

  @override
  Future<Map<CategoryRequestStatus, int>> getRequestCounts() async {
    var pending = 0;
    var approved = 0;
    var declined = 0;

    for (final request in _sampleRequests) {
      switch (request.status) {
        case CategoryRequestStatus.pending:
          pending++;
        case CategoryRequestStatus.approved:
          approved++;
        case CategoryRequestStatus.declined:
          declined++;
      }
    }

    return {
      CategoryRequestStatus.pending: pending,
      CategoryRequestStatus.approved: approved,
      CategoryRequestStatus.declined: declined,
    };
  }

  @override
  Future<CategoryRequestEntity> approveRequest(
    String requestId,
    String icon, {
    String? title,
    String? status,
  }) async {
    throw const DemoModeRestrictedException('Approving category requests');
  }

  @override
  Future<CategoryRequestEntity> declineRequest(
    String requestId,
    String adminNote,
  ) async {
    throw const DemoModeRestrictedException('Declining category requests');
  }
}
