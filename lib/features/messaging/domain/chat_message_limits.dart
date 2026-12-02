/// Client bounds mirror the existing messaging RPC and private-media contracts.
/// PostgreSQL and Storage remain authoritative for validation and quotas.
abstract final class ChatMessageLimits {
  static const textCharacters = 10000;
  static const attachmentsPerMessage = 10;
  static const attachmentBytes = 25 * 1024 * 1024;
}
