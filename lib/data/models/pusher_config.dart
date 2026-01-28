class PusherConfig {
  final String appKey;
  final String cluster;
  final String authEndpoint;

  PusherConfig({
    required this.appKey,
    required this.cluster,
    required this.authEndpoint,
  });

  factory PusherConfig.fromJson(Map<String, dynamic> json) {
    return PusherConfig(
      appKey: json['app_key'] as String,
      cluster: json['cluster'] as String,
      authEndpoint: json['auth_endpoint'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'app_key': appKey,
      'cluster': cluster,
      'auth_endpoint': authEndpoint,
    };
  }

  bool get isValid => appKey.isNotEmpty && cluster.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PusherConfig &&
          runtimeType == other.runtimeType &&
          appKey == other.appKey &&
          cluster == other.cluster &&
          authEndpoint == other.authEndpoint;

  @override
  int get hashCode =>
      appKey.hashCode ^ cluster.hashCode ^ authEndpoint.hashCode;
}
