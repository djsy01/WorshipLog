import '../models/organization.dart';

class OrgsState {
  final List<Organization> orgs;
  final bool isLoading;
  final String? error;
  final List<PendingInvite> pendingInvites;

  const OrgsState({
    this.orgs = const [],
    this.isLoading = false,
    this.error,
    this.pendingInvites = const [],
  });

  OrgsState copyWith({
    List<Organization>? orgs,
    bool? isLoading,
    String? error,
    List<PendingInvite>? pendingInvites,
  }) => OrgsState(
    orgs: orgs ?? this.orgs,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    pendingInvites: pendingInvites ?? this.pendingInvites,
  );
}
