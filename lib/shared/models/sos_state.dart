class SosState {
  final bool isActive;
  final DateTime? startedAt;
  final bool autoResendEnabled;

  const SosState({
    required this.isActive,
    this.startedAt,
    required this.autoResendEnabled,
  });

  SosState copyWith({
    bool? isActive,
    DateTime? startedAt,
    bool? autoResendEnabled,
  }) {
    return SosState(
      isActive: isActive ?? this.isActive,
      startedAt: startedAt ?? this.startedAt,
      autoResendEnabled: autoResendEnabled ?? this.autoResendEnabled,
    );
  }

  factory SosState.initial() => const SosState(isActive: false, autoResendEnabled: true);
}
