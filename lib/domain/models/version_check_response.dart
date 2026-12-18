class VersionCheckResponse {
  final bool status;
  final String message;
  final VersionData? data;

  VersionCheckResponse({required this.status, required this.message, this.data});

  factory VersionCheckResponse.fromJson(Map<String, dynamic> json) {
    return VersionCheckResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? VersionData.fromJson(json['data']) : null,
    );
  }
}

class VersionData {
  final String? platform;
  final String? status;
  final bool? updateAvailable;
  final bool? forceUpdate;
  final String? currentVersion;
  final String? latestVersion;
  final String? updateUrl;
  final String? title;
  final String? message;

  VersionData({
    this.platform,
    this.status,
    this.updateAvailable,
    this.forceUpdate,
    this.currentVersion,
    this.latestVersion,
    this.updateUrl,
    this.title,
    this.message,
  });

  factory VersionData.fromJson(Map<String, dynamic> json) {
    return VersionData(
      platform: json['platform'],
      status: json['status'],
      updateAvailable: json['update_available'],
      forceUpdate: json['force_update'],
      currentVersion: json['current_version'],
      latestVersion: json['latest_version'],
      updateUrl: json['update_url'],
      title: json['title'],
      message: json['message'],
    );
  }

  bool get isForceUpdate => (forceUpdate == true || updateAvailable == true || status == 'UPDATE_AVAILABLE');
}